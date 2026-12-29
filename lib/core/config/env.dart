import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract class Env {
  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
  }

  static String get appName => dotenv.get('APP_NAME', fallback: '192 Health System');
  static String get env => dotenv.get('ENV', fallback: 'dev');
  static String get baseUrl => dotenv.get('BASE_URL', fallback: 'http://10.0.2.2:8000');
  static String get apiPrefix => dotenv.get('API_PREFIX', fallback: '/api/v1/mobile');
  static String get apiBaseUrl => '$baseUrl$apiPrefix';
  
  static int get connectTimeoutMs =>
      int.tryParse(dotenv.get('CONNECT_TIMEOUT_MS', fallback: '15000')) ?? 15000;
  static int get receiveTimeoutMs =>
      int.tryParse(dotenv.get('RECEIVE_TIMEOUT_MS', fallback: '30000')) ?? 30000;
      
  static String get razorpayKeyId => dotenv.get('RAZORPAY_KEY_ID', fallback: '');
  static bool get fcmEnabled =>
      dotenv.get('FCM_ENABLED', fallback: 'true').toLowerCase() == 'true';
  static bool get enableLogs =>
      dotenv.get('ENABLE_LOGS', fallback: 'true').toLowerCase() == 'true';
  static String get supportPhone => dotenv.get('SUPPORT_PHONE', fallback: '+91 1800 192 0000');
  static String get grievanceOfficerEmail =>
      dotenv.get('GRIEVANCE_OFFICER_EMAIL', fallback: 'grievance@192health.com');

  static bool get isDev => env == 'dev';
  static bool get isStaging => env == 'staging';
  static bool get isProd => env == 'prod';
}
