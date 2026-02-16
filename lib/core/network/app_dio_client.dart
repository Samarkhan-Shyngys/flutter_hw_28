import 'package:dio/dio.dart';

/// Dio-клиент с baseUrl, таймаутами, логированием и retry при сетевых ошибках.
class AppDioClient {
  AppDioClient({
    required String baseUrl,
    Duration connectTimeout = const Duration(seconds: 15),
    Duration receiveTimeout = const Duration(seconds: 15),
    Duration sendTimeout = const Duration(seconds: 15),
    int maxRetries = 2,
  })  : _baseUrl = baseUrl,
        _maxRetries = maxRetries {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        sendTimeout: sendTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    _dio.interceptors.addAll([
      _LogInterceptor(),
      _RetryInterceptor(maxRetries: _maxRetries),
    ]);
  }

  late final Dio _dio;
  final String _baseUrl;
  final int _maxRetries;

  Dio get dio => _dio;
  String get baseUrl => _baseUrl;

  /// GET с опциональным [cancelToken].
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );
  }

  /// POST с опциональным [cancelToken].
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  /// Загрузка файла (multipart) с [onSendProgress] и [onReceiveProgress].
  Future<Response<T>> uploadFile<T>(
    String path, {
    required String filePath,
    String fileField = 'file',
    Map<String, dynamic>? extraFields,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final file = await MultipartFile.fromFile(filePath);
    final formData = FormData.fromMap({
      fileField: file,
      ...?extraFields,
    });
    return _dio.post<T>(
      path,
      data: formData,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );
  }

  /// Скачивание файла с [onReceiveProgress].
  Future<Response> download(
    String path, {
    required String savePath,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) {
    return _dio.download(
      path,
      savePath,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    );
  }
}

/// Логирование запросов и ответов.
class _LogInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('[Dio REQUEST] ${options.method} ${options.uri}');
    // ignore: avoid_print
    if (options.data != null) print('[Dio REQUEST BODY] ${options.data}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    // ignore: avoid_print
    print('[Dio RESPONSE] ${response.statusCode} ${response.requestOptions.uri}');
    // ignore: avoid_print
    print('[Dio RESPONSE BODY] ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // ignore: avoid_print
    print('[Dio ERROR] ${err.requestOptions.uri}');
    // ignore: avoid_print
    print('[Dio ERROR] ${err.type} ${err.message}');
    handler.next(err);
  }
}

/// Повтор запроса при сетевых ошибках (без ответа от сервера).
class _RetryInterceptor extends Interceptor {
  _RetryInterceptor({this.maxRetries = 2});

  final int maxRetries;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (_shouldRetry(err) && (err.requestOptions.extra['retry_count'] as int? ?? 0) < maxRetries) {
      final count = (err.requestOptions.extra['retry_count'] as int? ?? 0) + 1;
      err.requestOptions.extra['retry_count'] = count;
      try {
        final response = await Dio().fetch(err.requestOptions);
        handler.resolve(response);
      } catch (e) {
        handler.next(err);
      }
      return;
    }
    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      default:
        return false;
    }
  }
}
