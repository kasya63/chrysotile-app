import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:dio/dio.dart';

/// Turns an API error into a short message in the interface language.
/// Texts the server sends itself (`message`) are shown as they are.
///
/// The site runs Wordfence: after failed logins it answers with an HTML
/// "temporarily blocked" page (HTTP 503) instead of JSON, so that case is
/// recognised explicitly rather than shown as a generic network error.
String describeApiError(Object error) {
  final l = L10n.current;
  if (error is! DioException) {
    return l.errGeneric;
  }

  final response = error.response;
  final data = response?.data;
  final status = response?.statusCode;

  if (data is Map) {
    final code = data['code'];
    if (code is String && _isBadCredentials(code)) {
      return l.errBadCredentials;
    }
    final message = data['message'];
    if (message is String && message.trim().isNotEmpty) {
      return _stripHtml(message);
    }
  }

  if (data is String && _looksLikeLockout(data)) {
    return l.errLoginLocked;
  }

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return l.errTimeout;
    case DioExceptionType.connectionError:
      return l.errNoConnection;
    case DioExceptionType.badCertificate:
      return l.errTls;
    case DioExceptionType.cancel:
      return l.errCancelled;
    default:
      break;
  }

  if (status == 429) {
    return l.errTooManyRequests;
  }
  if (status != null && status >= 500) {
    return l.errServerUnavailable;
  }
  if (error.message != null && error.type != DioExceptionType.badResponse) {
    return error.message!;
  }
  return status != null
      ? l.errRequestFailed(status)
      : l.errNoConnection;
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
