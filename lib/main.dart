import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dinar_echange/providers/app_provider.dart';
import 'package:dinar_echange/services/preferences_service.dart';
import 'package:dinar_echange/l10n/gen_l10n/app_localizations.dart';
import 'package:dinar_echange/views/app_navigation.dart';
import 'package:dinar_echange/theme/theme.dart';
import 'package:dinar_echange/views/error/error_view.dart';
import 'package:dinar_echange/widgets/skeletons.dart';
import 'package:dinar_echange/providers/appinit_provider.dart';
import 'package:dinar_echange/utils/enums.dart';
import 'package:dinar_echange/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:dinar_echange/utils/logging.dart';
import 'package:dinar_echange/providers/admob_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

/// Runs in a separate background isolate when a push arrives while the
/// app is terminated or backgrounded. It must be a top-level function
/// marked as an entry point, or release builds tree-shake it away.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Keep the native splash on-screen until AppInitializationProvider tears
  // it down after the first real frame is rendered.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  AppLogger.logInfo('Firebase Core initialized.');
  // Must be registered before runApp so pushes that arrive while the
  // app is in the background are handled from the first launch.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await PreferencesService().init();
  await SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  // Read PackageInfo up-front so Sentry init can tag every event with
  // the exact build. Without this, all crash events land in one bucket
  // and you can't tell v1.4.8+45 crashes from v1.4.8+44.
  final info = await PackageInfo.fromPlatform();

  // Sentry hooks FlutterError.onError + PlatformDispatcher.instance.onError
  // itself, so uncaught framework/isolate errors flow through automatically.
  // Only actually ship events in release — in debug the local logger is
  // enough and dev crashes shouldn't pollute the dashboard.
  await SentryFlutter.init(
    (options) {
      // Empty DSN disables sending — we only ship events in release,
      // so debug builds don't pollute the dashboard while dev work
      // still triggers the local logger.
      options.dsn = kReleaseMode
          ? 'https://f1f7a30618f258e33a66822c14ab9637@o4508345478742016.ingest.de.sentry.io/4511980717867088'
          : '';
      // Crash reports only — no performance monitoring, no quota burn.
      options.tracesSampleRate = 0.0;
      // Format matches the Sentry convention: `<package>@<version>+<build>`.
      options.release =
          '${info.packageName}@${info.version}+${info.buildNumber}';
      options.environment = kReleaseMode ? 'production' : 'development';
    },
    appRunner: () {
      // Kick off the daily-rates fetch before runApp so the network work
      // overlaps with the widget tree building.
      // One AdProvider for the whole app. AppInitializationProvider loads
      // the interstitial into it once the Mobile Ads SDK is ready.
      final adProvider = AdProvider();
      final appInit = AppInitializationProvider(adProvider: adProvider)
        ..initializeApp();
      runApp(DinarEchange(appInit: appInit, adProvider: adProvider));
    },
  );
}

class DinarEchange extends StatelessWidget {
  const DinarEchange(
      {super.key, required this.appInit, required this.adProvider});

  final AppInitializationProvider appInit;
  final AdProvider adProvider;

  @override
  Widget build(BuildContext context) {
    final materialTheme = MaterialTheme();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider.value(value: appInit),
        ChangeNotifierProvider.value(value: adProvider),
      ],
      child: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: !kReleaseMode,
            debugShowMaterialGrid: false,
            //
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context)!.app_title,
            //
            theme: materialTheme.light(),
            darkTheme: materialTheme.dark(),
            highContrastTheme: materialTheme.lightHighContrast(),
            highContrastDarkTheme: materialTheme.darkHighContrast(),
            themeMode: appProvider.themeMode,
            //
            locale: appProvider.currentLocale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            //
            builder: (context, child) {
              // Clamp Dynamic Type / font-scale so the 64pt hero rate
              // doesn't overflow the card at extreme accessibility
              // sizes — but still let users scale up meaningfully.
              final mq = MediaQuery.of(context);
              final clamped = mq.copyWith(
                textScaler: mq.textScaler
                    .clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3),
              );
              return MediaQuery(
                data: clamped,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const AppStartup(),
          );
        },
      ),
    );
  }
}

class AppStartup extends StatelessWidget {
  const AppStartup({super.key});

  @override
  Widget build(BuildContext context) {
    // Only listen to the two LoadState fields we branch on. Locale /
    // theme / package-info notifies on AppInit no longer rebuild the
    // whole startup switch.
    return Selector<AppInitializationProvider, ({LoadState p, LoadState o})>(
      selector: (_, provider) => (
        p: provider.parallelState.state,
        o: provider.officialState.state,
      ),
      builder: (context, states, _) {
        final loading = states.p == LoadState.loading ||
            states.o == LoadState.loading;
        final error =
            states.p == LoadState.error || states.o == LoadState.error;
        if (loading) {
          // On first launch the native splash is still covering this widget.
          // On a manual retry from ErrorApp, the splash is already gone, so
          // the skeleton takes over.
          return const Scaffold(body: CurrencyListSkeleton());
        } else if (error) {
          // Use listen:false — the retry callback doesn't need to hold a
          // dependency here.
          return ErrorApp(
            onRetry: () => Provider.of<AppInitializationProvider>(context,
                    listen: false)
                .initializeApp(),
          );
        }
        return const AppNavigation();
      },
    );
  }
}
