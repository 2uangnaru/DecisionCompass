import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

import 'ad_diagnostics.dart';
import 'ad_runtime.dart';
import 'banner_ad.dart';

class LevelPlayNetwork implements AdNetwork, BannerBackend {
  LevelPlayNetwork._();

  static const _runTestSuite =
      AdDiagnostics.enabled && bool.fromEnvironment('LEVELPLAY_TEST_SUITE');

  static const _appKey = String.fromEnvironment('LEVELPLAY_ANDROID_APP_KEY');
  static const _bannerUnit = String.fromEnvironment(
    'LEVELPLAY_ANDROID_BANNER_UNIT_ID',
  );
  static const _interstitialUnit = String.fromEnvironment(
    'LEVELPLAY_ANDROID_INTERSTITIAL_UNIT_ID',
  );
  static const _rewardedUnit = String.fromEnvironment(
    'LEVELPLAY_ANDROID_REWARDED_UNIT_ID',
  );

  static LevelPlayNetwork? configuredForAndroid() {
    if (kIsWeb ||
        !Platform.isAndroid ||
        _appKey.isEmpty ||
        _bannerUnit.isEmpty ||
        _interstitialUnit.isEmpty ||
        _rewardedUnit.isEmpty) {
      return null;
    }
    return LevelPlayNetwork._();
  }

  Future<void>? _initializing;

  @override
  Future<void> initializeSdk() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    try {
      if (_runTestSuite) {
        await LevelPlay.setMetaData({
          'is_test_suite': ['enable'],
        });
      }
      final result = _Initialization();
      // LevelPlay reads Google UMP consent for its configured vendors. The
      // coordinator only enters here after UMP says ad requests are allowed.
      unawaited(
        LevelPlay.init(
          initRequest: LevelPlayInitRequest(appKey: _appKey),
          initListener: result,
        ).catchError((Object error, StackTrace stack) {
          result.fail(error, stack);
        }),
      );
      await result.done.future;
      if (_runTestSuite) {
        unawaited(
          LevelPlay.launchTestSuite().catchError((Object _) {
            AdDiagnostics.record('LevelPlay Test Suite: launch failed');
          }),
        );
      }
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  @override
  Future<BannerHandle?> createBanner({
    required int width,
    required BannerCallbacks callbacks,
  }) async {
    if (width < LevelPlayAdSize.BANNER.width) return null;
    return _LevelPlayBanner(_bannerUnit, callbacks);
  }

  @override
  Future<void> load(
    AdFormat format,
    void Function(FullscreenAd) onLoaded,
    VoidCallback onFailed,
  ) async {
    final ad = format == AdFormat.interstitial
        ? _LevelPlayFullscreen(
            interstitial: LevelPlayInterstitialAd(adUnitId: _interstitialUnit),
          )
        : _LevelPlayFullscreen(
            rewarded: LevelPlayRewardedAd(adUnitId: _rewardedUnit),
          );
    bool loaded;
    try {
      loaded = await ad.load().timeout(const Duration(seconds: 13));
    } catch (_) {
      loaded = false;
    }
    if (loaded) {
      onLoaded(ad);
    } else {
      unawaited(ad.dispose().catchError((Object _) {}));
      onFailed();
    }
  }
}

class _Initialization implements LevelPlayInitListener {
  final done = Completer<void>();

  @override
  void onInitSuccess(LevelPlayConfiguration configuration) {
    AdDiagnostics.record('LevelPlay SDK initialized');
    if (!done.isCompleted) done.complete();
  }

  @override
  void onInitFailed(LevelPlayInitError error) {
    AdDiagnostics.record('LevelPlay init: code ${error.errorCode}');
    fail(StateError('LevelPlay initialization failed'));
  }

  void fail(Object error, [StackTrace? stack]) {
    if (!done.isCompleted) done.completeError(error, stack);
  }
}

class _LevelPlayFullscreen
    implements
        FullscreenAd,
        LevelPlayInterstitialAdListener,
        LevelPlayRewardedAdListener,
        LevelPlayImpressionDataListener {
  _LevelPlayFullscreen({this.interstitial, this.rewarded});
  final LevelPlayInterstitialAd? interstitial;
  final LevelPlayRewardedAd? rewarded;
  final _loaded = Completer<bool>();
  bool _disposed = false;
  bool _earned = false;
  bool _closed = false;
  Timer? _rewardGrace;
  VoidCallback? _dismissed, _failed, _impression, _clicked, _reward;
  void Function(double, String, String)? _paid;

  @override
  Object get identity => (interstitial ?? rewarded)!;

  Future<bool> load() {
    interstitial?.setListener(this);
    rewarded?.setListener(this);
    unawaited(
      (interstitial?.loadAd() ?? rewarded!.loadAd()).catchError((Object _) {
        if (!_loaded.isCompleted) _loaded.complete(false);
      }),
    );
    return _loaded.future;
  }

  @override
  Future<void> show({
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
    required VoidCallback onImpression,
    required VoidCallback onClick,
    required void Function(double, String, String) onPaid,
    required VoidCallback onReward,
  }) {
    _dismissed = onDismissed;
    _failed = onFailed;
    _impression = onImpression;
    _clicked = onClick;
    _paid = onPaid;
    _reward = onReward;
    interstitial?.setImpressionDataListener(this);
    rewarded?.setImpressionDataListener(this);
    return interstitial?.showAd() ?? rewarded!.showAd();
  }

  @override
  void onAdLoaded(LevelPlayAdInfo adInfo) {
    if (!_loaded.isCompleted) _loaded.complete(true);
  }

  @override
  void onAdLoadFailed(LevelPlayAdError error) {
    final format = rewarded == null ? 'interstitial' : 'rewarded';
    AdDiagnostics.record('LevelPlay $format load: code ${error.errorCode}');
    if (!_loaded.isCompleted) _loaded.complete(false);
  }

  @override
  void onAdInfoChanged(LevelPlayAdInfo adInfo) {}

  @override
  void onAdDisplayed(LevelPlayAdInfo adInfo) => _impression?.call();

  @override
  void onAdDisplayFailed(LevelPlayAdError error, LevelPlayAdInfo adInfo) {
    final format = rewarded == null ? 'interstitial' : 'rewarded';
    AdDiagnostics.record('LevelPlay $format show: code ${error.errorCode}');
    _failed?.call();
  }

  @override
  void onAdClicked(LevelPlayAdInfo adInfo) => _clicked?.call();

  @override
  void onAdClosed(LevelPlayAdInfo adInfo) {
    if (_closed || _disposed) return;
    _closed = true;
    if (rewarded == null || _earned) {
      _dismissed?.call();
    } else {
      // LevelPlay can deliver the earned event after the close callback.
      // Give that callback time without holding the UI indefinitely.
      _rewardGrace = Timer(
        const Duration(seconds: 3),
        () => _dismissed?.call(),
      );
    }
  }

  @override
  void onAdRewarded(LevelPlayReward reward, LevelPlayAdInfo adInfo) {
    if (_earned || _disposed) return;
    _earned = true;
    _reward?.call();
    if (_closed) {
      _rewardGrace?.cancel();
      _dismissed?.call();
    }
  }

  @override
  void onImpressionSuccess(LevelPlayImpressionData data) {
    final revenue = data.revenue;
    if (revenue != null) _paid?.call(revenue * 1000000, 'USD', '');
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _rewardGrace?.cancel();
    if (!_loaded.isCompleted) _loaded.complete(false);
    await (interstitial?.dispose() ?? rewarded!.dispose());
  }
}

class _LevelPlayBanner
    implements
        MountedBannerHandle,
        LevelPlayBannerAdViewListener,
        LevelPlayImpressionDataListener {
  _LevelPlayBanner(String unit, this.callbacks) {
    _view = LevelPlayBannerAdView(
      key: _viewKey,
      adUnitId: unit,
      adSize: LevelPlayAdSize.BANNER,
      listener: this,
      impressionDataListener: this,
      onPlatformViewCreated: () {
        final channel = _viewKey.currentState?.channel;
        if (_disposed) {
          channel?.setMethodCallHandler(null);
          return;
        }
        _channel = channel;
        _attached = true;
        unawaited(_loadWhenVisible());
      },
    );
  }

  final BannerCallbacks callbacks;
  final _viewKey = GlobalKey<LevelPlayBannerAdViewState>();
  MethodChannel? _channel;
  late final LevelPlayBannerAdView _view;
  bool _attached = false, _requested = false, _started = false;
  bool _visible = false, _disposed = false;

  @override
  BannerSize get size => BannerSize(_view.adSize.width, _view.adSize.height);

  @override
  Widget buildView() => _view;

  @override
  Future<void> load() async {
    _requested = true;
    await _loadWhenVisible();
  }

  Future<void> _loadWhenVisible() async {
    if (!_attached || !_requested || !_visible || _started || _disposed) return;
    _started = true;
    try {
      AdDiagnostics.record('LevelPlay banner: request');
      await _view.loadAd();
    } catch (_) {
      if (!_disposed) callbacks.failed();
    }
  }

  @override
  void setVisible(bool visible) {
    if (_visible == visible || _disposed) return;
    _visible = visible;
    if (!_attached) return;
    if (!_started) {
      unawaited(_loadWhenVisible());
      return;
    }
    final update = visible ? _view.resumeAutoRefresh : _view.pauseAutoRefresh;
    unawaited(update().catchError((Object _) {}));
  }

  // The plugin's native platform-view instance owns destruction on unmount.
  @override
  Future<void> dispose() async {
    _disposed = true;
    // The plugin unregisters its native handler, leaving the Dart handler
    // registered. Release it when each banner slot is invalidated.
    _channel?.setMethodCallHandler(null);
    _channel = null;
  }

  @override
  void onAdLoaded(LevelPlayAdInfo adInfo) {
    AdDiagnostics.record('LevelPlay banner: loaded');
    callbacks.loaded();
  }

  @override
  void onAdLoadFailed(LevelPlayAdError error) {
    AdDiagnostics.record('LevelPlay banner load: code ${error.errorCode}');
    callbacks.failed();
  }

  @override
  void onAdDisplayed(LevelPlayAdInfo adInfo) => callbacks.impression();

  @override
  void onAdDisplayFailed(LevelPlayAdInfo adInfo, LevelPlayAdError error) =>
      callbacks.failed();

  @override
  void onAdClicked(LevelPlayAdInfo adInfo) => callbacks.clicked();

  @override
  void onAdExpanded(LevelPlayAdInfo adInfo) => callbacks.opened();

  @override
  void onAdCollapsed(LevelPlayAdInfo adInfo) => callbacks.closed();

  @override
  void onAdLeftApplication(LevelPlayAdInfo adInfo) {}

  @override
  void onImpressionSuccess(LevelPlayImpressionData data) {
    final revenue = data.revenue;
    if (revenue != null) callbacks.paid(revenue * 1000000, 'USD', '');
  }
}
