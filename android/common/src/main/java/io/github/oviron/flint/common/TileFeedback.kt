package io.github.oviron.flint.common

// The panel-open tile visibly flips state on its own; a toast on top of that
// only repeats it. Collapsed, the panel closes and the toast is the only
// feedback left, so it stays for every non-tile caller too.
fun shouldShowTileActionToast(fromTile: Boolean, collapsePanel: Boolean): Boolean =
    !fromTile || collapsePanel

// A restore of a tunnel that died is silent: Home says «Восстанавливаем…», and
// a start toast would announce what no one asked for.
fun shouldShowStartToast(fromTile: Boolean, collapsePanel: Boolean, restoring: Boolean): Boolean =
    !restoring && shouldShowTileActionToast(fromTile, collapsePanel)

fun tileSubtitle(profileName: String, isRunning: Boolean): String? =
    profileName.takeIf { isRunning && it.isNotBlank() }

// A tile is told of a run state once it settled: mid-change it would show
// «Unavailable» and keep it while nobody looks.
fun tileRefreshes(pending: Boolean): Boolean = !pending

// A start refused before it began (its port taken) changes no run state, so
// nothing else tells a tile that was not listening; it is told it settled, off,
// rather than show «Unavailable» until the shade binds it again.
fun tileRefreshesOnRefusedStart(): Boolean = tileRefreshes(pending = false)
