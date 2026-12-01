import 'package:flutter_test/flutter_test.dart';
// The plugin's channel lives in src/; there is no public handle to it.
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ad_instance_manager.dart'
    show instanceManager;
import 'package:dinar_echange/providers/admob_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(instanceManager.channel, (call) async {
      calls.add(call.method);
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(instanceManager.channel, null);
  });

  test('constructing an AdProvider does not request an interstitial', () {
    // Screens create their own AdProvider just to host a banner; each one
    // used to fire an interstitial request from the constructor.
    AdProvider();
    AdProvider();
    AdProvider();

    expect(calls.where((m) => m == 'loadInterstitialAd'), isEmpty);
  });

  test('loadInterstitialAd requests exactly one interstitial', () async {
    AdProvider().loadInterstitialAd();
    await Future<void>.delayed(Duration.zero);

    expect(calls.where((m) => m == 'loadInterstitialAd'), hasLength(1));
  });
}
