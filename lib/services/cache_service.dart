import 'dart:convert';

import 'package:dinar_echange/utils/logging.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Day-keyed JSON cache on top of SharedPreferences.
///
/// Keys look like `<base>[_<suffix>]_<yyyy-MM-dd>`, dated in Algeria time
/// (UTC+1 all year, no DST) because that is when the rates change. An
/// entry is *fresh* if it was written after the most recent 09:00 Algiers
/// rate update; older entries are only served as an offline fallback.
class CacheManager {
  CacheManager({DateTime Function()? clock}) : _now = clock ?? DateTime.now;

  final DateTime Function() _now;

  static const Duration _algeriaOffset = Duration(hours: 1);
  static const int _dailyUpdateHour = 9;
  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  static final RegExp _datedKey = RegExp(r'_(\d{4}-\d{2}-\d{2})$');

  /// Algiers wall-clock time, carried in a UTC [DateTime] so that its
  /// y/m/d/h fields read as Algiers local values.
  DateTime algeriaNow() => _now().toUtc().add(_algeriaOffset);

  DateTime _algeriaToday() {
    final now = algeriaNow();
    return DateTime.utc(now.year, now.month, now.day);
  }

  /// The UTC instant of the latest 09:00 Algiers update that has passed.
  DateTime _lastUpdateUtc() {
    final now = algeriaNow();
    var update = DateTime.utc(now.year, now.month, now.day, _dailyUpdateHour);
    if (now.isBefore(update)) {
      update = update.subtract(const Duration(days: 1));
    }
    return update.subtract(_algeriaOffset);
  }

  Future<void> setCache(String key, Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      data['timestamp'] = _now().toUtc().millisecondsSinceEpoch;
      await prefs.setString(key, json.encode(data));
      AppLogger.logInfo('setCache: Successfully set cache for key: $key');
    } catch (e, stackTrace) {
      AppLogger.logError(
        'setCache: Failed to set cache for key: $key. Error: $e',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Returns the entry for [key], or null if missing, empty, or (unless
  /// [allowStale]) older than the latest rate update.
  Future<Map<String, dynamic>?> getCache(String key,
      {bool allowStale = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(key);
      if (cachedData == null) return null;

      final decoded = json.decode(cachedData) as Map<String, dynamic>;
      final usable = allowStale
          ? isDataNotEmpty(decoded)
          : isCacheValid(decoded);
      if (usable) {
        AppLogger.logInfo('getCache: Retrieved cache for key: $key');
        return decoded;
      }
      AppLogger.logInfo('getCache: Cache data invalid or expired for key: $key');
      return null;
    } catch (e, stackTrace) {
      AppLogger.logError(
        'getCache: Failed to retrieve cache for key: $key. Error: $e',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  bool isCacheValid(Map<String, dynamic> cachedData) =>
      isCacheDateValid(cachedData) && isDataNotEmpty(cachedData);

  String generateCacheKey(String base, {String? suffix, DateTime? date}) {
    final dateKey = _dateFormat.format(date ?? _algeriaToday());
    return suffix != null ? '${base}_${suffix}_$dateKey' : '${base}_$dateKey';
  }

  /// Keys for today and each of the previous [days] days, newest first.
  List<String> lookBackKeys(String base, {String? suffix, int days = 7}) {
    final today = _algeriaToday();
    return [
      for (var i = 0; i <= days; i++)
        generateCacheKey(base,
            suffix: suffix, date: today.subtract(Duration(days: i))),
    ];
  }

  bool isCacheDateValid(Map<String, dynamic> cachedData) {
    final timestamp = cachedData['timestamp'];
    if (timestamp is! int) return false;
    final writtenAt = DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true);
    return !writtenAt.isBefore(_lastUpdateUtc());
  }

  bool isDataNotEmpty(Map<String, dynamic> cachedData) {
    final data = cachedData['data'];
    if (data is List) return data.isNotEmpty;
    if (data is Map<String, dynamic>) {
      final history = data['history'];
      return history is List && history.isNotEmpty;
    }
    return false;
  }

  /// Deletes dated keys belonging to [bases] whose date is more than
  /// [keepDays] days before today (Algeria time). Keys that don't start
  /// with one of [bases] are never touched.
  Future<void> pruneExpired(
      {required List<String> bases, int keepDays = 7}) async {
    final prefs = await SharedPreferences.getInstance();
    final cutoff = _algeriaToday().subtract(Duration(days: keepDays));

    for (final key in prefs.getKeys().toList()) {
      if (!bases.any((b) => key.startsWith('${b}_'))) continue;
      final match = _datedKey.firstMatch(key);
      if (match == null) continue;
      final date = DateTime.tryParse('${match.group(1)}T00:00:00Z');
      if (date != null && date.isBefore(cutoff)) {
        await prefs.remove(key);
      }
    }
  }
}
