import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dinar_echange/services/cache_service.dart';

/// Algeria is UTC+1 all year (no DST), so Algiers wall-clock 10:00 is
/// 09:00 UTC. Tests express "now" and cache timestamps in UTC.
CacheManager cacheAt(DateTime utcNow) => CacheManager(clock: () => utcNow);

String entry(DateTime writtenAtUtc, {Object? data}) => json.encode({
      'data': data ?? [1, 2, 3],
      'timestamp': writtenAtUtc.millisecondsSinceEpoch,
    });

void main() {
  final cache = CacheManager();

  group('generateCacheKey', () {
    test('uses the Algeria date, not the device date', () {
      // 23:30 UTC on Dec 1 is already 00:30 on Dec 2 in Algiers.
      final c = cacheAt(DateTime.utc(2026, 12, 1, 23, 30));
      expect(c.generateCacheKey('rates'), 'rates_2026-12-02');
    });

    test('inserts the suffix before the date', () {
      final c = cacheAt(DateTime.utc(2026, 12, 1, 12));
      expect(c.generateCacheKey('rates', suffix: 'EUR'),
          'rates_EUR_2026-12-01');
    });

    test('accepts an explicit date for look-back keys', () {
      final c = cacheAt(DateTime.utc(2026, 12, 1, 12));
      expect(
          c.generateCacheKey('rates',
              suffix: 'EUR', date: DateTime.utc(2026, 11, 28)),
          'rates_EUR_2026-11-28');
    });
  });

  group('isDataNotEmpty', () {
    // These pin the behaviour after the strict-cast fix — the previous
    // implementation called `.isNotEmpty` on a `dynamic` value which fails
    // under strict-casts. The new form uses `is List && isNotEmpty`.

    test('true when data is a non-empty list', () {
      expect(cache.isDataNotEmpty({'data': [1, 2, 3]}), isTrue);
    });

    test('false when data is an empty list', () {
      expect(cache.isDataNotEmpty({'data': <dynamic>[]}), isFalse);
    });

    test('true when data is a map with a non-empty history list', () {
      expect(
          cache.isDataNotEmpty({
            'data': {
              'history': [
                {'date': '2024-01-01', 'buy': 1.0}
              ]
            }
          }),
          isTrue);
    });

    test('false when data is a map with an empty history list', () {
      expect(
          cache.isDataNotEmpty({
            'data': {'history': <dynamic>[]}
          }),
          isFalse);
    });

    test('false when data map is missing the history key', () {
      expect(cache.isDataNotEmpty({'data': <String, dynamic>{}}), isFalse);
    });

    test('false when there is no data key at all', () {
      expect(cache.isDataNotEmpty(<String, dynamic>{}), isFalse);
    });
  });

  group('isCacheDateValid (rates refresh at 09:00 Algiers)', () {
    Map<String, dynamic> writtenAt(DateTime utc) =>
        {'timestamp': utc.millisecondsSinceEpoch};

    test('valid: written after today\'s 09:00 update', () {
      final c = cacheAt(DateTime.utc(2026, 12, 2, 9)); // 10:00 Algiers
      expect(c.isCacheDateValid(writtenAt(DateTime.utc(2026, 12, 2, 8, 30))),
          isTrue);
    });

    test('invalid: written today before the 09:00 update', () {
      // Fetched at 08:30 Algiers, now 10:00: that is yesterday's data.
      final c = cacheAt(DateTime.utc(2026, 12, 2, 9));
      expect(c.isCacheDateValid(writtenAt(DateTime.utc(2026, 12, 2, 7, 30))),
          isFalse);
    });

    test('valid: before 09:00, last evening\'s fetch is still current', () {
      final c = cacheAt(DateTime.utc(2026, 12, 2, 7)); // 08:00 Algiers
      expect(c.isCacheDateValid(writtenAt(DateTime.utc(2026, 12, 1, 19))),
          isTrue);
    });

    test('invalid: before 09:00, yesterday\'s pre-update fetch', () {
      final c = cacheAt(DateTime.utc(2026, 12, 2, 7));
      expect(c.isCacheDateValid(writtenAt(DateTime.utc(2026, 12, 1, 7, 30))),
          isFalse);
    });

    test('invalid: same day-of-month one month earlier', () {
      // The old check compared only `.day`, so Nov 1 looked like Dec 1.
      final c = cacheAt(DateTime.utc(2026, 12, 1, 9));
      expect(c.isCacheDateValid(writtenAt(DateTime.utc(2026, 11, 1, 9, 30))),
          isFalse);
    });
  });

  group('getCache', () {
    final now = DateTime.utc(2026, 12, 2, 9);

    test('returns null for an expired entry by default', () async {
      SharedPreferences.setMockInitialValues(
          {'rates_2026-11-29': entry(DateTime.utc(2026, 11, 29, 10))});
      expect(await cacheAt(now).getCache('rates_2026-11-29'), isNull);
    });

    test('allowStale returns an expired entry', () async {
      SharedPreferences.setMockInitialValues(
          {'rates_2026-11-29': entry(DateTime.utc(2026, 11, 29, 10))});
      final got =
          await cacheAt(now).getCache('rates_2026-11-29', allowStale: true);
      expect(got?['data'], [1, 2, 3]);
    });

    test('allowStale still rejects empty data', () async {
      SharedPreferences.setMockInitialValues({
        'rates_2026-11-29':
            entry(DateTime.utc(2026, 11, 29, 10), data: <dynamic>[])
      });
      expect(
          await cacheAt(now).getCache('rates_2026-11-29', allowStale: true),
          isNull);
    });
  });

  group('pruneExpired', () {
    test('removes dated keys older than keepDays for the given bases only',
        () async {
      SharedPreferences.setMockInitialValues({
        'rates_2026-11-20': 'old',
        'rates_EUR_2026-11-01': 'old',
        'rates_2026-11-28': 'recent',
        'rates_EUR_2026-12-02': 'today',
        'themeOption': 'dark',
        'other_2026-11-01': 'not ours',
      });
      await cacheAt(DateTime.utc(2026, 12, 2, 9))
          .pruneExpired(bases: ['rates'], keepDays: 7);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys(), {
        'rates_2026-11-28',
        'rates_EUR_2026-12-02',
        'themeOption',
        'other_2026-11-01',
      });
    });
  });
}
