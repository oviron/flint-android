package io.github.oviron.flint.plugins

import android.app.Activity
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Rect
import android.hardware.display.DisplayManager
import android.net.Uri
import android.os.Build
import android.util.Size
import android.view.Display
import android.view.Surface
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.TorchState
import androidx.camera.core.resolutionselector.AspectRatioStrategy
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.content.ContextCompat
import androidx.lifecycle.LifecycleOwner
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import io.github.oviron.flint.common.Components
import io.github.oviron.flint.common.centeredCrop
import io.github.oviron.flint.common.previewQuarterTurns
import io.github.oviron.flint.common.sampleSizeFor
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import zxingcpp.BarcodeReader
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

// Method names mirrored in lib/plugins/method_names.dart.
private object QrMethod {
    const val START = "start"
    const val STOP = "stop"
    const val SET_TORCH = "setTorch"
    const val SET_WINDOW = "setWindow"
    const val DECODE_IMAGE = "decodeImage"
}

// Camera frames are read at about this size: plenty for a QR code on screen
// or paper, and cheap to read several times a second.
private val ANALYSIS_SIZE = Size(1280, 720)
private val PREVIEW_SIZE = Size(1920, 1080)

// A picked picture is read at most this large on its longer side.
private const val IMAGE_MAX_SIDE = 2048

/**
 * Reads QR codes: from the back camera, shown through a Flutter texture, and
 * from a picked picture. The camera is bound to the activity's lifecycle and
 * runs only between start and stop; its codes and its state go out on the
 * event channel as maps with a "type".
 */
class QrScannerPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
    EventChannel.StreamHandler {
    private lateinit var applicationContext: Context
    private lateinit var textures: TextureRegistry
    private lateinit var channel: MethodChannel
    private lateinit var events: EventChannel
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var activity: Activity? = null
    private var sink: EventChannel.EventSink? = null
    private var session: Session? = null

    // The share of the upright picture, across and down, under the scan window.
    @Volatile
    private var window = 1.0 to 1.0

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        textures = binding.textureRegistry
        channel = MethodChannel(binding.binaryMessenger, "${Components.PACKAGE_NAME}/qr")
        channel.setMethodCallHandler(this)
        events = EventChannel(binding.binaryMessenger, "${Components.PACKAGE_NAME}/qr/events")
        events.setStreamHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        stop()
        channel.setMethodCallHandler(null)
        events.setStreamHandler(null)
        scope.cancel()
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            QrMethod.START -> start(result)
            QrMethod.STOP -> {
                stop()
                result.success(null)
            }

            QrMethod.SET_TORCH -> {
                session?.camera?.cameraControl?.enableTorch(call.arguments as Boolean)
                result.success(null)
            }

            QrMethod.SET_WINDOW -> {
                val share = call.arguments as List<*>
                window = (share[0] as Number).toDouble() to (share[1] as Number).toDouble()
                result.success(null)
            }

            QrMethod.DECODE_IMAGE -> decodeImage(Uri.parse(call.arguments as String), result)
            else -> result.notImplemented()
        }
    }

    private fun emit(event: Map<String, Any?>) {
        sink?.success(event)
    }

    // Answers with the texture's id once the camera is bound; a second start
    // while one runs answers with the same texture.
    private fun start(result: MethodChannel.Result) {
        session?.let {
            result.success(it.producer.id())
            return
        }
        val owner = activity as? LifecycleOwner
        if (owner == null) {
            result.error("qr", "no activity", null)
            return
        }
        val current = Session(owner, textures.createSurfaceProducer())
        session = current
        result.success(current.producer.id())
        val future = ProcessCameraProvider.getInstance(applicationContext)
        future.addListener({
            if (session !== current) return@addListener
            runCatching { current.bind(future.get()) }.onFailure {
                emit(mapOf("type" to "error", "message" to it.toString()))
                stop()
            }
        }, ContextCompat.getMainExecutor(applicationContext))
    }

    private fun stop() {
        session?.release()
        session = null
    }

    /** One run of the camera, from start to stop. */
    private inner class Session(
        private val owner: LifecycleOwner,
        val producer: TextureRegistry.SurfaceProducer,
    ) : DisplayManager.DisplayListener {
        private val analysisExecutor: ExecutorService = Executors.newSingleThreadExecutor()
        private val reader = BarcodeReader(
            BarcodeReader.Options(formats = setOf(BarcodeReader.Format.QR_CODE), tryRotate = true),
        )
        private var provider: ProcessCameraProvider? = null
        private var preview: Preview? = null
        private var analysis: ImageAnalysis? = null
        private var frame: Size? = null
        var camera: Camera? = null
            private set

        @Volatile
        private var found = false

        fun bind(provider: ProcessCameraProvider) {
            this.provider = provider
            val rotation = displayRotation()
            val preview = Preview.Builder()
                .setResolutionSelector(selector(PREVIEW_SIZE))
                .setTargetRotation(rotation)
                .build()
            val analysis = ImageAnalysis.Builder()
                .setResolutionSelector(selector(ANALYSIS_SIZE))
                .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                .setTargetRotation(rotation)
                .build()
            preview.setSurfaceProvider(ContextCompat.getMainExecutor(applicationContext)) { request ->
                val size = request.resolution
                producer.setSize(size.width, size.height)
                request.provideSurface(
                    producer.surface,
                    ContextCompat.getMainExecutor(applicationContext),
                ) {}
                frame = size
                reportPreview()
            }
            analysis.setAnalyzer(analysisExecutor, ::analyze)
            producer.setCallback(object : TextureRegistry.SurfaceProducer.Callback {
                // The engine made a new surface (back from the background):
                // the preview has to be pointed at it again.
                override fun onSurfaceAvailable() {
                    if (session !== this@Session) return
                    this@Session.preview?.let { rebindPreview(it) }
                }
            })
            provider.unbindAll()
            camera = provider.bindToLifecycle(owner, CameraSelector.DEFAULT_BACK_CAMERA, preview, analysis)
            this.preview = preview
            this.analysis = analysis
            camera?.cameraInfo?.torchState?.observe(owner) { reportTorch() }
            reportTorch()
            reportPreview()
            displayManager().registerDisplayListener(this, null)
        }

        private fun rebindPreview(preview: Preview) {
            val provider = provider ?: return
            val analysis = analysis ?: return
            provider.unbind(preview)
            camera = provider.bindToLifecycle(owner, CameraSelector.DEFAULT_BACK_CAMERA, preview, analysis)
        }

        private fun selector(size: Size) = ResolutionSelector.Builder()
            .setAspectRatioStrategy(AspectRatioStrategy.RATIO_16_9_FALLBACK_AUTO_STRATEGY)
            .setResolutionStrategy(
                ResolutionStrategy(size, ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER),
            )
            .build()

        private fun analyze(image: ImageProxy) {
            image.use {
                if (found) return
                val (shareX, shareY) = window
                val crop = centeredCrop(
                    it.width, it.height, it.imageInfo.rotationDegrees, shareX, shareY,
                )
                it.setCropRect(Rect(crop.left, crop.top, crop.left + crop.width, crop.top + crop.height))
                val codes = runCatching { reader.read(it) }.getOrDefault(emptyList())
                    .mapNotNull { code -> code.text?.takeIf(String::isNotEmpty) }
                if (codes.isEmpty()) return
                found = true
                scope.launch {
                    if (session === this@Session) emit(mapOf("type" to "codes", "values" to codes))
                }
            }
        }

        private fun reportPreview() {
            val size = frame ?: return
            val info = camera?.cameraInfo ?: return
            val rotation = displayRotation()
            val handles = producer.handlesCropAndRotation()
            // A surface with the camera's transform shows the picture as it
            // stands in the display's natural orientation.
            val upright = !handles || info.getSensorRotationDegrees(Surface.ROTATION_0) % 180 == 0
            emit(
                mapOf(
                    "type" to "preview",
                    "width" to if (upright) size.width else size.height,
                    "height" to if (upright) size.height else size.width,
                    "turns" to previewQuarterTurns(
                        handles, degreesOf(rotation), info.getSensorRotationDegrees(rotation),
                    ),
                ),
            )
        }

        private fun reportTorch() {
            val info = camera?.cameraInfo ?: return
            val state = when {
                !info.hasFlashUnit() -> "unavailable"
                info.torchState.value == TorchState.ON -> "on"
                else -> "off"
            }
            emit(mapOf("type" to "torch", "state" to state))
        }

        override fun onDisplayChanged(displayId: Int) {
            val rotation = displayRotation()
            preview?.targetRotation = rotation
            analysis?.targetRotation = rotation
            reportPreview()
        }

        override fun onDisplayAdded(displayId: Int) = Unit

        override fun onDisplayRemoved(displayId: Int) = Unit

        fun release() {
            displayManager().unregisterDisplayListener(this)
            camera?.cameraInfo?.torchState?.removeObservers(owner)
            analysis?.clearAnalyzer()
            provider?.let { p -> listOfNotNull(preview, analysis).forEach { p.unbind(it) } }
            producer.setCallback(null)
            producer.release()
            // A frame being read finishes first; the reader goes with the executor.
            analysisExecutor.shutdown()
        }
    }

    private fun displayManager() =
        applicationContext.getSystemService(Context.DISPLAY_SERVICE) as DisplayManager

    private fun displayRotation(): Int {
        val display: Display? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            activity?.display
        } else {
            @Suppress("DEPRECATION")
            activity?.windowManager?.defaultDisplay
        }
        return display?.rotation ?: Surface.ROTATION_0
    }

    private fun degreesOf(rotation: Int) = when (rotation) {
        Surface.ROTATION_90 -> 90
        Surface.ROTATION_180 -> 180
        Surface.ROTATION_270 -> 270
        else -> 0
    }

    // Every code in a picked picture, in the order the reader finds them;
    // empty when there is none or the picture cannot be read.
    private fun decodeImage(uri: Uri, result: MethodChannel.Result) {
        scope.launch {
            runCatching {
                withContext(Dispatchers.IO) {
                    val bitmap = loadBitmap(uri) ?: return@withContext emptyList()
                    try {
                        val reader = BarcodeReader(
                            BarcodeReader.Options(
                                formats = setOf(BarcodeReader.Format.QR_CODE),
                                tryHarder = true,
                                tryRotate = true,
                                tryInvert = true,
                                tryDownscale = true,
                            ),
                        )
                        reader.read(bitmap).mapNotNull { it.text?.takeIf(String::isNotEmpty) }
                    } finally {
                        bitmap.recycle()
                    }
                }
            }.fold(
                onSuccess = { result.success(it) },
                onFailure = { result.error("qr", it.toString(), null) },
            )
        }
    }

    private fun loadBitmap(uri: Uri): Bitmap? {
        val resolver = applicationContext.contentResolver
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
        val options = BitmapFactory.Options().apply {
            inSampleSize = sampleSizeFor(bounds.outWidth, bounds.outHeight, IMAGE_MAX_SIDE)
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        return resolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, options) }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        stop()
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        stop()
        activity = null
    }
}
