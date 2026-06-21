class ServerException implements Exception {
  final String message;
  final int statusCode;

  const ServerException(this.message, this.statusCode);
}

class NetworkException implements Exception {
  final String message;

  const NetworkException(this.message);
}

class ApiTimeoutException implements Exception {
  final String message;

  const ApiTimeoutException(this.message);
}

class LocationPermissionException implements Exception {
  final String message;

  const LocationPermissionException(this.message);
}

class LocationDisabledException implements Exception {
  final String message;

  const LocationDisabledException(this.message);
}
