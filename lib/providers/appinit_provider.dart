import 'package:dinar_echange/data/repositories/main_repository.dart';
import 'package:dinar_echange/data/models/currency_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:dinar_echange/utils/logging.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:dinar_echange/services/preferences_service.dart';
import 'package:dinar_echange/l10n/gen_l10n/app_localizations.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' hide AppState;
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'dart:io' show Platform;
import 'package:dinar_echange/utils/state.dart';
import 'package:dinar_echange/utils/custom_exception.dart';
import 'package:dinar_echange/providers/admob_provider.dart';
import 'package:dinar_echange/services/remote_config_service.dart';

class AppInitializationProvider with ChangeNotifier {
  AppInitializationProvider({required this._adProvider});

  AppState<List<Currency>> _parallelState = AppState.loading();
  AppState<List<Currency>> _officialState = AppState.loading();

  /// The app-wide AdProvider (the one the widget tree reads), so the
  /// interstitial loaded here is the one the UI later shows.
  final AdProvider _adProvider;
  AppState<List<Currency>> get parallelState => _parallelState;
  AppState<List<Currency>> get officialState => _officialState;

  List<Currency>? get currencies => _parallelState.data;
  List<Currency>? get officialCurrencies => _officialState.data;

  Future<void> initializeApp() async {
    // Retry from ErrorApp lands here too: reset both states so the UI shows
    // loading instead of the previous error.
    if (_parallelState.isError || _officialState.isError) {
      _parallelState = AppState.loading();
      _officialState = AppState.loading();
      notifyListeners();
    }

    try {
      final fetched = await Future.wait([
        MainRepository().getDailyCurrencies(),
        MainRepository().getOfficialDailyCurrencies(),
      ]);
      _parallelState = AppState.success(fetched[0]);
      _officialState = AppState.success(fetched[1]);
    } catch (e, stackTrace) {
      handleInitializationError(e, stackTrace);
    } finally {
      notifyListeners();
      // Remove native splash only after this frame renders so the transition
      // goes native-splash → real UI with no blank flash in between.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        FlutterNativeSplash.remove();
      });
      _deferOtherInitializations();
    }
  }

  Future<void> _deferOtherInitializations() async {
    await Future.wait([
      _step('Firebase Analytics', _enableFirebaseAnalytics),
      _step('Remote Config', RemoteConfigService.instance.initialize),
      _initializeAdsAndPermissions(),
    ]);
    AppLogger.logInfo('Deferred Firebase and related services initialized.');
  }

  /// Order matters here:
  /// - iOS shows one system prompt at a time, so asking for tracking and
  ///   notifications together can drop one of them (and a missing ATT
  ///   prompt is an App Store rejection).
  /// - The first ad request should go out after the ATT answer and after
  ///   the Mobile Ads SDK has finished initialising.
  /// Each step is isolated so one failure doesn't skip the rest.
  Future<void> _initializeAdsAndPermissions() async {
    await _step('Tracking authorization', _requestTrackingAuthorization);
    await _step('Mobile Ads', _initializeMobileAds);
    await _step('Interstitial ad', _loadInterstitialAd);
    await _step('Notification permissions', _requestNotificationPermissions);
    await _step('Firebase Messaging', _setupFirebaseMessaging);
  }

  Future<void> _step(String name, Future<void> Function() run) async {
    try {
      await run();
    } catch (error, stackTrace) {
      AppLogger.logError('Deferred initialization failed: $name',
          error: error, stackTrace: stackTrace, isFatal: true);
    }
  }

  void handleInitializationError(Object? e, StackTrace stackTrace) {
    if (e is DataFetchFailureException) {
      AppLogger.logError('initializeApp: Failed during app initialization.',
          error: e, stackTrace: stackTrace, isFatal: true);
      _parallelState =
          AppState.error('Failed to load essential data: ${e.message}');
      _officialState =
          AppState.error('Failed to load essential data: ${e.message}');
    } else {
      AppLogger.logError(
          'initializeApp: Unhandled exception during initialization',
          error: e,
          stackTrace: stackTrace,
          isFatal: true);
      _parallelState =
          AppState.error('Unhandled exception during initialization');
      _officialState =
          AppState.error('Unhandled exception during initialization');
    }
  }

  Future<void> _loadInterstitialAd() async {
    _adProvider.loadInterstitialAd();
    AppLogger.logInfo('InterstitialAd loading initiated.');
  }

  Future<void> _enableFirebaseAnalytics() async {
    FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
    AppLogger.logInfo('Firebase Analytics collection enabled.');
  }

  Future<void> _requestTrackingAuthorization() async {
    // iOS 14.5+ requires an ATT prompt before IDFA is available to AdMob.
    if (!Platform.isIOS) return;
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  }

  Future<void> _initializeMobileAds() async {
    await MobileAds.instance.initialize();
    AppLogger.logInfo('MobileAds activated.');
  }

  Future<void> _requestNotificationPermissions() async {
    await requestNotificationPermissions();
    AppLogger.logInfo('Notification permissions requested.');
  }

  Future<void> _setupFirebaseMessaging() async {
    await setupFirebaseMessaging();
    AppLogger.logInfo('Firebase Messaging setup completed.');
  }

  Future<void> requestNotificationPermissions() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    // ignore: unused_local_variable
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> setupFirebaseMessaging() async {
    final messaging = FirebaseMessaging.instance;
    final prefs = PreferencesService();

    // Never log the FCM token itself — it can be used to push
    // notifications to the specific device it identifies and would
    // leak into device logs / crash reports if included. Log
    // presence only.
    final token = await messaging.getToken();
    AppLogger.logDebug(
      token == null ? 'FCM token unavailable' : 'FCM token acquired',
    );

    final desiredLanguage = await prefs.getSelectedLanguage() ?? 'en';
    final subscribedLanguage = await prefs.getFcmSubscribedLanguage();

    if (subscribedLanguage == desiredLanguage) {
      AppLogger.logInfo(
          "FCM: already subscribed to 'allDevices_$desiredLanguage', skipping.");
    } else if (subscribedLanguage == null) {
      // First run on this fix: purge any topic subscriptions the previous
      // "unsubscribe-all-then-resubscribe" code path may have left behind,
      // then subscribe to the current language exactly once.
      const supportedLocales = AppLocalizations.supportedLocales;
      for (final locale in supportedLocales) {
        await messaging.unsubscribeFromTopic('allDevices_${locale.languageCode}');
      }
      await messaging.subscribeToTopic('allDevices_$desiredLanguage');
      await prefs.setFcmSubscribedLanguage(desiredLanguage);
      AppLogger.logInfo(
          "FCM: migrated topic subscription to 'allDevices_$desiredLanguage'.");
    } else {
      await messaging.unsubscribeFromTopic('allDevices_$subscribedLanguage');
      await messaging.subscribeToTopic('allDevices_$desiredLanguage');
      await prefs.setFcmSubscribedLanguage(desiredLanguage);
      AppLogger.logInfo(
          "FCM: swapped topic 'allDevices_$subscribedLanguage' → 'allDevices_$desiredLanguage'.");
    }
  }
}
