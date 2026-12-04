import 'dart:convert';
import 'dart:io';

import 'package:chrysotile_app/core/api/api_error.dart';
import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _keys(String locale) {
  final json = jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
      as Map<String, dynamic>;
  return json.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  tearDown(() => L10n.update(const Locale('ru')));

  test('Kazakh and English have every Russian string', () {
    final ru = _keys('ru');
    for (final locale in ['kk', 'en']) {
      expect(ru.difference(_keys(locale)), isEmpty, reason: locale);
      expect(_keys(locale).difference(ru), isEmpty, reason: locale);
    }
  });

  test('unsupported phone languages fall back to Russian', () {
    expect(L10n.resolve(const Locale('de')), const Locale('ru'));
    expect(L10n.resolve(const Locale('kk', 'KZ')), const Locale('kk'));
    expect(L10n.resolve(null), const Locale('ru'));
  });

  test('API errors follow the interface language', () {
    final offline = DioException(
      requestOptions: RequestOptions(path: '/feed'),
      type: DioExceptionType.connectionError,
    );
    L10n.update(const Locale('en'));
    expect(describeApiError(offline), 'No connection to the server. Check your internet.');
    L10n.update(const Locale('kk'));
    expect(describeApiError(offline), 'Сервермен байланыс жоқ. Интернетті тексеріңіз.');
  });

  test('plural forms', () {
    final ru = lookupAppLocalizations(const Locale('ru'));
    expect(ru.notesCount(1), '1 заметка');
    expect(ru.notesCount(3), '3 заметки');
    expect(ru.notesCount(5), '5 заметок');
    expect(ru.viewsCount(21), '21 просмотр');
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.materialsCount(1), '1 story');
    expect(en.materialsCount(2), '2 stories');
  });
}
