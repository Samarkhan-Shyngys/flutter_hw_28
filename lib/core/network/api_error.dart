import 'package:dio/dio.dart';

/// Сообщения для пользователя в зависимости от типа ошибки.
class ApiError {
  ApiError._();

  /// По [DioException] возвращает понятное пользователю сообщение.
  static String userMessage(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Превышено время ожидания. Проверьте интернет и попробуйте снова.';

      case DioExceptionType.connectionError:
        return 'Нет подключения к интернету. Проверьте сеть и повторите попытку.';

      case DioExceptionType.cancel:
        return 'Запрос отменён.';

      case DioExceptionType.badResponse:
        return _messageForStatusCode(error.response?.statusCode, error.response?.data);

      case DioExceptionType.unknown:
        return error.message?.isNotEmpty == true
            ? 'Ошибка: ${error.message}'
            : 'Неизвестная ошибка. Проверьте подключение к интернету.';

      case DioExceptionType.badCertificate:
        return 'Ошибка безопасности соединения. Проверьте дату и настройки устройства.';
    }
  }

  static String _messageForStatusCode(int? statusCode, dynamic data) {
    if (statusCode == null) return 'Ошибка сервера. Попробуйте позже.';

    switch (statusCode) {
      case 400:
        return _extractMessage(data) ?? 'Неверный запрос. Проверьте введённые данные.';
      case 401:
        return _extractMessage(data) ?? 'Нужна авторизация. Войдите в аккаунт.';
      case 403:
        return _extractMessage(data) ?? 'Доступ запрещён.';
      case 404:
        return _extractMessage(data) ?? 'Данные не найдены.';
      case 500:
      case 502:
      case 503:
        return _extractMessage(data) ?? 'Ошибка сервера. Попробуйте позже.';
      default:
        return _extractMessage(data) ?? 'Ошибка: $statusCode. Попробуйте позже.';
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data == null) return null;
    if (data is Map) {
      final msg = data['message'] ?? data['error'] ?? data['msg'];
      if (msg is String) return msg;
    }
    return null;
  }
}
