package com.turanterzi.coloringworld

import com.google.android.play.agesignals.AgeSignalsAccessRequest
import com.google.android.play.agesignals.AgeSignalsManager
import com.google.android.play.agesignals.AgeSignalsManagerFactory
import com.google.android.play.agesignals.AgeSignalsRequest
import com.google.android.play.agesignals.ApplicableAgeFeaturesRequest
import com.google.android.play.agesignals.model.AgeSignalsStatus
import com.google.android.play.agesignals.model.ApplicableAgeFeature
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AGE_SIGNAL_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "requestAgeSignal") {
                    requestAgeSignalIfRequired()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    // Requests the Play age signal only where Play reports that sharing is
    // mandatory (laws that require apps to request it). Elsewhere nothing is
    // requested, so a sharing prompt is never shown to a child. The result is
    // discarded: it is not stored, logged or shared. Every failure is ignored.
    private fun requestAgeSignalIfRequired() {
        try {
            val manager = AgeSignalsManagerFactory.create(applicationContext)
            manager.getApplicableAgeFeatures(ApplicableAgeFeaturesRequest.builder().build())
                .addOnSuccessListener { featuresResult ->
                    if (featuresResult.features().contains(ApplicableAgeFeature.MANDATORY_SHARING)) {
                        requestAccessAndCheck(manager)
                    }
                }
                .addOnFailureListener { }
        } catch (ignored: Exception) {
        }
    }

    private fun requestAccessAndCheck(manager: AgeSignalsManager) {
        try {
            val accessRequest = AgeSignalsAccessRequest.builder().setActivity(this).build()
            manager.requestAgeSignalsAccess(accessRequest)
                .addOnSuccessListener { accessResult ->
                    if (accessResult.ageSignalsStatus() == AgeSignalsStatus.SHARED) {
                        manager.checkAgeSignals(AgeSignalsRequest.builder().build())
                            .addOnSuccessListener { }
                            .addOnFailureListener { }
                    }
                }
                .addOnFailureListener { }
        } catch (ignored: Exception) {
        }
    }

    companion object {
        private const val AGE_SIGNAL_CHANNEL = "com.turanterzi.coloringworld/age_signal"
    }
}
