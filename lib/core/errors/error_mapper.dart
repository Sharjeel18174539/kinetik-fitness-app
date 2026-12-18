import 'exceptions.dart';
import 'failures.dart';

class ErrorMapper {
  ErrorMapper._();

  static Failure fromException(Object e) {
    if (e is CacheException) return CacheFailure(e.message);
    if (e is NotFoundException) return NotFoundFailure(e.message);
    if (e is ValidationException) return ValidationFailure(e.message);
    if (e is AppException) return UnexpectedFailure(e.message);
    return UnexpectedFailure(e.toString());
  }
}
