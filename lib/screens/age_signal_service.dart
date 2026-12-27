import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Asks the operating system for the user's age-range signal where a law
/// requires apps to request it (for example California AB 1043).
///
/// The platform side only makes the request when the system reports that it is
/// legally required, so no prompt is ever shown elsewhere. The answer is
/// intentionally discarded: it is not stored, logged or shared, and the app
/// behaves the same whatever it is. Every failure is ignored so the app keeps
/// working when the platform API is unavailable.
class AgeSignalService {
  AgeSignalService._();

  static const MethodChannel _channel =
      MethodChannel('com.turanterzi.coloringworld/age_signal');

  static Future<void> requestIfRequired() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    try {
      await _channel
          .invokeMethod<void>('requestAgeSignal')
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      // Unavailable, timed out or failed: nothing to do.
    }
  }
}
