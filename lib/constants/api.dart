import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rpskindisease/utils/log_util.dart';

class ApiConfig {
  ApiConfig._();

  static const String _fallbackBaseUrl =
      "https://5e05-2402-4000-b18f-7fea-9c29-6c94-8cc3-813a.ngrok-free.app";

  static String _baseUrl = _fallbackBaseUrl;

  static String get baseUrl => _baseUrl;

  static Future<void> init() async {
    AppLogger.info('Loading API base URL from Firestore config/prediction...');
    try {
      final DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection("config")
          .doc("prediction")
          .get();

      if (!snapshot.exists) {
        AppLogger.warning(
            'Firestore config/prediction not found. Using fallback base URL.');
        return;
      }

      final Map<String, dynamic>? data =
          snapshot.data() as Map<String, dynamic>?;
      final String? remoteUrl = data?["url"]?.toString();

      if (remoteUrl != null && remoteUrl.trim().isNotEmpty) {
        _baseUrl = remoteUrl.trim();
        AppLogger.success('Base URL loaded: $_baseUrl');
      } else {
        AppLogger.warning(
            'Firestore URL was empty. Keeping fallback base URL.');
      }
    } catch (e, st) {
      AppLogger.error(
          'Failed to load base URL from Firestore. Using fallback URL.', st);
      // Keep fallback URL when remote config is unavailable.
    }
  }
}
