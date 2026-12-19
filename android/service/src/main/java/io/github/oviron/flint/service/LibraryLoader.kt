package io.github.oviron.flint.service

import android.content.Context
import io.github.oviron.flint.common.ActiveLibs
import io.github.oviron.flint.common.Logger
import java.io.File
import java.io.IOException

object LibraryLoader {
    private var attempted: Boolean = false

    // The active dir the core was loaded from; null when it came from the APK.
    @Volatile
    var loadedFrom: String? = null
        private set

    @Synchronized
    fun load(context: Context) {
        if (attempted) return
        val adapter = CoreRegistry.current
        val label = adapter.label
        val selected = ActiveLibs.pointerFor(context, label)
        // Only a core as Flint installed it runs: under its libs folder, each .so
        // as hashed when its signatures checked. One that lost a file (deleted,
        // storage cleared) or changed would otherwise be skipped without a word,
        // or worse, loaded, while the user thinks it is the one they picked.
        val check = selected?.let { ActiveLibs.check(context, it, adapter.requiredSo) }
        val rejection = check?.rejection
        if (selected != null && rejection != null) {
            markFailed(context, label, selected, rejection)
            Logger.e("LibraryLoader", "active $label dir refused ($rejection); pointer cleared")
        }
        val active = selected.takeIf { rejection == null }
        // The folder as checked, links resolved: what was hashed is what loads.
        val folder = check?.folder?.takeIf { active != null }
        // Target 37 refuses to System.load a writable .so; installs before that were writable.
        folder?.let { adapter.requiredSo.forEach { so -> File(it, so).setReadOnly() } }
        val dir = folder?.path ?: context.applicationInfo.nativeLibraryDir
        Logger.i("LibraryLoader", "loading core=${adapter.label} from=$dir")
        adapter.load(dir)
        if (adapter.isLoaded()) {
            loadedFrom = active
            attempted = true
            Logger.i("LibraryLoader", "loaded core=${adapter.label} from=$dir")
            return
        }
        // A validated active dir that failed to load (e.g. ABI mismatch) has already mapped
        // a bad .so into this process; retrying bundled in-process can't recover it (the
        // linker caches by soname). Clear the pointer so the next launch loads bundled
        // cleanly. attempted stays false so a transient bundled failure can still retry.
        if (active != null) {
            markFailed(context, label, active, adapter.loadFailureReason())
            Logger.e("LibraryLoader", "active $label dir failed to load; pointer cleared")
        }
        // Fall back to bundled libmihomo if the default Concord core fails to load.
        if (adapter === ConcordAdapter) {
            Logger.e("LibraryLoader", "concord load failed (${adapter.loadFailureReason()}); falling back to mihomo")
            val fallbackDir = context.applicationInfo.nativeLibraryDir
            CoreRegistry.use(MihomoAdapter)
            MihomoAdapter.load(fallbackDir)
            if (MihomoAdapter.isLoaded()) {
                loadedFrom = null
                attempted = true
                Logger.i("LibraryLoader", "loaded fallback core=mihomo from=$fallbackDir")
                return
            }
        }
        throw IllegalStateException("${adapter.label}.load failed (dir=$dir)")
    }

    // A failure that cannot be written is logged: the bundled core still loads,
    // and the next start checks the selection again.
    private fun markFailed(context: Context, label: String, dir: String, reason: String) {
        try {
            ActiveLibs.markFailed(context, label, dir, reason)
        } catch (e: IOException) {
            Logger.e("LibraryLoader", "load failure not recorded: ${e.javaClass.simpleName}")
        }
    }
}
