import 'package:dartz/dartz.dart';

import '../error/failures.dart';

/// One use case = one thing the user can do ("log in", "confirm email"...).
/// Presentation talks to use cases, use cases talk to repository interfaces.
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// For use cases that need no input.
class NoParams {
  const NoParams();
}
