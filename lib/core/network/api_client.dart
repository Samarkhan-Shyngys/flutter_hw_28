import 'app_dio_client.dart';

/// Единая точка доступа к HTTP-клиенту (можно заменить на DI/GetIt).
final apiClient = AppDioClient(
  baseUrl: 'https://jsonplaceholder.typicode.com',
  connectTimeout: const Duration(seconds: 15),
  receiveTimeout: const Duration(seconds: 15),
  sendTimeout: const Duration(seconds: 15),
  maxRetries: 2,
);
