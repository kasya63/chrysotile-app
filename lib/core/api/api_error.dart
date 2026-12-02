import 'package:dio/dio.dart';

/// Turns an API error into a short Russian message for the user.
///
/// The site runs Wordfence: after failed logins it answers with an HTML
/// "temporarily blocked" page (HTTP 503) instead of JSON, so that case is
/// recognised explicitly rather than shown as a generic network error.
String describeApiError(Object error) {
  if (error is! DioException) {
    return 'Что-то пошло не так. Попробуйте ещё раз.';
  }

  final response = error.response;
  final data = response?.data;
  final status = response?.statusCode;

  if (data is Map) {
    final code = data['code'];
    if (code is String && _isBadCredentials(code)) {
      return 'Неверный email или пароль.';
    }
    final message = data['message'];
    if (message is String && message.trim().isNotEmpty) {
      return _stripHtml(message);
    }
  }

  if (data is String && _looksLikeLockout(data)) {
    return 'Вход временно ограничен из-за неудачных попыток. '
        'Попробуйте через несколько минут.';
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return 'Сервер долго не отвечает. Попробуйте ещё раз.';
    case DioExceptionType.connectionError:
      return 'Нет соединения с сервером. Проверьте интернет.';
    case DioExceptionType.badCertificate:
      return 'Не удалось установить защищённое соединение.';
    case DioExceptionType.cancel:
      return 'Запрос отменён.';
    default:
      break;
  }

  if (status == 429) {
    return 'Слишком много запросов. Попробуйте через несколько минут.';
  }
  if (status != null && status >= 500) {
    return 'Сервер временно недоступен. Попробуйте позже.';
  }
  if (error.message != null && error.type != DioExceptionType.badResponse) {
    return error.message!;
  }
  return status != null
      ? 'Не удалось выполнить запрос (код $status).'
      : 'Нет соединения с сервером. Проверьте интернет.';
}

bool _isBadCredentials(String code) {
  return code.contains('invalid_username') ||
      code.contains('invalid_email') ||
      code.contains('incorrect_password');
}

bool _looksLikeLockout(String body) {
  final lower = body.toLowerCase();
  return lower.contains('wordfence') ||
      lower.contains('временно заблокированы') ||
      lower.contains('temporarily blocked') ||
      lower.contains('temporarily limited');
}

String _stripHtml(String value) {
  return value
      .replaceAll(RegExp('<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .trim();
}
