import 'package:decision_compass/app_locale.dart';
import 'package:decision_compass/app_profile.dart';
import 'package:decision_compass/data/models/models.dart' as engine;
import 'package:decision_compass/models.dart';
import 'package:decision_compass/pages/loading_page.dart';
import 'package:decision_compass/pages/result_page.dart';
import 'package:decision_compass/pages/ritual_page.dart';
import 'package:decision_compass/services/ad_policy.dart';
import 'package:decision_compass/services/ad_service.dart';
import 'package:decision_compass/services/banner_ad.dart';
import 'package:decision_compass/widgets/ad_banner_slot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ads_test_fakes.dart';
import 'banner_test_fakes.dart';
import 'reading_test_rig.dart';

void main() {
  setUpAll(loadBundledFonts);
  late FakeBannerBackend backend;
  late ManagedAdService ads;
  void slotTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      backend = FakeBannerBackend();
      ads = ManagedAdService(
        backend: backend,
        // A reading has been viewed; a new install has no banner before one.
        policy: AdPolicy(store: MemoryAdPolicyStore()..day = '2026-10-20'),
      );
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        ads.dispose();
        await tester.pump();
      }
    });
  }

  Widget slot({BannerPlacement placement = BannerPlacement.home}) => Scaffold(
    body: Column(
      children: [
        const Expanded(child: Center(child: Text('App content'))),
        AdBannerSlot(ads: ads, placement: placement),
      ],
    ),
  );
  final native = find.byWidgetPredicate(
    (widget) =>
        widget.key is ValueKey<String> &&
        (widget.key as ValueKey<String>).value.startsWith(
          'fake_native_banner_',
        ),
  );

  slotTest(
    'collapsed at 0dp before load and on no-fill; geometry stable across refreshes',
    (tester) async {
      useScreen(tester);
      await tester.pumpWidget(MaterialApp(home: slot()));
      await tester.pump();
      expect(backend.banners, isEmpty);
      expect(find.textContaining('Astra Store'), findsNothing);
      expect(native, findsNothing);
      expect(find.byKey(const Key('banner_layout_slot')), findsNothing);
      expect(tester.getSize(find.byType(AdBannerSlot)).height, 0);

      await ads.initialize();
      await tester.pump();
      // Still 0dp while loading the initial banner (no blank gap).
      expect(find.byKey(const Key('banner_layout_slot')), findsNothing);
      expect(tester.getSize(find.byType(AdBannerSlot)).height, 0);

      // No-fill / failure keeps the slot at 0dp.
      backend.banners.single.callbacks.failed();
      await tester.pump();
      expect(find.byKey(const Key('banner_layout_slot')), findsNothing);
      expect(tester.getSize(find.byType(AdBannerSlot)).height, 0);

      // Retry succeeds -> expands to real banner height + 8dp separation.
      await tester.pump(const Duration(seconds: 2));
      backend.banners.last.callbacks.loaded();
      await tester.pump();
      expect(native, findsOneWidget);
      final loadedRect = tester.getRect(
        find.byKey(const Key('banner_layout_slot')),
      );
      expect(loadedRect.height, 58);
      expect(tester.getSize(native), const Size(360, 50));

      // Subsequent SDK refresh failure/success never bounces the slot height.
      backend.banners.last.callbacks.failed();
      await tester.pump();
      expect(
        tester.getRect(find.byKey(const Key('banner_layout_slot'))),
        loadedRect,
      );
      expect(native, findsOneWidget);
    },
  );

  slotTest(
    'covered route removes native view; pop reuses without new request',
    (tester) async {
      await ads.initialize();
      await tester.pumpWidget(MaterialApp(home: slot()));
      await tester.pump();
      backend.banners.single.callbacks.loaded();
      await tester.pump();
      final context = tester.element(find.text('App content'));
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Profile')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.byKey(const Key('fake_native_banner_0'), skipOffstage: false),
        findsNothing,
      );
      expect(backend.banners.single.disposals, 0);
      Navigator.of(tester.element(find.text('Profile'))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(native, findsOneWidget);
      expect(backend.banners, hasLength(1));
    },
  );

  slotTest('a platform view mounts offstage before load at 0dp, shows on load', (
    tester,
  ) async {
    backend.mountBeforeLoad = true;
    await ads.initialize();
    await tester.pumpWidget(MaterialApp(home: slot()));
    await tester.pump();
    final ad = backend.banners.single as FakeMountedBannerHandle;
    final nativeKey = find.byKey(const Key('fake_native_banner_0'));
    final nativeOffstage = find.byKey(
      const Key('fake_native_banner_0'),
      skipOffstage: false,
    );
    // Mounted offstage with non-zero size so AndroidView creates and loads,
    // while taking 0dp in the visible layout until onAdLoaded fires.
    expect(nativeKey, findsNothing);
    expect(nativeOffstage, findsOneWidget);
    expect(tester.getSize(find.byType(AdBannerSlot)).height, 0);
    expect(ad.loads, 1);
    expect(ad.visible, true);

    ads.setForeground(false);
    await tester.pump();
    expect(nativeOffstage, findsOneWidget);
    expect(ad.visible, false);
    ads.setForeground(true);
    await tester.pump();
    expect(ad.visible, true);
    expect(ad.loads, 1);

    ad.callbacks.loaded();
    await tester.pump();
    expect(nativeKey, findsOneWidget);
    expect(tester.getSize(find.byType(AdBannerSlot)).height, 58);

    // Background hides the native view offstage without destroying/reloading.
    ads.setForeground(false);
    await tester.pump();
    expect(nativeKey, findsNothing);
    expect(nativeOffstage, findsOneWidget);
    expect(ad.visible, false);
    ads.setForeground(true);
    await tester.pump();
    expect(nativeKey, findsOneWidget);
    expect(ad.loads, 1);
  });

  slotTest('mounted platform view failure collapses back to 0dp and disposes', (
    tester,
  ) async {
    backend.mountBeforeLoad = true;
    await ads.initialize();
    await tester.pumpWidget(MaterialApp(home: slot()));
    await tester.pump();
    final ad = backend.banners.single as FakeMountedBannerHandle;
    expect(tester.getSize(find.byType(AdBannerSlot)).height, 0);
    ad.callbacks.failed();
    await tester.pump();
    expect(ad.disposals, 1);
    expect(
      find.byKey(const Key('fake_native_banner_0'), skipOffstage: false),
      findsNothing,
    );
    expect(tester.getSize(find.byType(AdBannerSlot)).height, 0);
  });

  slotTest(
    'modal sheet hides banner even though underlying content remains visible',
    (tester) async {
      await ads.initialize();
      await tester.pumpWidget(MaterialApp(home: slot()));
      await tester.pump();
      backend.banners.single.callbacks.loaded();
      await tester.pump();
      showModalBottomSheet<void>(
        context: tester.element(find.text('App content')),
        builder: (_) =>
            const SizedBox(height: 100, child: Text('Privacy controls')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(native, findsNothing);
      Navigator.of(tester.element(find.text('Privacy controls'))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(native, findsOneWidget);
      expect(backend.banners, hasLength(1));
    },
  );

  slotTest('background and fullscreen remove AdWidget from current route', (
    tester,
  ) async {
    await ads.initialize();
    await tester.pumpWidget(MaterialApp(home: slot()));
    await tester.pump();
    backend.banners.single.callbacks.loaded();
    await tester.pump();
    ads.setForeground(false);
    await tester.pump();
    expect(native, findsNothing);
    ads.setForeground(true);
    await tester.pump();
    expect(native, findsOneWidget);
    final reward = backend.ready(AdFormat.rewarded);
    final show = ads.showRewarded(onEarnedReward: () async {});
    await tester.pump();
    expect(native, findsNothing);
    reward.close();
    await show;
    await tester.pump();
    expect(native, findsOneWidget);
    expect(backend.banners, hasLength(1));
  });

  slotTest('width changes request correct size and reject old native view', (
    tester,
  ) async {
    useScreen(tester);
    await ads.initialize();
    await tester.pumpWidget(MaterialApp(home: slot()));
    await tester.pump();
    backend.banners.single.callbacks.loaded();
    await tester.pump();
    tester.view.physicalSize = const Size(412, 915);
    await tester.pump();
    await tester.pump();
    expect(backend.banners, hasLength(2));
    expect(backend.banners.first.disposals, 1);
    expect(backend.banners.last.size.width, 412);
    expect(native, findsNothing);
    backend.banners.last.callbacks.loaded();
    await tester.pump();
    expect(tester.getSize(native), const Size(412, 50));
    expect(tester.takeException(), isNull);
  });

  slotTest('NoOp has no reserved space, native plugin or fake advertisement', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AdBannerSlot(
            ads: NoOpAdService(),
            placement: BannerPlacement.home,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('banner_layout_slot')), findsNothing);
    expect(native, findsNothing);
  });

  final profile = AppProfile(
    userName: 'Alex',
    birthDate: DateTime(2001, 2, 12),
    birthCountryCode: 'VN',
    zodiacSign: ZodiacSign.aquarius,
    useCurrentLocation: false,
    safetyAcknowledged: true,
  );

  slotTest(
    'actual Home → Reveal → Loading/Result → Home: only current slot renders',
    (tester) async {
      useScreen(tester);
      await ads.initialize();
      final rig = ReadingTestRig(
        adService: ads,
        response: fixtureResponse('ready_yes_no_now.json'),
      );
      await rig.profileRepository.save(profile);
      await tester.pumpWidget(rig.app);
      await tester.pump();
      await tester.pump();
      backend.banners.single.callbacks.loaded();
      await tester.pump();
      expect(native, findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('find_direction')));
      await tester.tap(find.byKey(const Key('find_direction')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(find.byType(RitualPage), findsOneWidget);
      expect(backend.banners, hasLength(2));
      backend.banners.last.callbacks.loaded();
      await tester.pump();
      expect(native, findsOneWidget);
      expect(
        find.byKey(const Key('fake_native_banner_0'), skipOffstage: false),
        findsNothing,
      );
      await tester.tap(find.byKey(const Key('reveal_button')));
      await tester.pump(const Duration(milliseconds: 380));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(LoadingPage), findsOneWidget);
      expect(native, findsNothing);
      await tester.pump(const Duration(milliseconds: 5400));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.byType(ResultPage), findsOneWidget);
      expect(native, findsNothing);
      Navigator.of(tester.element(find.byType(ResultPage)))
          .popUntil((route) => route.isFirst);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.byKey(const Key('fake_native_banner_0')), findsOneWidget);
      expect(backend.banners, hasLength(2));
      expect(backend.banners.last.disposals, 1);
    },
  );

  slotTest(
    'new install: no banner on Home or Reveal until the first result is viewed',
    (tester) async {
      useScreen(tester);
      ads.dispose();
      ads = ManagedAdService(
        backend: backend,
        policy: AdPolicy(store: MemoryAdPolicyStore()),
      );
      await ads.initialize();
      final rig = ReadingTestRig(
        adService: ads,
        response: fixtureResponse('ready_yes_no_now.json'),
      );
      await rig.profileRepository.save(profile);
      await tester.pumpWidget(rig.app);
      await tester.pump();
      await tester.pump();
      expect(backend.banners, isEmpty, reason: 'Home before any reading');
      final frame = find.byKey(const Key('banner_layout_slot'));
      expect(frame, findsNothing, reason: 'no blank banner frame either');
      await tester.ensureVisible(find.byKey(const Key('find_direction')));
      await tester.tap(find.byKey(const Key('find_direction')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump();
      expect(find.byType(RitualPage), findsOneWidget);
      expect(backend.banners, isEmpty, reason: 'Reveal before any reading');
      expect(frame, findsNothing);
      await tester.tap(find.byKey(const Key('reveal_button')));
      await tester.pump(const Duration(milliseconds: 380));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 5400));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.byType(ResultPage), findsOneWidget);
      Navigator.of(tester.element(find.byType(ResultPage)))
          .popUntil((route) => route.isFirst);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(backend.banners, hasLength(1), reason: 'Home after the reading');
      expect(frame, findsNothing, reason: 'no blank frame before load');
      backend.banners.single.callbacks.loaded();
      await tester.pump();
      expect(frame, findsOneWidget);
      expect(native, findsOneWidget);
    },
  );

  for (final locale in AppLocale.values) {
    slotTest(
      'Reveal banner separated from CTA and safe-area at 360dp ${locale.name}',
      (tester) async {
        useScreen(tester);
        tester.view.padding = const FakeViewPadding(bottom: 24);
        tester.view.viewPadding = const FakeViewPadding(bottom: 24);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewPadding);
        await ads.initialize();
        final rig = ReadingTestRig(adService: ads);
        await tester.pumpWidget(
          localizedApp(
            locale: locale,
            home: RitualPage(
              mode: DecisionMode.yesNo,
              period: TimePeriod.now,
              category: engine.ReadingCategory.general,
              profile: profile,
              dependencies: rig.dependencies,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        backend.banners.single.callbacks.loaded();
        await tester.pump();
        final bannerRect = tester.getRect(native);
        final buttonRect = tester.getRect(
          find.byKey(const Key('reveal_button')),
        );
        expect(bannerRect.top, greaterThanOrEqualTo(buttonRect.bottom + 8));
        expect(bannerRect.bottom, lessThanOrEqualTo(640 - 24));
        expect(tester.takeException(), isNull);
      },
    );
  }
}
