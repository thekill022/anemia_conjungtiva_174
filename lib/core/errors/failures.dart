abstract class Failure {
  final String message;

  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ServerFailure extends Failure {
  final int statusCode;

  const ServerFailure(super.message, this.statusCode);
}

class LocationFailure extends Failure {
  const LocationFailure(super.message);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure(super.message);
}
