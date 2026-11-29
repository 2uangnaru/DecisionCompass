import 'package:decision_compass/app.dart';
import 'package:decision_compass/app_locale.dart';
import 'package:decision_compass/app_profile.dart';
import 'package:decision_compass/billing/plus_billing.dart';
import 'package:decision_compass/billing/plus_demo.dart';
import 'package:decision_compass/billing/plus_entitlement.dart';
import 'package:decision_compass/data/action_guidance.dart';
import 'package:decision_compass/data/models/models.dart' as engine;
import 'package:decision_compass/data/reading_quota_controller.dart';
import 'package:decision_compass/local_engine/local_reading_engine.dart';
import 'package:decision_compass/models.dart';
import 'package:decision_compass/pages/ritual_page.dart';
import 'package:decision_compass/services/ad_runtime.dart';
import 'package:decision_compass/widgets/ad_banner_slot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'reading_test_rig.dart';

class _TrackingRewardAds extends CountingRewardAdService {
  bool adFree = false;
  int rewardAttempts = 0;

  @override
  void setAdFree(bool value) {
    adFree = value;
  }

  @override
  Future<AdOutcome> showRewarded({
    required Future<void> Function() onEarnedReward,
    String placement = 'reading',
  }) {
    rewardAttempts++;
    return super.showRewarded(
      onEarnedReward: onEarnedReward,
      placement: placement,
    );
  }
}

final _testProfile = AppProfile(
  userName: 'Alex',
  birthDate: DateTime(1994, 11, 12),
  birthTime: '09:30',
  birthCountryCode: 'VN',
  zodiacSign: ZodiacSign.scorpio,
  useCurrentLocation: false,
  safetyAcknowledged: true,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Macro horizons (week, month, quarter, year) engine & guidance', () {
    test('local engine computes distinct readings & peak windows for all 4 macro horizons', () {
      final calc = ReadingCalculator({
        'birthDate': '1994-11-12',
        'birthTime': '09:30',
        'birthCountry': 'VN',
        'traditionalProfile': 'male',
      });

      final keys = <String>{};
      for (final period in ['week', 'month', 'quarter', 'year']) {
        final json = calc.calculate(
          context: {
            'instantUtc': '2026-11-29T07:00:00Z',
            'deviceTimezone': 'Asia/Ho_Chi_Minh',
          },
          period: period,
          mode: 'act_wait',
          category: 'career',
        );
        final response = engine.ReadingResponse.fromJson(json);
        expect(
          response.status,
          anyOf(engine.ReadingStatus.ready, engine.ReadingStatus.balanced),
          reason: '$period should produce a usable result',
        );
        expect(response.readingKey, isNotNull);
        keys.add(response.readingKey!);
        expect(
          response.luckyWindows.length,
          2,
          reason: '$period should surface top 2 peak windows',
        );
        for (final locale in AppLocale.values) {
          final guidance = resolveActionGuidance(
            locale: locale,
            reading: response,
          );
          final paragraphs = guidance.headline.split('\n\n');
          expect(
            paragraphs.length,
            2,
            reason: '$period / ${locale.tag} must have exactly 2 paragraphs',
          );
          expect(guidance.shouldDo.trim(), isNotEmpty);
          expect(guidance.avoid.trim(), isNotEmpty);
          if (locale == AppLocale.hindi) {
            expect(guidance.headline.contains('.'), isFalse);
            expect(guidance.avoid.endsWith('।'), isTrue);
          }
        }
      }
      expect(keys.length, 4);
    });
  });

  group('Multi-tier IAP: Free vs Lite (\$1.99) vs Plus (\$2.99)', () {
    test('Lite skips 3h cooldown, turns off ads, stays capped at 3 turns/day, then upgrades to Plus (6 turns/day)', () async {
      final ads = _TrackingRewardAds();
      final demoStore = DemoPlusStore(delay: Duration.zero);
      final plus = PlusEntitlementController(
        store: demoStore,
        verifier: const DemoPlusVerifier(),
        productId: PlusBillingConfig.defaultProductId,
        liteProductId: PlusBillingConfig.defaultLiteProductId,
        upgradeProductId: PlusBillingConfig.defaultUpgradeProductId,
        ads: ads,
        requireSupportedSaleClaims: false,
        acceptDemoProofs: true,
      );
      await plus.start();

      final quota = SharedPreferencesReadingQuotaController(plus: plus);
      await quota.ensureLoaded();
      final t0 = DateTime(2026, 11, 29, 10, 0);

      // Free: 3 turns/day + 3h cooldown.
      expect(plus.tier, AccessTier.free);
      expect(ads.adFree, isFalse);
      expect(quota.maxDailyFreeReadings, 3);
      await quota.consumeReading(t0);
      expect(quota.isCooldown(t0.add(const Duration(minutes: 10))), isTrue);

      // Buy Lite: ad-free, 0s cooldown, still max 3 turns/day!
      final launchedLite = await plus.buy(target: AccessTier.lite);
      expect(launchedLite, isTrue);
      for (var i = 0; i < 6; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(plus.tier, AccessTier.lite);
      expect(plus.isLiteActive, isTrue);
      expect(plus.isActive, isFalse);
      expect(plus.isAdFree, isTrue);
      expect(ads.adFree, isTrue);
      expect(quota.maxDailyFreeReadings, 3);
      expect(quota.isCooldown(t0.add(const Duration(minutes: 10))), isFalse);

      // Consume 2nd and 3rd turns immediately without cooldown; 4th is blocked.
      await quota.consumeReading(t0.add(const Duration(minutes: 10)));
      await quota.consumeReading(t0.add(const Duration(minutes: 20)));
      expect(quota.isAvailable(t0.add(const Duration(minutes: 25))), isFalse);

      // Upgrade Lite -> Plus: 6 turns/day!
      final launchedPlus = await plus.buy(target: AccessTier.plus);
      expect(launchedPlus, isTrue);
      for (var i = 0; i < 6; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(plus.tier, AccessTier.plus);
      expect(plus.isActive, isTrue);
      expect(quota.maxDailyFreeReadings, 6);
      expect(quota.isAvailable(t0.add(const Duration(minutes: 25))), isTrue);

      plus.dispose();
      quota.dispose();
    });

    testWidgets(
      'RitualPage: macro horizons never trigger ads; Lite hides banner while all 4 long-term horizons stay Plus-only until upgrading',
      (tester) async {
        useScreen(tester, size: const Size(393, 900));
        final ads = _TrackingRewardAds();
        final plus = PlusEntitlementController(
          store: DemoPlusStore(delay: Duration.zero),
          verifier: const DemoPlusVerifier(),
          productId: PlusBillingConfig.defaultProductId,
          liteProductId: PlusBillingConfig.defaultLiteProductId,
          upgradeProductId: PlusBillingConfig.defaultUpgradeProductId,
          ads: ads,
          requireSupportedSaleClaims: false,
          acceptDemoProofs: true,
        );
        plus.start();
        await tester.pump();
        await tester.pump();
        await tester.pump();

        final rig = ReadingTestRig(
          locale: AppLocale.english,
          adService: ads,
          plus: plus,
          localNow: DateTime(2026, 11, 29, 15, 0),
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: AppLocale.english.locale,
            localizationsDelegates: compassLocalizationsDelegates,
            supportedLocales: compassSupportedLocales,
            home: RitualPage(
              mode: DecisionMode.actWait,
              period: TimePeriod.now,
              category: engine.ReadingCategory.career,
              profile: _testProfile,
              dependencies: rig.dependencies,
            ),
          ),
        );
        Future<void> pumpFrames() async {
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await pumpFrames();

        // Elapsed morning chip shows clean label without "· Passed".
        expect(find.text('Morning'), findsOneWidget);
        expect(find.text('Morning · Passed'), findsNothing);
        expect(find.byType(AdBannerSlot), findsOneWidget);

        // Free user tapping Month opens 2-tier Paywall ($1.99 Lite vs $2.99 Plus)
        // and NEVER invokes rewarded ads.
        await tester.tap(find.byKey(const Key('ritual_period_month')));
        await pumpFrames();
        expect(ads.rewardAttempts, 0);
        expect(find.byKey(const Key('astracue_plus_sheet')), findsOneWidget);
        expect(find.byKey(const Key('astracue_tier_lite_card')), findsOneWidget);
        expect(find.byKey(const Key('astracue_tier_plus_card')), findsOneWidget);
        expect(find.textContaining(r'$1.99'), findsWidgets);
        expect(find.textContaining(r'$2.99'), findsWidgets);
        // Play Policy compliance: no fake struck-through price or -60% OFF badge.
        expect(find.textContaining('-60%'), findsNothing);
        expect(find.textContaining(r'$7.49'), findsNothing);

        // Select Lite card and buy Lite.
        await tester.tap(find.byKey(const Key('astracue_tier_lite_card')));
        await pumpFrames();
        await tester.tap(find.byKey(const Key('astracue_lite_sheet_cta')));
        await pumpFrames();

        expect(plus.tier, AccessTier.lite);
        // Lite hides banner ads!
        expect(find.byType(AdBannerSlot), findsNothing);

        // Lite CANNOT view Week/Month/Quarter/Year: tapping Week opens
        // Upgrade-to-Plus sheet (and still 0 ads!).
        await tester.tap(find.byKey(const Key('ritual_period_week')));
        await pumpFrames();
        expect(ads.rewardAttempts, 0);
        expect(find.byKey(const Key('astracue_plus_sheet')), findsOneWidget);
        expect(find.byKey(const Key('astracue_plus_sheet_cta')), findsOneWidget);

        // Upgrade Lite -> Plus from the Upgrade sheet.
        await tester.tap(find.byKey(const Key('astracue_plus_sheet_cta')));
        await pumpFrames();
        expect(plus.tier, AccessTier.plus);
        expect(find.byKey(const Key('astracue_plus_sheet')), findsNothing);

        // Plus can tap Week & Quarter directly with no paywall.
        await tester.tap(find.byKey(const Key('ritual_period_week')));
        await tester.pump();
        expect(find.byKey(const Key('astracue_plus_sheet')), findsNothing);
        await tester.tap(find.byKey(const Key('ritual_period_quarter')));
        await tester.pump();
        expect(find.byKey(const Key('astracue_plus_sheet')), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        plus.dispose();
      },
    );

    test('StoreNativePurchaseVerifier accepts real Play/AppStore proofs and rejects demo/unknown proofs', () async {
      final verifier = plusVerifierFor(PlusBillingConfig.fromEnvironment());
      expect(verifier.isConfigured, isTrue);

      for (final sku in [
        PlusBillingConfig.defaultLiteProductId,
        PlusBillingConfig.defaultProductId,
        PlusBillingConfig.defaultUpgradeProductId,
      ]) {
        expect(
          await verifier.verify(
            PlusPurchaseProof(
              productId: sku,
              purchaseId: 'GPA.1234',
              serverVerificationData: 'real-play-token',
              source: 'google_play',
            ),
          ),
          PlusVerdict.valid,
        );
      }

      // Rejects demo proofs, empty tokens, and unknown product IDs.
      expect(
        await verifier.verify(
          const PlusPurchaseProof(
            productId: PlusBillingConfig.defaultProductId,
            purchaseId: 'demo-1',
            serverVerificationData: 'demo-tok',
            source: plusDemoSource,
          ),
        ),
        PlusVerdict.invalid,
      );
      expect(
        await verifier.verify(
          const PlusPurchaseProof(
            productId: PlusBillingConfig.defaultProductId,
            purchaseId: 'GPA.1234',
            serverVerificationData: '   ',
            source: 'google_play',
          ),
        ),
        PlusVerdict.invalid,
      );
      expect(
        await verifier.verify(
          const PlusPurchaseProof(
            productId: 'unknown_sku',
            purchaseId: 'GPA.1234',
            serverVerificationData: 'real-play-token',
            source: 'google_play',
          ),
        ),
        PlusVerdict.invalid,
      );
    });

    test('debugSetDemoTier toggles Free/Lite/Plus only when acceptDemoProofs is true', () async {
      final demoPlus = PlusEntitlementController(
        store: DemoPlusStore(delay: Duration.zero),
        verifier: const DemoPlusVerifier(),
        productId: PlusBillingConfig.defaultProductId,
        liteProductId: PlusBillingConfig.defaultLiteProductId,
        upgradeProductId: PlusBillingConfig.defaultUpgradeProductId,
        requireSupportedSaleClaims: false,
        acceptDemoProofs: true,
      );
      await demoPlus.debugSetDemoTier(AccessTier.lite);
      expect(demoPlus.tier, AccessTier.lite);
      await demoPlus.debugSetDemoTier(AccessTier.plus);
      expect(demoPlus.tier, AccessTier.plus);
      await demoPlus.debugSetDemoTier(AccessTier.free);
      expect(demoPlus.tier, AccessTier.free);
      demoPlus.dispose();

      // Store builds (acceptDemoProofs: false) completely ignore debugSetDemoTier.
      final storePlus = PlusEntitlementController(
        store: DemoPlusStore(delay: Duration.zero),
        verifier: plusVerifierFor(PlusBillingConfig.fromEnvironment()),
        productId: PlusBillingConfig.defaultProductId,
        liteProductId: PlusBillingConfig.defaultLiteProductId,
        upgradeProductId: PlusBillingConfig.defaultUpgradeProductId,
        requireSupportedSaleClaims: false,
        acceptDemoProofs: false,
      );
      await storePlus.debugSetDemoTier(AccessTier.plus);
      expect(storePlus.tier, AccessTier.free);
      storePlus.dispose();
    });
  });
}
