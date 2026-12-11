import 'package:dio/dio.dart';
import 'package:stucture/core/failure.dart';
import 'package:stucture/core/network/dio_error_mapper.dart';
import 'package:stucture/core/result.dart';
import 'package:stucture/core/utils/logger.dart';

Future<Result<T>> guard<T>(
  Future<T> Function() action, {
  Failure? Function(DioException error)? onDioError,
}) async {
  try {
    return Success(await action());
  } on DioException catch (e) {
    return Err(onDioError?.call(e) ?? DioErrorMapper.map(e));
  } catch (e, st) {
    AppLogger.error('Unexpected error', error: e, stackTrace: st);
    return const Err(UnknownFailure());
  }
}
