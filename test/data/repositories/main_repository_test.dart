import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dinar_echange/data/models/currency_model.dart';
import 'package:dinar_echange/data/repositories/main_repository.dart';
import 'package:dinar_echange/data/services/firestore_service.dart';
import 'package:dinar_echange/data/services/http_rates_service.dart';
import 'package:dinar_echange/services/cache_service.dart';
import 'package:dinar_echange/utils/custom_exception.dart';

class _FakeHttp implements HttpRatesService {
  _FakeHttp({this.result, this.fail = false});
  final List<Currency>? result;
  final bool fail;
  int calls = 0;

  @override
  Future<List<Currency>> fetchLatestCurrencies({required bool isBankRate}) {
    calls++;
    if (fail) return Future.error(Exception('offline'));
    return Future.value(result ?? const []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirestoreService {
  _FakeFirestore({this.fail = false});
  final bool fail;

  @override
  Future<Currency> fetchCurrencyHistory(Currency currency) {
    if (fail) return Future.error(Exception('offline'));
    return Future.value(currency);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _eurJson({List<Map<String, dynamic>>? history}) => {
      'currencyCode': 'EUR',
      'buy': 270.0,
      'sell': 272.0,
      'date': '2026-11-29T00:00:00.000',
      'history': history,
    };

String _entry(DateTime writtenAtUtc, Object data) => json.encode({
      'data': data,
      'timestamp': writtenAtUtc.millisecondsSinceEpoch,
    });

// 10:00 in Algiers on Dec 2 2026.
final _now = DateTime.utc(2026, 12, 2, 9);

MainRepository _repo({
  HttpRatesService? http,
  FirestoreService? firestore,
}) =>
    MainRepository(
      httpRatesService: http ?? _FakeHttp(fail: true),
      firestoreService: firestore ?? _FakeFirestore(fail: true),
      cacheManager: CacheManager(clock: () => _now),
    );

void main() {
  group('offline fallback', () {
    test('serves daily rates cached 3 days ago when the network fails',
        () async {
      SharedPreferences.setMockInitialValues({
        'dailyCurrencies_2026-11-29':
            _entry(DateTime.utc(2026, 11, 29, 10), [_eurJson()]),
      });

      final rates = await _repo().getDailyCurrencies();

      expect(rates.single.currencyCode, 'EUR');
      expect(rates.single.buy, 270.0);
    });

    test('serves today\'s stale (pre-update) entry when the network fails',
        () async {
      // Fetched at 08:30 Algiers, before the 09:00 refresh; now 10:00.
      SharedPreferences.setMockInitialValues({
        'dailyCurrencies_2026-12-02':
            _entry(DateTime.utc(2026, 12, 2, 7, 30), [_eurJson()]),
      });

      final rates = await _repo().getDailyCurrencies();

      expect(rates.single.currencyCode, 'EUR');
    });

    test('serves cached history for the right currency when offline',
        () async {
      final history = [
        {'date': '2026-11-28T00:00:00.000', 'buy': 269.0, 'sell': 271.0}
      ];
      SharedPreferences.setMockInitialValues({
        'currencyWithHistory_EUR_2026-11-30': _entry(
            DateTime.utc(2026, 11, 30, 10), _eurJson(history: history)),
      });

      final eur = Currency.fromJson(_eurJson());
      final withHistory = await _repo().getCurrencyHistory(eur);

      expect(withHistory.history, hasLength(1));
    });

    test('throws DataFetchFailureException when nothing is cached', () async {
      SharedPreferences.setMockInitialValues({});

      expect(_repo().getDailyCurrencies(),
          throwsA(isA<DataFetchFailureException>()));
    });

    test('ignores entries older than the 7-day look-back', () async {
      SharedPreferences.setMockInitialValues({
        'dailyCurrencies_2026-11-20':
            _entry(DateTime.utc(2026, 11, 20, 10), [_eurJson()]),
      });

      expect(_repo().getDailyCurrencies(),
          throwsA(isA<DataFetchFailureException>()));
    });
  });

  group('fresh fetch', () {
    test('uses a valid cache entry without hitting the network', () async {
      SharedPreferences.setMockInitialValues({
        'dailyCurrencies_2026-12-02':
            _entry(DateTime.utc(2026, 12, 2, 8, 30), [_eurJson()]),
      });
      final http = _FakeHttp(result: const []);

      await _repo(http: http).getDailyCurrencies();

      expect(http.calls, 0);
    });

    test('writes today\'s key and prunes cache keys older than 7 days',
        () async {
      SharedPreferences.setMockInitialValues({
        'dailyCurrencies_2026-11-01': 'old',
        'currencyWithHistory_EUR_2026-11-10': 'old',
        'dailyCurrencies_2026-11-30': 'recent',
        'themeOption': 'dark',
      });
      final http = _FakeHttp(result: [Currency.fromJson(_eurJson())]);

      await _repo(http: http).getDailyCurrencies();

      final keys = (await SharedPreferences.getInstance()).getKeys();
      expect(keys, contains('dailyCurrencies_2026-12-02'));
      expect(keys, contains('dailyCurrencies_2026-11-30'));
      expect(keys, contains('themeOption'));
      expect(keys, isNot(contains('dailyCurrencies_2026-11-01')));
      expect(keys, isNot(contains('currencyWithHistory_EUR_2026-11-10')));
    });
  });
}
