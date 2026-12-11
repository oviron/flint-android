package io.github.oviron.flint.plugins

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import java.io.File
import java.io.IOException
import java.io.ByteArrayOutputStream
import java.io.InputStream
import java.io.OutputStream
import java.net.HttpURLConnection
import java.net.Proxy
import java.net.URI
import java.net.URL
import java.security.cert.CertificateException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean
import javax.net.ssl.HttpsURLConnection
import javax.net.ssl.SSLException
import javax.net.ssl.SSLPeerUnverifiedException

internal class DirectHttpError(val code: String, override val message: String) : Exception(message)

internal data class DirectHttpResponse(val statusCode: Int, val body: String)

internal data class DirectDownloadRequest(
    val id: String,
    val url: String,
    val destPath: String,
    val userAgent: String,
    val maxBytes: Long,
    val expectedSize: Long,
)

internal data class DirectDownloadResponse(
    val statusCode: Int,
    val bytes: Long = 0,
    val body: String = "",
)

internal class ActiveDownload(val cancelled: AtomicBoolean = AtomicBoolean(false)) {
    @Volatile
    var connection: HttpURLConnection? = null

    fun markCancelled() {
        cancelled.set(true)
    }

    fun disconnect() {
        runCatching { connection?.disconnect() }
    }
}

private object PhysicalNetworkSelector {
    fun select(context: Context): Network? {
        val cm = context.getSystemService(ConnectivityManager::class.java) ?: return null
        val active: Network? = cm.activeNetwork
        if (active != null && isUsablePhysical(cm.getNetworkCapabilities(active))) {
            return active
        }
        @Suppress("DEPRECATION")
        val candidates = cm.allNetworks.mapNotNull { net ->
            val caps = cm.getNetworkCapabilities(net)
            if (caps != null && isUsablePhysical(caps)) net to caps else null
        }
        return candidates.maxWithOrNull(
            compareBy<Pair<Network, NetworkCapabilities>>(
                { it.second.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) },
                { transportRank(it.second) },
            ),
        )?.first
    }

    private fun isUsablePhysical(caps: NetworkCapabilities?): Boolean {
        return caps != null &&
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
            caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
    }

    private fun transportRank(caps: NetworkCapabilities): Int = when {
        caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> 3
        caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> 2
        caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> 1
        else -> 0
    }
}

private fun isCertVerificationFailure(error: Throwable): Boolean {
    var current: Throwable? = error
    while (current != null) {
        if (current is SSLPeerUnverifiedException || current is CertificateException) {
            return true
        }
        current = current.cause
    }
    return false
}

/**
 * Fetches GitHub release metadata and APKs over the active physical
 * (`NET_CAPABILITY_NOT_VPN`) network with `Proxy.NO_PROXY` so neither Flint's
 * VPN tunnel (e.g. `MATCH,REJECT`) nor system HTTP proxy settings block
 * in-app updates.
 */
internal class UpdateHttpClient {
    companion object {
        private const val CONNECT_TIMEOUT_MS = 15_000
        private const val TEXT_READ_TIMEOUT_MS = 30_000
        private const val DOWNLOAD_READ_TIMEOUT_MS = 60_000
        private const val MAX_REDIRECTS = 6
        private const val MAX_TEXT_BYTES = 2 * 1024 * 1024
        private const val MAX_ERROR_BODY_BYTES = 4 * 1024
        private const val MAX_APK_BYTES = 200L * 1024 * 1024
        private const val COPY_BUFFER_BYTES = 16 * 1024
        private const val PROGRESS_INTERVAL_MS = 150L
        private const val GITHUB_USERCONTENT_SUFFIX = ".githubusercontent.com"

        // [destPath], links resolved, when it is inside [updatesDir]; null when it is not.
        internal fun confinedTarget(updatesDir: File, destPath: String): File? {
            val prefix = updatesDir.canonicalPath + File.separator
            return File(destPath).canonicalFile.takeIf { it.path.startsWith(prefix) }
        }

        // At most [maxBytes] of [stream] as text. Past the limit the answer is cut
        // ([truncate]) or refused. The buffer grows with what arrives: a short
        // answer does not cost the limit in memory.
        internal fun readBoundedUtf8(stream: InputStream, maxBytes: Int, truncate: Boolean): String {
            val out = ByteArrayOutputStream(minOf(maxBytes, COPY_BUFFER_BYTES))
            val buffer = ByteArray(COPY_BUFFER_BYTES)
            while (out.size() < maxBytes) {
                val n = stream.read(buffer, 0, minOf(buffer.size, maxBytes - out.size()))
                if (n < 0) break
                out.write(buffer, 0, n)
            }
            if (!truncate && out.size() == maxBytes && stream.read() != -1) {
                throw DirectHttpError("size_limit", "Response exceeds size limit")
            }
            return out.toString(Charsets.UTF_8.name())
        }

        internal fun isTrustedReleaseUrl(rawUrl: String): Boolean {
            val uri = runCatching { URI(rawUrl) }.getOrNull()
            val host = uri?.host?.lowercase().orEmpty()
            val schemeOk = uri != null && uri.scheme.equals("https", ignoreCase = true)
            val userInfoClean = uri != null && uri.rawUserInfo.isNullOrEmpty()
            val hostTrusted = host == "github.com" ||
                host == "api.github.com" ||
                (host.endsWith(GITHUB_USERCONTENT_SUFFIX) &&
                    host.length > GITHUB_USERCONTENT_SUFFIX.length &&
                    !host.startsWith("."))
            return schemeOk && userInfoClean && hostTrusted
        }
    }

    private val activeDownloads = ConcurrentHashMap<String, ActiveDownload>()

    fun beginDownload(id: String): ActiveDownload {
        val handle = ActiveDownload()
        if (activeDownloads.putIfAbsent(id, handle) != null) {
            fail("invalid_args", "Download id already active")
        }
        return handle
    }

    fun markDownloadCancelled(id: String): ActiveDownload? {
        return activeDownloads[id]?.also { it.markCancelled() }
    }

    fun cancelAll(): List<ActiveDownload> {
        val snapshot = activeDownloads.values.toList()
        for (handle in snapshot) {
            handle.markCancelled()
        }
        activeDownloads.clear()
        return snapshot
    }

    fun getText(
        context: Context,
        initialUrl: String,
        headers: Map<String, String>,
    ): DirectHttpResponse {
        val network = requirePhysicalNetwork(context)
        return followRedirects(
            network = network,
            initialUrl = initialUrl,
            headers = headers,
            readTimeoutMs = TEXT_READ_TIMEOUT_MS,
            handle = null,
        ) { conn, statusCode ->
            val body = if (statusCode >= 400) {
                readErrorBodySafe(conn, handle = null)
            } else {
                conn.inputStream?.use { readBoundedUtf8(it, MAX_TEXT_BYTES, truncate = false) }.orEmpty()
            }
            DirectHttpResponse(statusCode = statusCode, body = body)
        }
    }

    fun downloadFile(
        context: Context,
        request: DirectDownloadRequest,
        handle: ActiveDownload,
        onProgress: (received: Long, total: Long) -> Unit,
    ): DirectDownloadResponse {
        var destFile: File? = null
        try {
            checkNotCancelled(handle)
            destFile = resolveConfinedTarget(context, request.destPath)
            val effectiveLimit = request.maxBytes.coerceIn(1L, MAX_APK_BYTES)
            val network = requirePhysicalNetwork(context)
            val headers = mapOf(
                "User-Agent" to request.userAgent,
                "Accept-Encoding" to "identity",
            )
            return followRedirects(
                network = network,
                initialUrl = request.url,
                headers = headers,
                readTimeoutMs = DOWNLOAD_READ_TIMEOUT_MS,
                handle = handle,
            ) { conn, statusCode ->
                handleDownloadResponse(conn, statusCode, destFile, effectiveLimit, request.expectedSize, handle, onProgress)
            }
        } catch (e: Exception) {
            destFile?.delete()
            if (handle.cancelled.get()) fail("cancelled", "Download cancelled")
            throw e
        } finally {
            activeDownloads.remove(request.id, handle)
        }
    }

    private fun handleDownloadResponse(
        conn: HttpsURLConnection,
        statusCode: Int,
        destFile: File,
        maxBytes: Long,
        expectedSize: Long,
        handle: ActiveDownload,
        onProgress: (received: Long, total: Long) -> Unit,
    ): DirectDownloadResponse {
        if (statusCode >= 400) {
            return DirectDownloadResponse(statusCode = statusCode, body = readErrorBodySafe(conn, handle))
        }
        val bytes = streamToFile(conn, destFile, maxBytes, expectedSize, handle, onProgress)
        return DirectDownloadResponse(statusCode = statusCode, bytes = bytes)
    }

    private fun readErrorBodySafe(conn: HttpsURLConnection, handle: ActiveDownload?): String {
        checkNotCancelled(handle)
        return runCatching {
            conn.errorStream?.use { readBoundedUtf8(it, MAX_ERROR_BODY_BYTES, truncate = true) }.orEmpty()
        }.getOrElse {
            checkNotCancelled(handle)
            ""
        }
    }

    private fun <T> followRedirects(
        network: Network,
        initialUrl: String,
        headers: Map<String, String>,
        readTimeoutMs: Int,
        handle: ActiveDownload?,
        onFinalResponse: (HttpsURLConnection, Int) -> T,
    ): T {
        var currentUrl = initialUrl
        var hops = 0
        while (hops < MAX_REDIRECTS) {
            hops++
            checkNotCancelled(handle)
            if (!isTrustedReleaseUrl(currentUrl)) {
                fail("untrusted_url", "Untrusted release download host")
            }
            var conn: HttpsURLConnection? = null
            try {
                conn = openHttpsConnection(network, currentUrl, headers, readTimeoutMs)
                handle?.connection = conn
                checkNotCancelled(handle)
                val statusCode = conn.responseCode
                if (statusCode in 300..399) {
                    currentUrl = resolveRedirectUrl(currentUrl, conn.getHeaderField("Location"))
                    continue
                }
                return onFinalResponse(conn, statusCode)
            } catch (e: DirectHttpError) {
                throw e
            } catch (e: Exception) {
                throw classifyException(e, handle)
            } finally {
                if (conn != null && handle?.connection === conn) {
                    handle.connection = null
                }
                runCatching { conn?.disconnect() }
            }
        }
        fail("redirect_error", "Too many redirects while fetching release")
    }

    private fun checkNotCancelled(handle: ActiveDownload?) {
        if (handle?.cancelled?.get() == true) {
            fail("cancelled", "Download cancelled")
        }
    }

    private fun resolveRedirectUrl(currentUrl: String, location: String?): String {
        if (location.isNullOrEmpty()) {
            fail("redirect_error", "Redirect without Location header")
        }
        return runCatching { URL(URL(currentUrl), location).toString() }
            .getOrElse { fail("redirect_error", "Invalid redirect Location header") }
    }

    private fun openHttpsConnection(
        network: Network,
        rawUrl: String,
        headers: Map<String, String>,
        readTimeoutMs: Int,
    ): HttpsURLConnection {
        val url = URL(rawUrl)
        val conn = network.openConnection(url, Proxy.NO_PROXY) as? HttpsURLConnection
            ?: fail("transport_error", "Expected HTTPS connection")
        conn.instanceFollowRedirects = false
        conn.connectTimeout = CONNECT_TIMEOUT_MS
        conn.readTimeout = readTimeoutMs
        conn.requestMethod = "GET"
        for ((key, value) in headers) {
            if (key.equals("Authorization", ignoreCase = true)) continue
            conn.setRequestProperty(key, value)
        }
        return conn
    }

    private fun streamToFile(
        conn: HttpsURLConnection,
        destFile: File,
        maxBytes: Long,
        expectedSize: Long,
        handle: ActiveDownload,
        onProgress: (received: Long, total: Long) -> Unit,
    ): Long {
        val output = openTargetStream(destFile)
        val headerLength = conn.contentLengthLong
        val total = if (headerLength > 0L) headerLength else expectedSize
        val received = try {
            conn.inputStream.use { input ->
                copyWithLimit(input, output, maxBytes, total, handle, onProgress)
            }
        } catch (e: Exception) {
            runCatching { output.close() }
            throw e
        }
        closeTargetStream(output)
        onProgress(received, total)
        return received
    }

    private fun openTargetStream(destFile: File): OutputStream {
        return runCatching {
            destFile.parentFile?.mkdirs()
            if (destFile.exists()) destFile.delete()
            destFile.outputStream()
        }.getOrElse { e ->
            fail("storage_error", e.message ?: "Failed to open download file")
        }
    }

    private fun closeTargetStream(output: OutputStream) {
        runCatching { output.close() }.getOrElse { e ->
            fail("storage_error", e.message ?: "Failed to close download file")
        }
    }

    private fun copyWithLimit(
        input: InputStream,
        output: OutputStream,
        maxBytes: Long,
        total: Long,
        handle: ActiveDownload,
        onProgress: (received: Long, total: Long) -> Unit,
    ): Long {
        var received = 0L
        var lastEmitMs = 0L
        val buffer = ByteArray(COPY_BUFFER_BYTES)
        while (true) {
            checkNotCancelled(handle)
            val read = input.read(buffer)
            if (read < 0) break
            received += read
            if (received > maxBytes) fail("size_limit", "APK exceeds size limit")
            writeTargetChunk(output, buffer, read)
            val now = System.currentTimeMillis()
            if (now - lastEmitMs >= PROGRESS_INTERVAL_MS) {
                lastEmitMs = now
                onProgress(received, total)
            }
        }
        runCatching { output.flush() }.getOrElse { e ->
            fail("storage_error", e.message ?: "Failed to flush download file")
        }
        return received
    }

    private fun writeTargetChunk(output: OutputStream, buffer: ByteArray, length: Int) {
        runCatching { output.write(buffer, 0, length) }.getOrElse { e ->
            fail("storage_error", e.message ?: "Failed to write APK file")
        }
    }

    private fun resolveConfinedTarget(context: Context, destPath: String): File =
        confinedTarget(File(context.cacheDir, "updates"), destPath)
            ?: fail("invalid_path", "Download target outside updates cache")

    private fun classifyException(error: Exception, handle: ActiveDownload?): DirectHttpError {
        if (handle?.cancelled?.get() == true) {
            return DirectHttpError("cancelled", "Download cancelled")
        }
        if (isCertVerificationFailure(error)) {
            return DirectHttpError("tls_error", error.message ?: "TLS certificate verification failed")
        }
        if (error is IOException || error is SSLException) {
            return DirectHttpError("transport_error", error.message ?: "Network transport error")
        }
        return DirectHttpError("transport_error", error.message ?: error.javaClass.simpleName)
    }

    private fun requirePhysicalNetwork(context: Context): Network {
        return PhysicalNetworkSelector.select(context)
            ?: fail("transport_error", "No physical network available")
    }

    private fun fail(code: String, message: String): Nothing {
        throw DirectHttpError(code, message)
    }
}
