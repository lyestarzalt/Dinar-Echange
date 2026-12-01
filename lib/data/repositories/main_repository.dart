import 'package:dinar_echange/data/currency_repository.dart';
import 'package:dinar_echange/data/services/firestore_service.dart';
import 'package:dinar_echange/data/services/http_rates_service.dart';
import 'package:dinar_echange/data/models/currency_model.dart';
import 'package:dinar_echange/services/cache_service.dart';
import 'package:dinar_echange/utils/logging.dart';
import 'package:dinar_echange/utils/custom_exception.dart';

class MainRepository implements CurrencyRepository {
  // Latest daily rates come from Cloudflare R2 (public JSON, edge-cached).
  // History still comes from Firestore until the R2 trend files have
  // accumulated enough data points to be useful.
  MainRepository({
    HttpRatesService? httpRatesService,
    FirestoreService? firestoreService,
    CacheManager? cacheManager,
  })  : _httpRatesService = httpRatesService ?? HttpRatesService(),
        _injectedFirestore = firestoreService,
        _cacheManager = cacheManager ?? CacheManager();

  final HttpRatesService _httpRatesService;
  final CacheManager _cacheManager;

  // Created lazily: FirestoreService grabs FirebaseFirestore.instance on
  // construction, which needs an initialised Firebase app.
  final FirestoreService? _injectedFirestore;
  late final FirestoreService _firestoreService =
      _injectedFirestore ?? FirestoreService();

  @override
  Future<List<Currency>> getDailyCurrencies() async {
    return _getCachedData<List<Currency>>(
      baseKey: 'dailyCurrencies',
      fetchFromRemote: () =>
          _httpRatesService.fetchLatestCurrencies(isBankRate: false),
      fromJson: (data) => (data as List<dynamic>)
          .map((model) => Currency.fromJson(model as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<List<Currency>> getOfficialDailyCurrencies() async {
    return _getCachedData<List<Currency>>(
      baseKey: 'officialDailyCurrencies',
      fetchFromRemote: () =>
          _httpRatesService.fetchLatestCurrencies(isBankRate: true),
      fromJson: (data) => (data as List<dynamic>)
          .map((model) => Currency.fromJson(model as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<Currency> getCurrencyHistory(Currency currency) async {
    return _getCachedData<Currency>(
      baseKey: 'currencyWithHistory',
      suffix: currency.currencyCode,
      fetchFromRemote: () => _firestoreService.fetchCurrencyHistory(currency),
      fromJson: (data) => Currency.fromJson(data as Map<String, dynamic>),
    );
  }

  static const _cacheBases = [
    'dailyCurrencies',
    'officialDailyCurrencies',
    'currencyWithHistory',
  ];
  static const _fallbackDays = 7;

  Future<T> _getCachedData<T>({
    required String baseKey,
    String? suffix,
    required Future<T> Function() fetchFromRemote,
    required T Function(dynamic) fromJson,
  }) async {
    final cacheKey = _cacheManager.generateCacheKey(baseKey, suffix: suffix);
    try {
      final cachedData = await _cacheManager.getCache(cacheKey);
      if (cachedData != null) {
        AppLogger.logInfo('Cache hit for key: $cacheKey');
        return fromJson(cachedData['data']);
      }

      AppLogger.logInfo('Cache miss. Fetching from remote for key: $cacheKey');
      final data = await fetchFromRemote();
      await _cacheManager.setCache(cacheKey, {'data': data});
      await _pruneOldEntries();
      return data;
    } catch (e, stackTrace) {
      AppLogger.logError(
          '_getCachedData: Failed to fetch data for key: $cacheKey',
          error: e,
          stackTrace: stackTrace);
      return _getFallbackCacheData(baseKey, suffix, fromJson);
    }
  }

  /// Offline path: newest entry from today back [_fallbackDays] days,
  /// regardless of freshness. Today's key is included because an entry
  /// written before the 09:00 update is stale but still the best we have.
  Future<T> _getFallbackCacheData<T>(
      String baseKey, String? suffix, T Function(dynamic) fromJson) async {
    final keys = _cacheManager.lookBackKeys(baseKey,
        suffix: suffix, days: _fallbackDays);
    for (final key in keys) {
      final data = await _cacheManager.getCache(key, allowStale: true);
      if (data != null) {
        AppLogger.logInfo('Fallback cache hit for key: $key');
        return fromJson(data['data']);
      }
    }

    final errorMsg =
        'No valid cache data available as fallback for key: $baseKey${suffix == null ? '' : '_$suffix'}';
    AppLogger.logError(errorMsg, isFatal: true);
    throw DataFetchFailureException(errorMsg, canContinue: false);
  }

  /// One key per day per currency would otherwise pile up in
  /// SharedPreferences forever. Failures here must not fail the fetch.
  Future<void> _pruneOldEntries() async {
    try {
      await _cacheManager.pruneExpired(
          bases: _cacheBases, keepDays: _fallbackDays);
    } catch (e, stackTrace) {
      AppLogger.logError('Failed to prune old cache entries',
          error: e, stackTrace: stackTrace, reportToSentry: false);
    }
  }
}
