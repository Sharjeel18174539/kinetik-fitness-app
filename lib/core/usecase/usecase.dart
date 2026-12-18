import 'package:fpdart/fpdart.dart';

import '../errors/error_mapper.dart';
import '../errors/failures.dart';

typedef FutureEither<T> = Future<Either<Failure, T>>;

abstract class UseCase<T, Params> {
  FutureEither<T> call(Params params);
}

abstract class UseCaseNoParams<T> {
  FutureEither<T> call();
}

class NoParams {
  const NoParams();
}

/// Runs [body] and turns any thrown exception into a [Failure], so every
/// repository method has the same shape: `guard(() async => ...)`.
Future<Either<Failure, T>> guard<T>(Future<T> Function() body) async {
  try {
    return Right(await body());
  } catch (e) {
    return Left(ErrorMapper.fromException(e));
  }
}
