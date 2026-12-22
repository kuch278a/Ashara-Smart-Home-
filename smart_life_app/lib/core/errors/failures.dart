abstract class Failure {
  final String message;
  final dynamic error;
  final StackTrace? stackTrace;

  const Failure({
    required this.message,
    this.error,
    this.stackTrace,
  });

  @override
  String toString() => 'Failure: $message';
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    required String message,
    dynamic error,
    StackTrace? stackTrace,
  }) : super(message: message, error: error, stackTrace: stackTrace);
}

class DeviceOfflineFailure extends Failure {
  const DeviceOfflineFailure({
    required String message,
    dynamic error,
    StackTrace? stackTrace,
  }) : super(message: message, error: error, stackTrace: stackTrace);
}

class AuthFailure extends Failure {
  const AuthFailure({
    required String message,
    dynamic error,
    StackTrace? stackTrace,
  }) : super(message: message, error: error, stackTrace: stackTrace);
}

class PairingFailure extends Failure {
  const PairingFailure({
    required String message,
    dynamic error,
    StackTrace? stackTrace,
  }) : super(message: message, error: error, stackTrace: stackTrace);
}

class StorageFailure extends Failure {
  const StorageFailure({
    required String message,
    dynamic error,
    StackTrace? stackTrace,
  }) : super(message: message, error: error, stackTrace: stackTrace);
}
