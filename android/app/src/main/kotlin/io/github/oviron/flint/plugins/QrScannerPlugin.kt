package io.github.oviron.flint.plugins

import android.app.Activity
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Rect
import android.hardware.display.DisplayManager
import android.net.Uri
import android.os.Build
import android.util.Rational
import android.util.Size
import android.view.Display
import android.view.Surface
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.SurfaceRequest
import androidx.camera.core.TorchState
import androidx.camera.core.UseCaseGroup
import androidx.camera.core.ViewPort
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
import io.github.oviron.flint.common.FrameCrop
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
import kotlin.math.roundToInt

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

/**
 * The screen the camera's picture fills, [width] by [height], and the side of
 * the square scan window in its middle, in the same units.
 */
private data class ScanWindow(val width: Double, val height: Double, val side: Double) {
    val shareX get() = side / width
    val shareY get() = side / height

    // Hundredths keep the screen's shape closely enough.
    fun aspect() = Rational(hundredths(width), hundredths(height))

    private fun hundredths(value: Double) = (value * 100).roundToInt().coerceAtLeast(1)
}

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

    // The screen the picture fills and the scan window on it, as the app
    // last set them; the camera is bound only once they are known.
    @Volatile
    private var window: ScanWindow? = null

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
                val args = call.arguments as List<*>
                window = ScanWindow(
                    (args[0] as Number).toDouble(),
                    (args[1] as Number).toDouble(),
                    (args[2] as Number).toDouble(),
                )
                session?.bindIfChanged()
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
            runCatching {
                current.provider = future.get()
                current.bindIfChanged()
            }.onFailure(::fail)
        }, ContextCompat.getMainExecutor(applicationContext))
    }

    private fun fail(error: Throwable) {
        emit(mapOf("type" to "error", "message" to error.toString()))
        stop()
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
        private val main = ContextCompat.getMainExecutor(applicationContext)
        private val analysisExecutor: ExecutorService = Executors.newSingleThreadExecutor()
        private val reader = BarcodeReader(
            BarcodeReader.Options(formats = setOf(BarcodeReader.Format.QR_CODE), tryRotate = true),
        )
        private val preview = Preview.Builder().setResolutionSelector(selector(PREVIEW_SIZE)).build()
        private val analysis = ImageAnalysis.Builder()
            .setResolutionSelector(selector(ANALYSIS_SIZE))
            .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
            .build()
        var provider: ProcessCameraProvider? = null
        private var frame: Size? = null

        // What the use cases were last bound for: the window and the
        // display's rotation.
        private var bound: Pair<ScanWindow, Int>? = null
        private var released = false
        var camera: Camera? = null
            private set

        @Volatile
        private var found = false

        init {
            preview.setSurfaceProvider(main, ::provideSurface)
            analysis.setAnalyzer(analysisExecutor, ::analyze)
            producer.setCallback(object : TextureRegistry.SurfaceProducer.Callback {
                // The engine made a new surface (back from the background):
                // the preview has to be pointed at it again.
                override fun onSurfaceAvailable() {
                    if (session === this@Session) rebind()
                }
            })
            displayManager().registerDisplayListener(this, null)
        }

        // A request that comes after the session ended gets no surface: the
        // producer is gone.
        private fun provideSurface(request: SurfaceRequest) {
            if (released || session !== this) {
                request.willNotProvideSurface()
                return
            }
            val size = request.resolution
            producer.setSize(size.width, size.height)
            request.provideSurface(producer.surface, main) {}
            frame = size
            reportPreview()
        }

        /**
         * Binds the camera once the window is known, and again when the
         * window or the display's rotation changes: the use cases share one
         * view port, the part of the picture the screen shows, so the preview
         * and the frames that are read agree whatever their own sizes.
         */
        fun bindIfChanged() {
            val window = window ?: return
            if (released || provider == null) return
            if (bound == window to displayRotation()) return
            rebind()
        }

        private fun rebind() {
            val provider = provider ?: return
            val window = window ?: return
            if (released) return
            runCatching {
                val rotation = displayRotation()
                preview.targetRotation = rotation
                analysis.targetRotation = rotation
                val viewPort = ViewPort.Builder(window.aspect(), rotation)
                    .setScaleType(ViewPort.FILL_CENTER)
                    .build()
                val group = UseCaseGroup.Builder()
                    .setViewPort(viewPort)
                    .addUseCase(preview)
                    .addUseCase(analysis)
                    .build()
                camera?.cameraInfo?.torchState?.removeObservers(owner)
                provider.unbindAll()
                camera = provider.bindToLifecycle(owner, CameraSelector.DEFAULT_BACK_CAMERA, group)
                bound = window to rotation
                camera?.cameraInfo?.torchState?.observe(owner) { reportTorch() }
                reportTorch()
                reportPreview()
            }.onFailure(::fail)
        }

        private fun selector(size: Size) = ResolutionSelector.Builder()
            .setAspectRatioStrategy(AspectRatioStrategy.RATIO_16_9_FALLBACK_AUTO_STRATEGY)
            .setResolutionStrategy(
                ResolutionStrategy(size, ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER),
            )
            .build()

        // The frame's crop is the view port, what the screen shows; the scan
        // window is cut from its middle.
        private fun analyze(image: ImageProxy) {
            image.use {
                val window = window
                if (found || window == null) return
                val visible = it.cropRect
                val crop = centeredCrop(
                    FrameCrop(visible.left, visible.top, visible.width(), visible.height()),
                    it.imageInfo.rotationDegrees,
                    window.shareX,
                    window.shareY,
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
            bindIfChanged()
            reportPreview()
        }

        override fun onDisplayAdded(displayId: Int) = Unit

        override fun onDisplayRemoved(displayId: Int) = Unit

        fun release() {
            released = true
            displayManager().unregisterDisplayListener(this)
            camera?.cameraInfo?.torchState?.removeObservers(owner)
            preview.setSurfaceProvider(null)
            analysis.clearAnalyzer()
            provider?.unbind(preview, analysis)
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
