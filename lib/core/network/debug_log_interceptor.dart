import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// One-line request logs, debug builds only.
///
/// Dio's built-in LogInterceptor prints headers and bodies, which means
/// tokens and passwords end up in logcat. This one prints method, path and
/// status only. It is never added in release builds (see dio_provider.dart).
class DebugLogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('[http] -> ${options.method} ${options.uri.path}${_query(options)}');
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    debugPrint('[http] <- ${response.statusCode} ${response.requestOptions.uri.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode?.toString() ?? err.type.name;
    debugPrint('[http] x  $status ${err.requestOptions.uri.path}');
    handler.next(err);
  }

  String _query(RequestOptions o) => o.uri.query.isEmpty ? '' : '?${o.uri.query}';
}
