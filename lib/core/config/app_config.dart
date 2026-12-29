import 'package:health192_patient/core/config/env.dart';

class AppConfig {
  final String appName;
  final String env;
  final String baseUrl;
  final bool enableLogs;

  const AppConfig({
    required this.appName,
    required this.env,
    required this.baseUrl,
    required this.enableLogs,
  });

  factory AppConfig.fromEnv() {
    return AppConfig(
      appName: Env.appName,
      env: Env.env,
      baseUrl: Env.baseUrl,
      enableLogs: Env.enableLogs,
    );
  }
}
