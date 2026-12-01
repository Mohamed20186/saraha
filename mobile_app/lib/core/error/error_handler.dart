import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'failures.dart';

/// Runs [action] and converts any Dio error into `Left(Failure)`.
///
/// Every repository implementation wraps its calls with this, so error
/// mapping lives in exactly one place:
///
///   `Future<Either<Failure, X>> doSomething() => guard(() async {...});`
Future<Either<Failure, T>> guard<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on DioException catch (e) {
    return Left(_mapDioException(e));
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}

Failure _mapDioException(DioException e) {
  final response = e.response;
  if (response == null) {
    return const NetworkFailure('Could not reach the server');
  }
  final message = _extractMessage(response.data) ?? 'Something went wrong';
  switch (response.statusCode) {
    case 401:
      return UnauthorizedFailure(message);
    case 403:
      return ForbiddenFailure(message);
    default:
      return ServerFailure(message, statusCode: response.statusCode);
  }
}

/// The backend answers errors as `{ success:false, message, errors?:[{field,message}] }`.
/// For validation errors the first field message is the most useful one.
String? _extractMessage(dynamic body) {
  if (body is! Map) return null;
  final errors = body['errors'];
  if (errors is List && errors.isNotEmpty && errors.first is Map) {
    final first = (errors.first as Map)['message'];
    if (first is String && first.isNotEmpty) return first;
  }
  final message = body['message'];
  return message is String ? message : null;
}
