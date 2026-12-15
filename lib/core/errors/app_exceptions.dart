abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class CacheException extends AppException {
  const CacheException([super.message = 'Local cache error occurred']);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Network connection error occurred']);
}

class ValidationException extends AppException {
  const ValidationException([super.message = 'Validation failed']);
}
