package com.example.counter_project

import android.location.Address
import android.location.Geocoder
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.Locale

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "counter_project/location")
            .setMethodCallHandler { call, result ->
                if (call.method != "lookupAddress") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val latitude = call.argument<Double>("latitude")
                val longitude = call.argument<Double>("longitude")
                if (latitude == null || longitude == null || !Geocoder.isPresent()) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                lookupAddress(latitude, longitude, result)
            }
    }

    @Suppress("DEPRECATION")
    private fun lookupAddress(latitude: Double, longitude: Double, result: MethodChannel.Result) {
        val geocoder = Geocoder(applicationContext, Locale.forLanguageTag("id-ID"))
        fun sendAddress(address: Address?) {
            result.success(address?.let {
                mapOf(
                    "countryCode" to it.countryCode,
                    "adminArea" to it.adminArea,
                    "subAdminArea" to it.subAdminArea,
                    "locality" to it.locality,
                )
            })
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            geocoder.getFromLocation(latitude, longitude, 1, object : Geocoder.GeocodeListener {
                override fun onGeocode(addresses: MutableList<Address>) {
                    sendAddress(addresses.firstOrNull())
                }

                override fun onError(errorMessage: String?) {
                    sendAddress(null)
                }
            })
        } else {
            Thread {
                try {
                    sendAddress(geocoder.getFromLocation(latitude, longitude, 1)?.firstOrNull())
                } catch (_: IOException) {
                    sendAddress(null)
                }
            }.start()
        }
    }
}
