import 'dart:async';

import 'package:flutter/foundation.dart';

import '../analytics/analytics_event.dart';
import '../analytics/analytics_service.dart';
import 'ad_diagnostics.dart';
import 'ad_policy.dart';
import 'banner_ad.dart';

enum AdFormat { interstitial, rewarded }

enum InterstitialPlacement { afterAnalysis, history }

/// A completed form operation is not permission to request ads. Permission
/// still comes exclusively from UMP's canRequestAds(). A pending operation
/// has no outcome: it must keep the fullscreen guard held.
enum ConsentFormOutcome { completed, failed }

/// Read-only SDK permission/presentation state shared with banner slots.
/// Foreground and fullscreen changes hide a banner, not revoke consent.
@immutable
class AdPresentationState {
  const AdPresentationState({
    this.canRequestAds = false,
    this.foreground = true,
    this.fullscreenBusy = false,
    this.bannerUnlocked = false,
  });
  final bool canRequestAds;
  final bool foreground;
  final bool fullscreenBusy;

  /// False until a result has been viewed on this install: no banner slot
  /// at all, not even its blank reservation.
  final bool bannerUnlocked;
  bool get canPresent => canRequestAds && foreground && !fullscreenBusy;
}

class _NoAdPresentation implements ValueListenable<AdPresentationState> {
  const _NoAdPresentation();
  @override
  AdPresentationState get value => const AdPresentationState();
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

/// [rewardSaveFailed]: the SDK reported the reward as earned, but saving it
/// failed, so nothing was granted. It is never used for a voluntary close.
enum AdOutcome { skipped, dismissed, rewarded, failed, rewardSaveFailed }

/// Testable SDK boundary: SDK errors, profile data and response text stay out.
abstract interface class FullscreenAd {
  /// The native ad this wraps. An adapter may deliver one native ad through
  /// several wrappers; they must all report the same identity.
  Object get identity;
  Future<void> show({
    required VoidCallback onDismissed,
    required VoidCallback onFailed,
    required VoidCallback onImpression,
    required VoidCallback onClick,
    required void Function(double, String, String) onPaid,
    required VoidCallback onReward,
  });
  Future<void> dispose();
}

abstract interface class AdNetwork {
  Future<void> initializeSdk();
  Future<void> load(
    AdFormat format,
    void Function(FullscreenAd) onLoaded,
    VoidCallback onFailed,
  );
}

/// The Google UMP entry points also serve as the consent gate when a preferred
/// network is configured. The coordinator owns ordering, timeouts and retry.
abstract interface class AdsBackend implements AdNetwork {
  /// Consent-info update: true on success, false on an SDK error. It may never
  /// complete.
  Future<bool> updateConsentInfo();

  /// Completes once a required consent form has been dismissed, or could not
  /// be shown. It may never complete, and that is NOT evidence that a form
  /// closed.
  Future<ConsentFormOutcome> showConsentFormIfRequired();

  /// Same closure semantics as [showConsentFormIfRequired].
  Future<ConsentFormOutcome> showPrivacyOptionsForm();
  Future<bool> canRequestAds();
  Future<bool> privacyOptionsRequired();
}

abstract class AdService {
  BannerBackend? get banners;
  ValueListenable<AdPresentationState> get presentation;

  /// A native banner click can open an overlay without an Android pause.
  void setBannerOverlayOpen(bool value);
  Future<void> initialize();
  void preloadInterstitial();
  void preloadRewarded();
  bool get isInterstitialLoaded;
  bool get isRewardedLoaded;
  bool get privacyOptionsRequired;
  Future<void> showPrivacyOptions();
  Future<void> markReadingViewed(DateTime local);
  Future<void> showInterstitial({
    required VoidCallback onDismissed,
    InterstitialPlacement placement = InterstitialPlacement.afterAnalysis,
  });
  Future<AdOutcome> showRewarded({
    required Future<void> Function() onEarnedReward,
    String placement = 'reading',
  });
  void setForeground(bool value);

  /// A verified Plus entitlement: no banner, no fullscreen ad, no loads.
  /// Turning it off restores the ordinary free policy; it never shows an ad.
  void setAdFree(bool value);

  /// Claims the shared fullscreen guard for a non-ad overlay (store
  /// checkout). False while an ad, UMP form or banner overlay holds it.
  bool claimFullscreen();
  void releaseFullscreen();
  void dispose();
}

class NoOpAdService implements AdService {
  const NoOpAdService();
  @override
  BannerBackend? get banners => null;
  @override
  ValueListenable<AdPresentationState> get presentation =>
      const _NoAdPresentation();
  @override
  void setBannerOverlayOpen(bool value) {}
  @override
  Future<void> initialize() async {}
  @override
  void preloadInterstitial() {}
  @override
  void preloadRewarded() {}
  @override
  bool get isInterstitialLoaded => false;
  @override
  bool get isRewardedLoaded => false;
  @override
  bool get privacyOptionsRequired => false;
  @override
  Future<void> showPrivacyOptions() async {}
  @override
  Future<void> markReadingViewed(DateTime local) async {}
  @override
  Future<void> showInterstitial({
    required VoidCallback onDismissed,
    InterstitialPlacement placement = InterstitialPlacement.afterAnalysis,
  }) async => onDismissed();
  @override
  Future<AdOutcome> showRewarded({
    required Future<void> Function() onEarnedReward,
    String placement = 'reading',
  }) async => AdOutcome.skipped;
  @override
  void setForeground(bool value) {}
  @override
  void setAdFree(bool value) {}
  @override
  bool claimFullscreen() => true;
  @override
  void releaseFullscreen() {}
  @override
  void dispose() {}
}

class _Slot {
  FullscreenAd? ad;
  DateTime? loadedAt;
  bool loading = false;
  int generation = 0;
  int failures = 0;
  bool tryFallback = false;
  Timer? timeout;
  Timer? retry;
  Timer? expiry;
}

/// One cached ad/format and one fullscreen lock across both formats.
/// No future load ever replays a skipped placement.
class ManagedAdService implements AdService, AlternateBannerBackend {
  ManagedAdService({
    required this.backend,
    required this.policy,
    this.preferredNetwork,
    this.analytics = const NoopAnalyticsService(),
    DateTime Function()? nowUtc,
    DateTime Function()? nowLocal,
  }) : nowUtc = nowUtc ?? _utc,
       nowLocal = nowLocal ?? DateTime.now;
  final AdsBackend backend;
  final AdNetwork? preferredNetwork;
  bool _preferredReady = false;
  @override
  BannerBackend? get banners =>
      preferredNetwork is BannerBackend && backend is BannerBackend
      ? this
      : backend is BannerBackend
      ? backend as BannerBackend
      : null;

  @override
  Future<BannerHandle?> createBanner({
    required int width,
    required BannerCallbacks callbacks,
  }) => _preferredReady
      ? (preferredNetwork as BannerBackend).createBanner(
          width: width,
          callbacks: callbacks,
        )
      : (backend as BannerBackend).createBanner(
          width: width,
          callbacks: callbacks,
        );

  @override
  Future<BannerHandle?> createAlternateBanner({
    required int width,
    required BannerCallbacks callbacks,
  }) async {
    if (_preferredReady) await backend.initializeSdk();
    if (_disposed || !_allowed || !_foreground) return null;
    return (backend as BannerBackend).createBanner(
      width: width,
      callbacks: callbacks,
    );
  }

  final AdPolicy policy;
  final AnalyticsService analytics;
  final DateTime Function() nowUtc;
  final DateTime Function() nowLocal;
  static DateTime _utc() => DateTime.now().toUtc();
  static const cacheLifetime = Duration(minutes: 50);
  static const loadTimeout = Duration(seconds: 15);

  /// Bound on each UMP step that shows no UI. Never applied to a form.
  static const consentTimeout = Duration(seconds: 15);

  /// Minimum spacing between consent attempts started by a resume.
  static const consentRetryInterval = Duration(minutes: 1);
  final _slots = {for (final format in AdFormat.values) format: _Slot()};
  Future<void>? _initializing;

  /// The one consent gather or privacy-options flow in progress.
  Future<void>? _consentWork;
  int _consentGeneration = 0;
  DateTime? _consentStartedAt;
  bool _consentRetryable = false, _privacyRequired = false;
  bool _allowed = false,
      _foreground = true,
      _disposed = false,
      _fullscreen = false;
  bool _bannerOverlay = false;
  bool _adFree = false;
  final _presentation = ValueNotifier(const AdPresentationState());
  @override
  ValueListenable<AdPresentationState> get presentation => _presentation;
  void _publishPresentation() {
    if (_disposed) return;
    final previous = _presentation.value;
    final busy = _fullscreen || _bannerOverlay;
    // Ad-free, and a new install before its first viewed result, read as
    // "no permission" so banner slots drop their ad. Rewarded ads do not read
    // this: a Plus owner or a brand-new reader may still opt in to one.
    final canRequest = _allowed && !_adFree && policy.hasViewedReading;
    if (previous.canRequestAds == canRequest &&
        previous.foreground == _foreground &&
        previous.fullscreenBusy == busy &&
        previous.bannerUnlocked == policy.hasViewedReading)
      return;
    _presentation.value = AdPresentationState(
      canRequestAds: canRequest,
      foreground: _foreground,
      fullscreenBusy: busy,
      bannerUnlocked: policy.hasViewedReading,
    );
  }

  @override
  void setAdFree(bool value) {
    if (_disposed || value == _adFree) return;
    _adFree = value;
    // Plus drops banners and interstitials. An opt-in rewarded ad stays
    // available: a Plus owner who spent all six credits may watch one for a
    // bonus credit. A late interstitial success is discarded by its stale
    // generation.
    if (value) _clearSlot(_slots[AdFormat.interstitial]!);
    _publishPresentation();
    if (!value) {
      preloadInterstitial();
      preloadRewarded();
    }
  }

  @override
  bool claimFullscreen() {
    if (_disposed || _fullscreen || _bannerOverlay || _consentWork != null) {
      return false;
    }
    _fullscreen = true;
    _publishPresentation();
    return true;
  }

  @override
  void releaseFullscreen() {
    if (_disposed || !_fullscreen) return;
    _fullscreen = false;
    _publishPresentation();
  }

  @override
  void setBannerOverlayOpen(bool value) {
    if (_disposed) return;
    _bannerOverlay = value;
    _publishPresentation();
  }

  void _event(
    String action,
    AdFormat format, {
    String? placement,
    String? reason,
    double? value,
    String? currency,
    String? precision,
  }) {
    try {
      analytics.record(
        AnalyticsEvent.adLifecycle(
          action: action,
          format: format.name,
          placement: placement,
          reason: reason,
          value: value,
          currency: currency,
          precision: precision,
        ),
      );
    } catch (_) {
      /* Telemetry must never block content/rewards. */
    }
  }

  @override
  Future<void> initialize() => _initializing ??= _initialize();
  Future<void> _initialize() async {
    AdDiagnostics.record(
      'Runtime: ${preferredNetwork == null ? 'AdMob only' : 'LevelPlay + AdMob'}',
    );
    await policy.initialize();
    _publishPresentation();
    await _exclusive(_gatherConsent);
  }

  /// Joins the consent flow already running rather than starting a second.
  Future<void> _exclusive(Future<void> Function() body) =>
      _consentWork ??= body().whenComplete(() => _consentWork = null);

  bool _consentCurrent(int generation) =>
      !_disposed && generation == _consentGeneration;

  Future<T?> _bounded<T>(Future<T> Function() step) async {
    try {
      return await Future<T>.sync(step).timeout(consentTimeout);
    } catch (_) {
      return null;
    }
  }

  /// A UMP form may be on screen until [form] completes. No timer releases
  /// the guard: a timeout says nothing about whether the form closed.
  Future<ConsentFormOutcome> _holdingFullscreen(
    Future<ConsentFormOutcome> Function() form,
  ) async {
    _fullscreen = true;
    _publishPresentation();
    try {
      return await form();
    } catch (_) {
      // Preserve the existing SDK contract for a failed form operation, but
      // do not confuse that failure with a successfully completed choice.
      return ConsentFormOutcome.failed;
    } finally {
      _fullscreen = false;
      _publishPresentation();
    }
  }

  Future<void> _gatherConsent() async {
    if (_disposed) return;
    final generation = ++_consentGeneration;
    _consentStartedAt = nowUtc();
    final updated = await _bounded(backend.updateConsentInfo) ?? false;
    if (!_consentCurrent(generation)) return;
    var collectionCompleted = false;
    if (updated) {
      final outcome = await _holdingFullscreen(
        backend.showConsentFormIfRequired,
      );
      if (!_consentCurrent(generation)) return;
      collectionCompleted = outcome == ConsentFormOutcome.completed;
    }
    await _settleConsent(generation, collectionCompleted: collectionCompleted);
  }

  /// After an update error or timeout, UMP may still hold consent from an
  /// earlier session. Ask the SDK; never assume either answer.
  Future<void> _settleConsent(
    int generation, {
    required bool collectionCompleted,
  }) async {
    final allowed = await _bounded(backend.canRequestAds);
    final required = await _bounded(backend.privacyOptionsRequired);
    if (!_consentCurrent(generation)) return;
    AdDiagnostics.record('UMP canRequestAds: ${allowed ?? 'unavailable'}');
    if (required != null) _privacyRequired = required;
    _preferredReady = false;
    var ready = false;
    if (allowed == true) {
      final preferred = preferredNetwork;
      if (preferred != null) {
        final primaryStartup = Future<bool>.sync(() async {
          await preferred.initializeSdk();
          return true;
        }).catchError((Object _) => false);
        // Start fallback promptly on slow connections. A late success may
        // still provide ads for the same consent session on future requests.
        _preferredReady = await primaryStartup.timeout(
          const Duration(seconds: 5),
          onTimeout: () => false,
        );
        if (!_consentCurrent(generation)) return;
        AdDiagnostics.record(
          'LevelPlay startup: ${_preferredReady ? 'ready' : 'failed or timed out'}',
        );
        if (!_preferredReady) {
          unawaited(
            primaryStartup.then((started) {
              if (!started || !_consentCurrent(generation)) return;
              _preferredReady = true;
              _allowed = true;
              _consentRetryable = false;
              AdDiagnostics.record(
                'LevelPlay startup: ready after fallback began',
              );
              _publishPresentation();
              preloadInterstitial();
              preloadRewarded();
            }),
          );
        }
      }
      ready = _preferredReady;
      if (!ready) {
        final fallbackReady = await _bounded(() async {
          await backend.initializeSdk();
          return true;
        });
        AdDiagnostics.record(
          'AdMob startup: ${fallbackReady == true ? 'ready' : 'failed or timed out'}',
        );
        ready = _preferredReady || fallbackReady == true;
      }
      if (!_consentCurrent(generation)) return;
    }
    _allowed = ready;
    _publishPresentation();
    // Only a completed collection can suppress re-prompting for this session.
    // An update succeeding does NOT mean a form loaded or the reader answered.
    _consentRetryable = !ready && !(collectionCompleted && allowed == false);
    preloadInterstitial();
    preloadRewarded();
  }

  void _retryConsentOnResume() {
    if (_initializing == null ||
        _consentWork != null ||
        _allowed ||
        !_consentRetryable ||
        (_fullscreen || _bannerOverlay) ||
        _disposed) {
      return;
    }
    final started = _consentStartedAt;
    if (started != null) {
      final age = nowUtc().difference(started);
      if (age >= Duration.zero && age < consentRetryInterval) return;
    }
    unawaited(_exclusive(_gatherConsent));
  }

  @override
  bool get privacyOptionsRequired => _privacyRequired;
  @override
  Future<void> showPrivacyOptions() async {
    if (_disposed ||
        _fullscreen ||
        _bannerOverlay ||
        !_foreground ||
        _consentWork != null) {
      return;
    }
    await _exclusive(() async {
      final generation = ++_consentGeneration;
      _consentStartedAt = nowUtc();
      _allowed = false;
      _publishPresentation();
      _clearSlots();
      final outcome = await _holdingFullscreen(backend.showPrivacyOptionsForm);
      if (!_consentCurrent(generation)) return;
      await _settleConsent(
        generation,
        collectionCompleted: outcome == ConsentFormOutcome.completed,
      );
    });
  }

  @override
  Future<void> markReadingViewed(DateTime local) =>
      policy.markViewed(local).then((_) => _publishPresentation());
  bool _valid(_Slot slot) {
    if (slot.ad == null || slot.loadedAt == null) return false;
    final age = nowUtc().difference(slot.loadedAt!);
    return age >= Duration.zero && age < cacheLifetime;
  }

  @override
  bool get isInterstitialLoaded => _valid(_slots[AdFormat.interstitial]!);
  @override
  bool get isRewardedLoaded => _valid(_slots[AdFormat.rewarded]!);
  @override
  void preloadInterstitial() => _load(AdFormat.interstitial);
  @override
  void preloadRewarded() => _load(AdFormat.rewarded);
  void _discard(FullscreenAd ad) {
    unawaited(Future<void>.sync(ad.dispose).catchError((Object _) {}));
  }

  void _load(AdFormat format) {
    if (_disposed || !_allowed || !_foreground || _blockedByPlus(format)) {
      return;
    }
    final slot = _slots[format]!;
    if (slot.loading || slot.retry != null || _valid(slot)) return;
    final expired = slot.ad;
    slot.ad = null;
    slot.loadedAt = null;
    slot.expiry?.cancel();
    if (expired != null) _discard(expired);
    slot.loading = true;
    final generation = ++slot.generation;
    FullscreenAd? acceptedAd;
    final usePreferred = _preferredReady && !slot.tryFallback;
    final source = usePreferred ? 'LevelPlay' : 'AdMob';
    _event('request', format);
    bool current() =>
        !_disposed &&
        _allowed &&
        !_blockedByPlus(format) &&
        slot.loading &&
        slot.generation == generation;
    void failed(String reason) {
      if (!current()) return;
      slot.timeout?.cancel();
      slot.loading = false;
      slot.tryFallback = usePreferred;
      AdDiagnostics.record('$source ${format.name}: $reason');
      _event('load_failed', format, reason: reason);
      _retry(format);
    }

    slot.timeout = Timer(loadTimeout, () => failed('load_timeout'));
    unawaited(
      Future<void>.sync(() async {
        if (_preferredReady && !usePreferred) {
          await backend.initializeSdk();
          if (!current()) return;
          if (!_foreground) {
            slot.timeout?.cancel();
            slot.loading = false;
            return;
          }
        }
        final network = usePreferred ? preferredNetwork! : backend;
        AdDiagnostics.record('$source ${format.name}: request');
        await network.load(format, (ad) {
          // A duplicate success must not dispose the same accepted object
          // after it has moved out of the cache into a native fullscreen.
          // Compare native ads, not wrappers: the Google adapter wraps
          // every callback in a fresh object.
          if (identical(acceptedAd?.identity, ad.identity)) return;
          if (!current()) {
            _discard(ad);
            return;
          }
          acceptedAd = ad;
          slot.timeout?.cancel();
          slot.loading = false;
          slot.failures = 0;
          slot.tryFallback = false;
          slot.ad = ad;
          slot.loadedAt = nowUtc();
          AdDiagnostics.record('$source ${format.name}: loaded');
          _event('loaded', format);
          if (_foreground) _scheduleExpiry(format);
        }, () => failed('sdk_load_failed'));
      }).catchError((Object _) => failed('load_exception')),
    );
  }

  void _scheduleExpiry(AdFormat format) {
    final slot = _slots[format]!;
    slot.expiry?.cancel();
    if (slot.loadedAt == null) return;
    final remaining = cacheLifetime - nowUtc().difference(slot.loadedAt!);
    slot.expiry = Timer(
      remaining > Duration.zero ? remaining : Duration.zero,
      () => _load(format),
    );
  }

  void _retry(AdFormat format, {bool newFailure = true}) {
    final slot = _slots[format]!;
    if (newFailure) slot.failures++;
    if (!_foreground || _disposed || !_allowed || slot.retry != null) return;
    final seconds = 1 << slot.failures.clamp(1, 6);
    slot.retry = Timer(Duration(seconds: seconds), () {
      slot.retry = null;
      _load(format);
    });
  }

  @override
  void setForeground(bool value) {
    if (_disposed || value == _foreground) return;
    _foreground = value;
    _publishPresentation();
    for (final format in AdFormat.values) {
      final slot = _slots[format]!;
      if (!value) {
        slot.retry?.cancel();
        slot.retry = null;
        slot.expiry?.cancel();
      } else if (_valid(slot)) {
        _scheduleExpiry(format);
      } else if (slot.failures > 0 && !slot.loading) {
        _retry(format, newFailure: false);
      } else {
        _load(format);
      }
    }
    if (value) _retryConsentOnResume();
    // Resume only preloads; never displays.
  }

  String? _commonSkip(AdFormat format) {
    if (_disposed) return 'disposed';
    if (_blockedByPlus(format)) return 'ad_free';
    if (!_foreground) return 'background';
    if (!_allowed) return 'consent_or_initialization';
    if (_fullscreen || _bannerOverlay) return 'fullscreen_busy';
    if (!_valid(_slots[format]!)) return 'not_ready';
    return null;
  }

  @override
  Future<void> showInterstitial({
    required VoidCallback onDismissed,
    InterstitialPlacement placement = InterstitialPlacement.afterAnalysis,
  }) async {
    try {
      final reason =
          _commonSkip(AdFormat.interstitial) ??
          policy.skipReason(nowLocal(), nowUtc());
      if (reason != null) {
        AdDiagnostics.record(
          'Interstitial ${placement.name}: skipped ($reason)',
        );
        _event(
          'skipped',
          AdFormat.interstitial,
          placement: placement.name,
          reason: reason,
        );
        preloadInterstitial();
        return;
      }
      await _show(AdFormat.interstitial, placement.name, null);
    } finally {
      onDismissed();
    }
  }

  @override
  Future<AdOutcome> showRewarded({
    required Future<void> Function() onEarnedReward,
    String placement = 'reading',
  }) async {
    final reason = _commonSkip(AdFormat.rewarded);
    if (reason != null) {
      AdDiagnostics.record('Rewarded: skipped ($reason)');
      _event(
        'skipped',
        AdFormat.rewarded,
        placement: placement,
        reason: reason,
      );
      preloadRewarded();
      return AdOutcome.skipped;
    }
    return _show(AdFormat.rewarded, placement, onEarnedReward);
  }

  Future<AdOutcome> _show(
    AdFormat format,
    String placement,
    Future<void> Function()? reward,
  ) async {
    _fullscreen = true;
    _publishPresentation();
    final slot = _slots[format]!;
    final ad = slot.ad!;
    slot.ad = null;
    slot.loadedAt = null;
    slot.expiry?.cancel();
    final done = Completer<AdOutcome>();
    bool ended = false,
        earned = false,
        saveFailed = false,
        rewardSeen = false,
        impressed = false,
        paidReported = false;
    Future<void>? rewardSave;
    Future<void> finish(bool failed) async {
      if (ended) return;
      ended = true;
      if (!failed && format == AdFormat.interstitial)
        await policy.markDismissed(nowUtc());
      if (rewardSave != null) await rewardSave;
      _discard(ad);
      _fullscreen = false;
      _publishPresentation();
      _event(
        failed ? 'show_failed' : 'dismissed',
        format,
        placement: placement,
      );
      _load(format);
      done.complete(
        earned
            ? AdOutcome.rewarded
            : saveFailed
            ? AdOutcome.rewardSaveFailed
            : failed
            ? AdOutcome.failed
            : AdOutcome.dismissed,
      );
    }

    void earn() {
      if (rewardSeen || ended || reward == null) return;
      rewardSeen = true;
      earned = true;
      rewardSave = Future<void>.sync(reward).catchError((Object _) {
        earned = false;
        saveFailed = true;
        _event('reward_save_failed', format, placement: placement);
      });
    }

    _event('show_requested', format, placement: placement);
    try {
      ad
          .show(
            onDismissed: () => unawaited(finish(false)),
            onFailed: () => unawaited(finish(true)),
            onReward: earn,
            onImpression: () {
              if (!impressed && !ended) {
                impressed = true;
                _event('impression', format, placement: placement);
              }
            },
            onClick: () {
              if (!ended) _event('clicked', format, placement: placement);
            },
            onPaid: (value, currency, precision) {
              // Revenue can be delivered late. It cannot navigate or reward,
              // and must not be lost solely because dismissal arrived first.
              if (!paidReported) {
                paidReported = true;
                _event(
                  'paid',
                  format,
                  placement: placement,
                  value: value,
                  currency: currency,
                  precision: precision,
                );
              }
            },
          )
          .catchError((Object _) => unawaited(finish(true)));
    } catch (_) {
      unawaited(finish(true));
    }
    // No duration watchdog: 8 seconds is NOT a native dismissal.
    return done.future;
  }

  /// Plus never loads or shows an interstitial; banners follow
  /// [presentation]. Only an opt-in rewarded ad remains.
  bool _blockedByPlus(AdFormat format) =>
      _adFree && format != AdFormat.rewarded;

  void _clearSlots() => _slots.values.forEach(_clearSlot);

  void _clearSlot(_Slot slot) {
    slot.generation++;
    slot.loading = false;
    slot.timeout?.cancel();
    slot.retry?.cancel();
    slot.expiry?.cancel();
    slot.retry = null;
    slot.tryFallback = false;
    if (slot.ad != null) _discard(slot.ad!);
    slot.ad = null;
    slot.loadedAt = null;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _allowed = false;
    _publishPresentation();
    _disposed = true;
    _presentation.dispose();
    _clearSlots();
  }
}
