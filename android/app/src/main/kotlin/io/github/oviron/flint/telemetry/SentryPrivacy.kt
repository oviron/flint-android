package io.github.oviron.flint.telemetry

import io.github.oviron.flint.common.telemetry.TelemetryScrubber
import io.sentry.SentryEvent
import io.sentry.protocol.App
import io.sentry.protocol.Device

// What of a Sentry event may leave the phone. Sentry fills in more than a
// crash report needs: an installation id, a hash of the app on the device,
// boot time, memory, storage, the screen. beforeSend keeps an allow-list.
object SentryPrivacy {
    // Contexts kept whole; device and app are rebuilt from their allow-lists.
    private val kept = setOf("os", "runtime", "culture")

    fun strip(event: SentryEvent) {
        event.user = null
        val contexts = event.contexts
        val device = contexts.device
        val app = contexts.app
        contexts.keys().toList().filterNot { it in kept }.forEach { contexts.remove(it) }
        device?.let { contexts.setDevice(allowed(it)) }
        app?.let { contexts.setApp(allowed(it)) }
    }

    private fun allowed(device: Device) = Device().apply {
        manufacturer = device.manufacturer
        brand = device.brand
        model = device.model
        family = device.family
        archs = device.archs
        setSimulator(device.isSimulator)
    }

    private fun allowed(app: App) = App().apply {
        appName = app.appName
        appVersion = app.appVersion
        appIdentifier = app.appIdentifier
        appBuild = app.appBuild
        buildType = app.buildType
    }

    // Texts only; stack frames stay as they are.
    fun scrub(event: SentryEvent) {
        event.message?.let { message ->
            message.formatted = message.formatted?.let(TelemetryScrubber::scrub)
            message.message = message.message?.let(TelemetryScrubber::scrub)
            message.params = message.params?.map(TelemetryScrubber::scrub)
        }
        event.exceptions?.forEach { it.value = it.value?.let(TelemetryScrubber::scrub) }
        event.extras?.toMap()?.forEach { (key, value) ->
            if (value is String) event.setExtra(key, TelemetryScrubber.scrub(value))
        }
        event.breadcrumbs?.forEach { crumb ->
            crumb.message = crumb.message?.let(TelemetryScrubber::scrub)
            crumb.data.toMap().forEach { (key, value) ->
                if (value is String) crumb.setData(key, TelemetryScrubber.scrub(value))
            }
        }
    }
}
