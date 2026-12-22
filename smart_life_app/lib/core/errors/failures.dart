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
    required super.message,
    super.error,
    super.stackTrace,
  });
}

class DeviceOfflineFailure extends Failure {
  const DeviceOfflineFailure({
    required super.message,
    super.error,
    super.stackTrace,
  });
}

class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.error,
    super.stackTrace,
  });
}

class PairingFailure extends Failure {
  const PairingFailure({
    required super.message,
    super.error,
    super.stackTrace,
  });
}

class StorageFailure extends Failure {
  const StorageFailure({
    required super.message,
    super.error,
    super.stackTrace,
  });
}
