import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show
        LicenseEntryWithLineBreaks,
        LicenseRegistry,
        TargetPlatform,
        defaultTargetPlatform;
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/services.dart'
    show DeviceOrientation, MethodChannel, SystemChrome, rootBundle;

import 'app.dart';
import 'analytics/analytics_service.dart';
import 'analytics/firebase_analytics_sink.dart';
import 'billing/plus_billing.dart';
import 'billing/plus_demo.dart';
import 'billing/plus_entitlement.dart';
import 'data/current_context_provider.dart';
import 'data/daily_energy_insight_deck.dart';
import 'data/engine_daily_brief_provider.dart';
import 'data/guidance_lock_store.dart';
import 'data/home_description_deck.dart';
import 'data/locale_controller.dart';
import 'data/locale_store.dart';
import 'data/shared_preferences_daily_energy_insight_store.dart';
import 'data/shared_preferences_history_repository.dart';
import 'data/shared_preferences_home_description_store.dart';
import 'data/shared_preferences_profile_repository.dart';
import 'data/reading_quota_controller.dart';
import 'data/ritual_tut_store.dart';
import 'local_engine/local_reading_repository.dart';
import 'reading_dependencies.dart';
import 'services/ad_service.dart';
import 'services/network_guard.dart';

/// AstraCue calculates entirely on the device.
///
/// There is no API base URL, no HTTP client and no server to reach: the
/// reading engine is bundled in the app (`lib/local_engine/`) and runs on a
/// background isolate. A build needs no `--dart-define`, and an installed APK
/// produces readings in airplane mode. The seven languages are compiled in
/// too — nothing is translated over the network at runtime.
///
/// The app may still use the network later for ads, analytics or store
/// services. The symbolic calculation never does.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  _registerFontLicenses();

  // Shared with `EngineDailyBriefProvider` below, so Home's ambient preview
  // and a real reveal both go through the one on-device engine and context
  // resolver rather than standing up a second instance of either.
  const repository = LocalReadingRepository();
  const contextProvider = DeviceCurrentContextProvider();
  // A ChangeNotifier, so Home and a Result opened from it stay in step.
  final dailyEnergyInsights = DailyEnergyInsightController(
    store: const SharedPreferencesDailyEnergyInsightStore(),
  );
  final analytics = ProductAnalytics(
    store: const SharedPreferencesAnalyticsConsentStore(),
    sink: const bool.fromEnvironment('FIREBASE_ANALYTICS_ENABLED')
        ? FirebaseAnalyticsSink()
        : const NoopAnalyticsSink(),
  );
  // Optional telemetry must not extend the startup ritual or hold Home back.
  // The consent control is disabled until this background load settles.
  unawaited(analytics.ensureLoaded());
  final adsEnabled = AdConstants.adsEnabled;
  const privacyPolicyUrl = String.fromEnvironment('PRIVACY_POLICY_URL');
  final AdService adService = adsEnabled
      ? AdMobService(analytics: analytics)
      : const NoOpAdService();
  final plusConfig = PlusBillingConfig.fromEnvironment();
  const plusEnabled = PlusBillingConfig.plusEnabled;
  // Debug + PLUS_DEMO_BILLING + PLUS_ENABLED only; a release build always uses
  // the store, and when VIP is turned off (`PLUS_ENABLED=false`, the default)
  // neither debug nor release builds expose any VIP UI.
  final plusDemo = effectiveDemoPlusBilling(plusEnabled: plusEnabled);
  final PlusEntitlementController? plus = plusEnabled
      ? PlusEntitlementController(
          store: plusDemo ? DemoPlusStore() : InAppPurchasePlusStore(),
          verifier: plusDemo
              ? const DemoPlusVerifier()
              : plusVerifierFor(plusConfig),
          productId: plusConfig.productId,
          liteProductId: plusConfig.liteProductId,
          upgradeProductId: plusConfig.upgradeProductId,
          ads: adService,
          // The approved CTA's reference price and discount are preview copy; the
          // store build stays blocked on them until real offer data exists.
          requireSupportedSaleClaims: !plusDemo,
          acceptDemoProofs: plusDemo,
        )
      : null;
  final quotaManager = SharedPreferencesReadingQuotaController(plus: plus);
  final localeController = LocaleController(
    store: const SharedPreferencesLocaleStore(),
    analytics: analytics,
  );
  // Load while the first Flutter frame animates. The app keeps the language-
  // neutral startup view until both tasks finish, so saved languages never
  // flash through English content.
  final startupPreparation = Future.wait<void>([
    initializeDateFormatting(),
    localeController.ensureLoaded(),
    quotaManager.ensureLoaded(),
    // Local only: a Plus owner's first frame is already ad-free and at 6.
    if (plus != null) plus.loadCached(),
  ]);

  runApp(
    DecisionCompassApp(
      minimumStartupDuration: const Duration(milliseconds: 3000),
      startupPreparation: startupPreparation,
      onContentReady: () {
        // UMP may show a native form; only start after the first content frame.
        unawaited(adService.initialize());
        if (plus != null) {
          unawaited(plus.start());
        }
        if (defaultTargetPlatform == TargetPlatform.android) {
          unawaited(
            const MethodChannel('astracue/startup')
                .invokeMethod<void>('contentReady'),
          );
        }
      },
      onDetached: adService.dispose,
      internetCheck: probeInternet,
      dependencies: ReadingDependencies(
        repository: repository,
        contextProvider: contextProvider,
        historyRepository: const SharedPreferencesHistoryRepository(),
        profileRepository: const SharedPreferencesProfileRepository(),
        dailyBriefProvider: const EngineDailyBriefProvider(
          repository: repository,
          contextProvider: contextProvider,
        ),
        homeDescriptionDeck: const HomeDescriptionDeck(
          store: SharedPreferencesHomeDescriptionStore(),
        ),
        dailyEnergyInsights: dailyEnergyInsights,
        localeController: localeController,
        analytics: analytics,
        quotaManager: quotaManager,
        adService: adService,
        adsEnabled: adsEnabled,
        plusEnabled: plusEnabled,
        privacyPolicyUrl: privacyPolicyUrl,
        guidanceLocks: adsEnabled
            ? GuidanceLockStore(backup: const BlockStoreCounterBackup())
            : null,
        plus: plus,
        ritualTutStore: const SharedPreferencesRitualTutStore(),
      ),
    ),
  );
}

/// The SIL Open Font License for the bundled Noto families, so it appears in
/// the standard Flutter licence list rather than only sitting in the assets.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final entry in const {
      'Noto Sans': 'assets/fonts/OFL-NotoSans.txt',
      'Noto Sans CJK': 'assets/fonts/OFL-NotoSansCJK.txt',
      'Unicode CLDR': 'assets/licenses/UNICODE-LICENSE.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        entry.key,
      ], await rootBundle.loadString(entry.value));
    }
  });
}
