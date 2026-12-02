import 'package:chrysotile_app/core/api/api_error.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _bad(int status, Object? data) {
  final req = RequestOptions(path: '/token');
  return DioException(
    requestOptions: req,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: req, statusCode: status, data: data),
  );
}

void main() {
  test('Wordfence lockout page is not shown as a network error', () {
    final msg = describeApiError(
      _bad(
        503,
        '<html><title>Вы временно заблокированы</title>Wordfence</html>',
      ),
    );
    expect(msg, contains('Вход временно ограничен'));
  });

  test('unknown email / wrong password map to one clear message', () {
    for (final code in [
      '[jwt_auth] invalid_email',
      '[jwt_auth] invalid_username',
      '[jwt_auth] incorrect_password',
    ]) {
      expect(
        describeApiError(_bad(403, {'code': code, 'message': '<b>x</b>'})),
        'Неверный email или пароль.',
      );
    }
  });

  test('server JSON message is shown without HTML', () {
    expect(
      describeApiError(
        _bad(400, {'code': 'x', 'message': '<strong>Ошибка</strong>: занято'}),
      ),
      'Ошибка: занято',
    );
  });

  test('offline is reported as no connection', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/'),
      type: DioExceptionType.connectionError,
    );
    expect(describeApiError(e), contains('Нет соединения'));
  });
}
