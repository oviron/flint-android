package io.github.oviron.flint.common.modules

abstract class Module {
    protected open fun onInstall() {}

    protected abstract fun onUninstall()

    fun install() {
        onInstall()
    }

    fun uninstall() {
        onUninstall()
    }
}
