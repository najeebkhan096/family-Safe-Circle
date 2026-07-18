import 'package:dartz/dartz.dart';

import '../error/exceptions.dart';
import '../error/failures.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;
typedef ResultStream<T> = Stream<Either<Failure, T>>;

/// Converts known infrastructure exceptions into domain failures.
Failure mapExceptionToFailure(Object exception) => switch (exception) {
  ServerException(:final message) => ServerFailure(message),
  AuthException(:final message) => AuthFailure(message),
  NetworkException(:final message) => NetworkFailure(message),
  PermissionException(:final message) => PermissionFailure(message),
  _ => UnexpectedFailure(exception.toString()),
};

/// Runs an asynchronous action and exposes its failure through [Either].
ResultFuture<T> guardResult<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on Object catch (exception) {
    return Left(mapExceptionToFailure(exception));
  }
}

/// Runs a stream action and maps emitted errors to [Failure] values.
ResultStream<T> guardResultStream<T>(Stream<T> Function() action) async* {
  try {
    await for (final value in action()) {
      yield Right<Failure, T>(value);
    }
  } on Object catch (exception) {
    yield Left<Failure, T>(mapExceptionToFailure(exception));
  }
}
