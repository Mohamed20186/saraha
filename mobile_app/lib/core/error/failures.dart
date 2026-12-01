import 'package:equatable/equatable.dart';

/// What the domain/presentation layers see when something goes wrong.
/// Exceptions (DioException...) never leave the data layer: repositories turn
/// them into a [Failure] and return it on the left side of an `Either`.
abstract class Failure extends Equatable {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// The server answered with an error (400, 409, 500...).
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

/// No connection, timeout, DNS error... the server was not reached.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// 401: wrong credentials or expired session.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message) : super(statusCode: 401);
}

/// 403: for login this means the email is not confirmed yet.
class ForbiddenFailure extends Failure {
  const ForbiddenFailure(super.message) : super(statusCode: 403);
}
