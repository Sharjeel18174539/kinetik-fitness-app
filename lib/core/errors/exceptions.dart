/// Exceptions are thrown by datasources. Repositories catch them and turn them
/// into [Failure]s (see error_mapper.dart), so the UI never sees an exception.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class CacheException extends AppException {
  const CacheException([super.message = 'Nothing saved on this phone yet.']);
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Not found.']);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}
