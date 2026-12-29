package com.masar.app

import android.content.Context
import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import java.util.Locale

/**
 * The app is Arabic only, and Google Maps picks its label language from the
 * process locale. Fixing it here keeps street names Arabic on every device.
 */
class MainActivity : FlutterActivity() {
    override fun attachBaseContext(newBase: Context) {
        val arabic = Locale.forLanguageTag("ar")
        Locale.setDefault(arabic)
        val configuration = Configuration(newBase.resources.configuration)
        configuration.setLocale(arabic)
        super.attachBaseContext(newBase.createConfigurationContext(configuration))
    }
}
