package io.github.oviron.flint.common

import com.google.gson.Gson

// One instance for the whole app: Gson is thread-safe and caches its adapters.
val gson = Gson()
