class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );
  static const Duration defaultTimeout = Duration(seconds: 15);
  static const Duration uploadTimeout = Duration(seconds: 60);
  static const Duration facilitySearchTimeout = Duration(seconds: 10);
}

class RetryConfig {
  static const int maxRetries = 2;
  static const Duration initialDelay = Duration(seconds: 1);
  static const double backoffMultiplier = 2.0;
}
