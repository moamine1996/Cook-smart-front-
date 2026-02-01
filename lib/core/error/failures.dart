// core/error/failures.dart

/// Base class for all failures in the application
abstract class Failure {
  final String message;
  
  const Failure(this.message);
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is Failure && other.message == message;
  }

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => message;
}

/// Failure due to server errors (5xx status codes)
class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error occurred']) : super(message);
}

/// Failure due to network connectivity issues
class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'Network connection failed']) : super(message);
}

/// Failure due to local cache errors
class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error occurred']) : super(message);
}

/// Failure due to invalid input or validation errors
class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'Validation failed']) : super(message);
}

/// Failure due to authentication/authorization errors
class AuthenticationFailure extends Failure {
  const AuthenticationFailure([String message = 'Authentication failed']) : super(message);
}

/// Failure due to not found resources (404)
class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'Resource not found']) : super(message);
}

/// Failure due to permission errors (403)
class PermissionFailure extends Failure {
  const PermissionFailure([String message = 'Permission denied']) : super(message);
}

/// Generic failure for unexpected errors
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([String message = 'An unexpected error occurred']) : super(message);
}

/// Failure related to barcode scanning
class ScanFailure extends Failure {
  const ScanFailure([String message = 'Scanning failed']) : super(message);
}

/// Failure related to image processing
class ImageProcessingFailure extends Failure {
  const ImageProcessingFailure([String message = 'Image processing failed']) : super(message);
}