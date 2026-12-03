import 'package:flutter/foundation.dart';
import 'package:smart_auth/smart_auth.dart';

class OtpAutoFillHelper {
  final SmartAuth _smartAuth = SmartAuth.instance;
  bool _isListening = false;

  Future<void> listenForCode({
    required Function(String code) onCodeReceived,
  }) async {
    if (_isListening) return;
    _isListening = true;
    try {
      final res = await _smartAuth.getSmsWithUserConsentApi(
        matcher: r'\d{4,6}',
      );
      _isListening = false;
      if (res.data != null) {
        final code = res.data!.code;
        if (code != null && code.isNotEmpty) {
          onCodeReceived(code);
          return;
        }
        final sms = res.data!.sms;
        final regExp = RegExp(r'\b\d{4,6}\b');
        final match = regExp.firstMatch(sms);
        if (match != null) {
          final extracted = match.group(0);
          if (extracted != null && extracted.isNotEmpty) {
            onCodeReceived(extracted);
          }
        }
      }
    } catch (e) {
      _isListening = false;
      debugPrint('OtpAutoFillHelper error: $e');
    }
  }

  void unregisterListener() {
    if (_isListening) {
      _isListening = false;
      try {
        _smartAuth.removeUserConsentApiListener();
      } catch (e) {
        debugPrint('OtpAutoFillHelper remove listener error: $e');
      }
    }
  }
}
