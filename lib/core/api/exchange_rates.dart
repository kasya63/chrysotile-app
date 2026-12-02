import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Official rates of the National Bank of Kazakhstan (public RSS, no key).
/// Fetched directly by the app and cached for an hour — no load on our server.
class ExchangeRate {
  const ExchangeRate({
    required this.code,
    required this.value,
    required this.trend,
  });

  final String code;
  final double value;

  /// 1 — up, -1 — down, 0 — unchanged.
  final int trend;
}

class ExchangeRates {
  const ExchangeRates({required this.date, required this.rates});

  final String date;
  final List<ExchangeRate> rates;
}

const _rssUrl = 'https://nationalbank.kz/rss/rates_all.xml';
const _codes = ['USD', 'EUR', 'RUB'];
const _cacheKey = 'chrysotile_rates_xml_v1';
const _cacheTimeKey = 'chrysotile_rates_time_v1';
const _cacheTtl = Duration(hours: 1);

/// Parses the RSS by hand: the feed is tiny and flat, no XML package needed.
ExchangeRates parseNbkRates(String xml) {
  final itemRe = RegExp(r'<item>(.*?)</item>', dotAll: true);
  String tag(String body, String name) {
    final m = RegExp('<$name>(.*?)</$name>', dotAll: true).firstMatch(body);
    return m?.group(1)?.trim() ?? '';
  }

  var date = '';
  final byCode = <String, ExchangeRate>{};
  for (final m in itemRe.allMatches(xml)) {
    final body = m.group(1)!;
    final code = tag(body, 'title');
    if (!_codes.contains(code)) {
      continue;
    }
    final quant = double.tryParse(tag(body, 'quant')) ?? 1;
    final value = double.tryParse(tag(body, 'description'));
    if (value == null) {
      continue;
    }
    date = tag(body, 'pubDate');
    final index = tag(body, 'index');
    byCode[code] = ExchangeRate(
      code: code,
      value: value / (quant == 0 ? 1 : quant),
      trend: index == 'UP' ? 1 : (index == 'DOWN' ? -1 : 0),
    );
  }
  return ExchangeRates(
    date: date,
    rates: [for (final c in _codes) if (byCode[c] != null) byCode[c]!],
  );
}

final exchangeRatesProvider = FutureProvider<ExchangeRates?>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final cached = prefs.getString(_cacheKey);
  final cachedAt = prefs.getInt(_cacheTimeKey) ?? 0;
  final fresh = DateTime.now().millisecondsSinceEpoch - cachedAt <
      _cacheTtl.inMilliseconds;
  if (cached != null && fresh) {
    return parseNbkRates(cached);
  }
  try {
    final response = await Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        responseType: ResponseType.plain,
      ),
    ).get<String>(_rssUrl);
    final xml = response.data ?? '';
    final parsed = parseNbkRates(xml);
    if (parsed.rates.isNotEmpty) {
      await prefs.setString(_cacheKey, xml);
      await prefs.setInt(
        _cacheTimeKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      return parsed;
    }
  } catch (_) {
    // Offline or the bank is down: fall back to the last known rates.
  }
  return cached != null ? parseNbkRates(cached) : null;
});
