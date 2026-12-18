package com.felnanuke.google_cast

import android.content.Context
import android.content.pm.PackageManager
import com.google.android.gms.cast.LaunchOptions
import com.google.android.gms.cast.framework.CastOptions
import com.google.android.gms.cast.framework.OptionsProvider
import com.google.android.gms.cast.framework.SessionProvider
import com.google.android.gms.cast.framework.media.CastMediaOptions
import com.google.android.gms.cast.framework.media.NotificationOptions

private const val RECEIVER_APPLICATION_ID_METADATA =
    "com.felnanuke.google_cast.RECEIVER_APPLICATION_ID"

/**
 * Google Cast options provider for Flutter Google Cast plugin
 * 
 * This class provides Cast framework configuration options that are set up
 * during plugin initialization. It implements the OptionsProvider interface
 * required by the Google Cast SDK for Android.
 *
 * The options can be configured dynamically through Flutter. The native
 * receiver-ID resource is the cold-process fallback used by the Cast SDK's
 * ReconnectionService before the Dart isolate is running.
 *
 * @author LUIZ FELIPE ALVES LIMA
 * @since Android API 21 (Android 5.0)
 */
class GoogleCastOptionsProvider : OptionsProvider {
    
    companion object {
        /**
         * Cast options configured by the Flutter plugin
         * 
         * These options are set by the CastContextMethodChannel during
         * Cast context initialization and include receiver application ID,
         * launch options, and other Cast framework configuration.
         */
        @Volatile
        private var configuredOptions: CastOptions? = null

        var options: CastOptions
            get() = checkNotNull(configuredOptions) {
                "Google Cast options have not been configured"
            }
            set(value) {
                configuredOptions = value
            }

        internal fun buildOptions(
            receiverApplicationId: String,
            androidReceiverCompatible: Boolean,
        ): CastOptions {
            val launchOptions = LaunchOptions.Builder()
                .setAndroidReceiverCompatible(androidReceiverCompatible)
                .build()
            val mediaOptions = CastMediaOptions.Builder()
                .setNotificationOptions(NotificationOptions.Builder().build())
                .build()
            return CastOptions.Builder()
                .setReceiverApplicationId(receiverApplicationId)
                .setLaunchOptions(launchOptions)
                .setResumeSavedSession(true)
                .setEnableReconnectionService(true)
                .setCastMediaOptions(mediaOptions)
                .build()
        }
        
        /**
         * Whether to stop casting when the app is terminated
         * 
         * When true, the plugin will automatically end the cast session
         * and stop casting on the receiver when the app is killed.
         * Default is false (casting continues after app is closed).
         */
        var stopCastingOnAppTerminated: Boolean = false
    }
    
    /**
     * Provides Cast options to the Google Cast framework
     * 
     * @param context Android application context
     * @return Configured Cast options for the framework
     */
    override fun getCastOptions(context: Context): CastOptions {
        configuredOptions?.let { return it }
        return synchronized(this) {
            configuredOptions ?: buildOptions(
                receiverApplicationId = readReceiverApplicationId(context),
                androidReceiverCompatible = true,
            ).also { configuredOptions = it }
        }
    }

    @Suppress("DEPRECATION")
    private fun readReceiverApplicationId(context: Context): String {
        val applicationInfo = context.packageManager.getApplicationInfo(
            context.packageName,
            PackageManager.GET_META_DATA,
        )
        val receiverApplicationId = checkNotNull(
            applicationInfo.metaData?.getString(RECEIVER_APPLICATION_ID_METADATA),
        ) {
            "Missing application meta-data $RECEIVER_APPLICATION_ID_METADATA"
        }
        check(receiverApplicationId.isNotBlank()) {
            "Application meta-data $RECEIVER_APPLICATION_ID_METADATA is blank"
        }
        return receiverApplicationId
    }

    /**
     * Provides additional session providers for custom Cast functionality
     * 
     * Currently returns null as no additional session providers are needed
     * for basic Cast functionality.
     * 
     * @param context Android application context
     * @return List of additional session providers, or null if none needed
     */
    override fun getAdditionalSessionProviders(context: Context): MutableList<SessionProvider>? {
        return null
    }
}
