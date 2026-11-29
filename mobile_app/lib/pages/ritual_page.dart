import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_profile.dart';
import '../analytics/analytics_event.dart';
import '../analytics/reward_analytics_attempt.dart';
import '../data/models/models.dart' as engine;
import '../data/period_availability.dart';
import '../local_engine/time/local_time.dart' show validZone;
import '../l10n/app_localizations.dart';
import '../localized_presentation.dart';
import '../models.dart';
import '../reading_dependencies.dart';
import '../reading_mapping.dart';
import '../services/ad_service.dart';
import '../services/banner_ad.dart';
import '../theme.dart';
import '../widgets/ad_banner_slot.dart';
import '../widgets/astracue_plus_ui.dart';
import '../widgets/celestial_ui.dart';
import '../widgets/responsible_use_sheet.dart';
import 'loading_page.dart';

class RitualPage extends StatefulWidget {
  const RitualPage({
    super.key,
    required this.mode,
    required this.period,
    required this.category,
    required this.profile,
    required this.dependencies,
    this.onSafetyAcknowledged,
    this.isCooldown,
    this.isQuotaExhausted,
  });

  final DecisionMode mode;
  final TimePeriod period;
  final engine.ReadingCategory category;
  final AppProfile profile;
  final ReadingDependencies dependencies;
  final ValueChanged<AppProfile>? onSafetyAcknowledged;

  /// Optional override for testing/previewing cooldown state.
  final bool? isCooldown;

  /// Optional override for testing/previewing daily quota exhausted state.
  final bool? isQuotaExhausted;

  @override
  State<RitualPage> createState() => _RitualPageState();
}

class _RitualPageState extends State<RitualPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  var _locked = false;
  var _checkingEntitlement = false;
  late bool _isCooldown;
  bool? _isQuotaExhaustedOverride;
  late String _countdownString;
  Timer? _countdownTimer;
  Timer? _periodRefreshTimer;
  late final AnimationController _pulseController;
  late final AnimationController _handTutController;
  var _handTutLoaded = false;
  var _handTutSeen = false;
  late AppProfile _profile = widget.profile;

  bool get _showHandTut =>
      _handTutLoaded &&
      !_handTutSeen &&
      !_profile.safetyAcknowledged &&
      !_locked &&
      !_isCooldown &&
      !_isQuotaExhausted &&
      _availability(_period).selectable;

  bool get _isQuotaExhausted {
    if (_isQuotaExhaustedOverride != null) {
      return _isQuotaExhaustedOverride!;
    }
    if (widget.isQuotaExhausted != null) {
      return widget.isQuotaExhausted!;
    }
    final now = widget.dependencies.nowLocal();
    final quota = widget.dependencies.quotaManager;
    return quota.bonusReadings == 0 &&
        quota.dailyFreeReadingsUsed(now) >= quota.maxDailyFreeReadings;
  }

  Duration get _pulseDuration => _isQuotaExhausted
      ? const Duration(milliseconds: 3200)
      : const Duration(milliseconds: 1500);

  void _syncPulseDuration() {
    final target = _pulseDuration;
    if (_pulseController.duration != target) {
      _pulseController.duration = target;
      if (_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    }
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    if (!_isCooldown && !_isQuotaExhausted) return;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final now = widget.dependencies.nowLocal();
      final remaining = widget.dependencies.quotaManager.remainingCooldown(now);
      if (remaining <= Duration.zero &&
          widget.dependencies.quotaManager.isAvailable(now)) {
        timer.cancel();
        setState(() {
          _isCooldown = false;
          _isQuotaExhaustedOverride = false;
          _countdownString = '00:00:00';
          _syncPulseDuration();
        });
      } else {
        setState(() {
          _countdownString = widget.dependencies.quotaManager
              .remainingTimeString(now);
        });
      }
    });
  }

  /// The floating locked/status notice currently on screen, or null for none.
  String? _notice;
  Timer? _noticeTimer;
  bool _noticeHolding = false;
  static const Duration _noticeDuration = Duration(milliseconds: 3000);

  late final AnimationController _noticeAnimation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    reverseDuration: const Duration(milliseconds: 300),
  );

  late final Animation<double> _noticeFade = CurvedAnimation(
    parent: _noticeAnimation,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );

  late final Animation<Offset> _noticeSlide =
      Tween<Offset>(begin: const Offset(-0.18, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _noticeAnimation,
          curve: Curves.easeOutCubic,
          reverseCurve: const Threshold(0),
        ),
      );

  void _showNotice(String message) {
    if (_noticeHolding && _notice == message) return;
    _noticeTimer?.cancel();
    setState(() {
      _notice = message;
      _noticeHolding = true;
    });
    if (MediaQuery.of(context).disableAnimations) {
      _noticeAnimation.value = 1;
    } else {
      _noticeAnimation.forward(from: 0);
    }
    _noticeTimer = Timer(_noticeDuration, _hideNotice);
  }

  void _hideNotice() {
    if (!mounted || _notice == null) return;
    _noticeHolding = false;
    if (MediaQuery.of(context).disableAnimations) {
      _noticeAnimation.value = 0;
      setState(() => _notice = null);
      return;
    }
    _noticeAnimation.reverse().then((_) {
      if (mounted && _noticeAnimation.value == 0) {
        setState(() => _notice = null);
      }
    });
  }

  Future<void> _watchAdAndUnlock() async {
    if (_rewardBusy) return;
    _rewardBusy = true;
    final reward = RewardAnalyticsAttempt(
      analytics: widget.dependencies.analytics,
      mode: toEngineMode(widget.mode),
      category: widget.category,
      period: toEnginePeriod(_period),
      language: widget.dependencies.localeController.locale,
      placement: RewardPlacement.reading,
      grantSource: RewardGrantSource.sdk,
    );
    AdOutcome outcome;
    try {
      outcome = await widget.dependencies.adService.showRewarded(
        onEarnedReward: () async {
          // Durable quota commit even if this route was closed during the ad.
          await widget.dependencies.quotaManager.earnBonusReading();
          reward.granted();
        },
      );
    } finally {
      _rewardBusy = false;
    }
    if (!mounted) return;
    if (outcome != AdOutcome.rewarded) {
      final notice = rewardOutcomeNotice(AppLocalizations.of(context), outcome);
      if (notice != null) _showNotice(notice);
      return;
    }
    setState(() {
      _isCooldown = false;
      _isQuotaExhaustedOverride = false;
      _syncPulseDuration();
    });
    _countdownTimer?.cancel();
    final l10n = AppLocalizations.of(context);
    _showNotice(l10n.adUnlockedReward);
  }

  void _onQuotaChanged() {
    if (mounted) {
      if (widget.dependencies.skipCooldownActive && widget.isCooldown == null) {
        // Lite & Plus remove the energy cooldown at once; the ritual must not
        // keep showing a wait (or an ad) captured before the purchase.
        final now = widget.dependencies.nowLocal();
        _isQuotaExhaustedOverride = widget.isQuotaExhausted;
        _isCooldown =
            _isQuotaExhausted ||
            widget.dependencies.quotaManager.isCooldown(now);
      }
      if (_isPeriodLocked(_period) || _isMacroTierLocked(_period)) {
        _period = TimePeriod.now;
      }
      _syncPulseDuration();
      setState(() {});
    }
  }

  final Set<TimePeriod> _unlockedPeriods = <TimePeriod>{};
  bool _rewardBusy = false;
  final Map<TimePeriod, ValueNotifier<int>> _periodTriggers = {};

  ValueNotifier<int> _periodTrigger(TimePeriod p) =>
      _periodTriggers.putIfAbsent(p, () => ValueNotifier<int>(0));

  /// Long-term macro horizons (`week`, `month`, `quarter`, `year`) are gated
  /// strictly by paid tier and can NEVER be unlocked via rewarded ads.
  bool _isMacroTierLocked(TimePeriod period) {
    if (!period.isMacroHorizon) return false;
    return switch (period) {
      TimePeriod.week ||
      TimePeriod.month => !widget.dependencies.canViewWeekAndMonth,
      TimePeriod.quarter ||
      TimePeriod.year => !widget.dependencies.canViewQuarterAndYear,
      _ => false,
    };
  }

  bool _isPeriodLocked(TimePeriod period) {
    // Macro horizons are never ad-locked (they use tier gating instead).
    if (period.isMacroHorizon) return false;
    // Lite, Plus, and ad-free builds unlock still-available intraday periods;
    // elapsed ones stay muted elsewhere.
    if (!widget.dependencies.adsEnabled ||
        period == TimePeriod.now ||
        widget.dependencies.adFreeActive) {
      return false;
    }
    final now = widget.dependencies.nowLocal();
    final quota = widget.dependencies.quotaManager;
    final inCooldown = widget.isCooldown ?? _isCooldown;
    if (quota.isFreeEnergyReady(now) && !inCooldown) {
      return false;
    }
    return !_unlockedPeriods.contains(period);
  }

  Future<void> _openMacroPaywall(TimePeriod period) async {
    if (!widget.dependencies.plusEnabled) return;
    final trigger = switch (period) {
      TimePeriod.week => PaywallTrigger.week,
      TimePeriod.month => PaywallTrigger.month,
      TimePeriod.quarter => PaywallTrigger.quarter,
      TimePeriod.year => PaywallTrigger.year,
      _ => PaywallTrigger.general,
    };
    await _openPlusSheet(trigger: trigger);
    if (!mounted) return;
    // If the user upgraded and unlocked this macro period, select it right away.
    if (!_isMacroTierLocked(period)) {
      setState(() => _period = period);
    }
  }

  /// Plays the rewarded ad straight from the locked chip, like Home.
  Future<void> _unlockPeriodWithAd(TimePeriod period) async {
    if (_rewardBusy) return;
    widget.dependencies.analytics.record(
      AnalyticsEvent.optionLocked(
        mode: toEngineMode(widget.mode),
        category: widget.category,
        period: toEnginePeriod(period),
        language: widget.dependencies.localeController.locale,
        placement: RewardPlacement.period,
      ),
    );
    _periodTriggers[period]?.value++;
    final reward = RewardAnalyticsAttempt(
      analytics: widget.dependencies.analytics,
      grantSource: RewardGrantSource.sdk,
      mode: toEngineMode(widget.mode),
      category: widget.category,
      period: toEnginePeriod(period),
      language: widget.dependencies.localeController.locale,
      placement: RewardPlacement.period,
    );
    _rewardBusy = true;
    try {
      final outcome = await widget.dependencies.adService.showRewarded(
        placement: 'period',
        onEarnedReward: () async {
          if (!mounted) return;
          setState(() {
            _unlockedPeriods.add(period);
            _period = period;
          });
          reward.granted();
        },
      );
      if (!mounted) return;
      final notice = rewardOutcomeNotice(AppLocalizations.of(context), outcome);
      if (notice != null) _showNotice(notice);
    } finally {
      _rewardBusy = false;
    }
  }

  void _notifyCooldownLocked() {
    widget.dependencies.analytics.record(
      AnalyticsEvent.readingLocked(
        mode: toEngineMode(widget.mode),
        category: widget.category,
        period: toEnginePeriod(_period),
        language: widget.dependencies.localeController.locale,
        reason: _isQuotaExhausted
            ? ReadingLockReason.exhausted
            : ReadingLockReason.cooldown,
        stage: ReadingLockStage.ritual,
      ),
    );
    final l10n = AppLocalizations.of(context);
    final message = _isQuotaExhausted
        ? l10n.quotaExhaustedNotice
        : l10n.energyAccumulating;
    _showNotice(message);
  }

  int get _freeReadingsUsed {
    if (_isQuotaExhausted) {
      return widget.dependencies.quotaManager.maxDailyFreeReadings;
    }
    final now = widget.dependencies.nowLocal();
    final quota = widget.dependencies.quotaManager;
    final used = quota.dailyFreeReadingsUsed(now);
    if (_isCooldown && used == 0) {
      return 1;
    }
    return used.clamp(0, quota.maxDailyFreeReadings);
  }

  Widget _quotaBadge({required Color accentColor}) {
    final quota = widget.dependencies.quotaManager;
    final total = quota.maxDailyFreeReadings;
    final remaining = total - _freeReadingsUsed;
    final bonus = quota.bonusReadings;
    final badgeText = bonus > 0
        ? '$remaining/$total (+$bonus)'
        : '$remaining/$total';

    return Container(
      key: const Key('ritual_quota_badge'),
      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0x660A1324),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.38),
          width: 0.85,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 4,
            offset: Offset(0, 1.5),
          ),
        ],
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: accentColor.withValues(alpha: 0.95),
        ),
      ),
    );
  }

  /// The IANA zone a reading taken now would resolve to.
  ///
  /// The reader's IANA zone, once it is known.
  ///
  /// Until it is, no named period can be chosen. How much of Morning is left
  /// is a question about the reader's clock, and an app that has not read that
  /// clock does not know the answer — offering the period anyway would be
  /// claiming it has time left on the strength of never having looked.
  String? _timezone;

  /// Whether the lookup is in flight, done, or failed. Drives the chip suffix
  /// and the retry control.
  _ZoneLookup _zoneLookup = _ZoneLookup.resolving;

  /// Guards against a Reveal tap starting a second lookup on top of the one
  /// the screen started when it opened.
  bool _resolvingZone = false;

  /// When the reading is for. Chosen here, beside the Reveal tap, so the
  /// moment and the period are picked together.
  late TimePeriod _period = widget.period;

  @override
  void initState() {
    super.initState();
    _isQuotaExhaustedOverride = widget.isQuotaExhausted;
    final now = widget.dependencies.nowLocal();
    final quota = widget.dependencies.quotaManager;
    final isExhausted =
        widget.isQuotaExhausted ??
        (quota.bonusReadings == 0 &&
            quota.dailyFreeReadingsUsed(now) >= quota.maxDailyFreeReadings);

    _isCooldown = widget.isCooldown ?? (isExhausted || quota.isCooldown(now));

    _countdownString = quota.remainingTimeString(now);
    if (_isCooldown || isExhausted) {
      _startCountdownTimer();
    }
    _pulseController = AnimationController(
      vsync: this,
      duration: isExhausted
          ? const Duration(milliseconds: 3200)
          : const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _handTutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    unawaited(_loadHandTut());
    WidgetsBinding.instance.addObserver(this);
    widget.dependencies.quotaManager.addListener(_onQuotaChanged);
    widget.dependencies.plus?.addListener(_onQuotaChanged);
    _resolveTimezone();
  }

  Future<void> _loadHandTut() async {
    if (_profile.safetyAcknowledged) {
      _handTutLoaded = true;
      _handTutSeen = true;
      return;
    }
    final store = widget.dependencies.ritualTutStore;
    final seen = store == null ? false : await store.isSeen();
    if (!mounted) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    setState(() {
      _handTutLoaded = true;
      _handTutSeen = seen || _handTutSeen;
      if (_showHandTut && !reduceMotion && !_handTutController.isAnimating) {
        _handTutController.repeat();
      }
    });
  }

  void _dismissHandTut() {
    if (_handTutSeen) return;
    _handTutSeen = true;
    _handTutController.stop();
    final store = widget.dependencies.ritualTutStore;
    if (store != null) {
      unawaited(store.markSeen());
    }
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations &&
        _handTutController.isAnimating) {
      _handTutController.stop();
    }
  }

  @override
  void didUpdateWidget(RitualPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isQuotaExhausted != oldWidget.isQuotaExhausted ||
        widget.isCooldown != oldWidget.isCooldown) {
      _isQuotaExhaustedOverride = widget.isQuotaExhausted;
      _isCooldown = widget.isCooldown ?? _isCooldown;
      _syncPulseDuration();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.dependencies.quotaManager.removeListener(_onQuotaChanged);
    widget.dependencies.plus?.removeListener(_onQuotaChanged);
    _periodRefreshTimer?.cancel();
    _countdownTimer?.cancel();
    _noticeTimer?.cancel();
    _noticeAnimation.dispose();
    _handTutController.dispose();
    _pulseController.dispose();
    for (final notifier in _periodTriggers.values) {
      notifier.dispose();
    }
    super.dispose();
  }

  /// Reads the reader's zone, and re-reads it on demand.
  ///
  /// Returns the zone, or null when it could not be established — either
  /// because the platform refused, or because it named a zone this build's tz
  /// database has never heard of, which is the same thing as far as working
  /// out how much of a local period is left.
  Future<String?> _resolveTimezone() async {
    if (_resolvingZone) return _timezone;
    _resolvingZone = true;
    if (mounted && _timezone == null) {
      setState(() => _zoneLookup = _ZoneLookup.resolving);
    }
    String? zone;
    try {
      zone = await widget.dependencies.contextProvider.currentTimezone();
      if (!validZone(zone)) zone = null;
    } catch (_) {
      zone = null;
    } finally {
      _resolvingZone = false;
    }
    if (!mounted) return zone;
    if (zone == null) {
      // Not "every period is fine": every named period is unanswerable, and
      // the chips say so, with a way to ask again. Any zone read earlier is
      // discarded rather than kept as a best guess — a lookup that fails at
      // the Reveal tap may be failing because the device's zone just changed.
      setState(() {
        _timezone = null;
        _zoneLookup = _ZoneLookup.failed;
      });
      _periodRefreshTimer?.cancel();
      _dropSelectionIfClosed();
      return null;
    }
    setState(() {
      _timezone = zone;
      _zoneLookup = _ZoneLookup.resolved;
    });
    // Every chip is now answerable, and a selection made before the zone
    // arrived may already be closed on the reader's own clock.
    _dropSelectionIfClosed();
    _schedulePeriodRefresh();
    return zone;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from the background can land well past a cutoff the timer
    // never got to fire for. The repaint is unconditional: a period the reader
    // did *not* pick can close while they are away, and only redrawing when
    // their own choice expired would leave the other chips lying.
    if (state != AppLifecycleState.resumed) return;
    if (!mounted) return;
    setState(() {});
    _dropSelectionIfClosed();
    _schedulePeriodRefresh();
  }

  /// The availability of [period] at this instant, by the reader's own zone.
  ///
  /// [zone] overrides the resolved one, so the Reveal tap can judge the
  /// selection by the zone the reading itself is about to use rather than by
  /// the one this screen happened to read when it opened.
  PeriodAvailability _availability(
    TimePeriod period, {
    DateTime? at,
    String? zone,
  }) {
    // NOW is the instant of the tap. It has no end and needs no clock, so it
    // survives a zone that never resolves.
    if (period.localHours == null) return PeriodAvailability.now;
    final resolved = zone ?? _timezone;
    if (resolved == null) return PeriodAvailability.unknownTimezone;
    return periodAvailability(
      period,
      instantUtc: at ?? widget.dependencies.nowUtc(),
      timezone: resolved,
    );
  }

  /// If the chosen period has closed, fall back to NOW and say why.
  ///
  /// Quietly leaving a closed period selected would let the reader tap Reveal
  /// on something that cannot produce a reading; quietly swapping in a
  /// different named period would answer a question they did not ask.
  void _dropSelectionIfClosed({DateTime? at, String? zone}) {
    if (!mounted || _locked) return;
    final availability = _availability(_period, at: at, zone: zone);
    if (availability.selectable) return;
    final closed = _period;
    setState(() => _period = TimePeriod.now);
    final l10n = AppLocalizations.of(context);
    final label = periodLabel(l10n, closed);
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        key: const Key('ritual_period_closed_notice'),
        duration: const Duration(seconds: 4),
        content: Text(switch (availability.status) {
          PeriodStatus.passed => l10n.periodHasPassed(label),
          PeriodStatus.unknownTimezone => l10n.timezoneUnavailableNotice,
          _ => l10n.periodNotEnoughTimeLeft(label),
        }),
      ),
    );
  }

  /// Re-render exactly when a period's availability actually changes — when
  /// it drops under its cutoff, when it ends, and when the local date turns
  /// over and re-opens them all — rather than on a poll.
  void _schedulePeriodRefresh() {
    _periodRefreshTimer?.cancel();
    final zone = _timezone;
    if (zone == null) return;
    final now = widget.dependencies.nowUtc();
    final next = nextAvailabilityChange(instantUtc: now, timezone: zone);
    if (next == null) return;
    final wait = next.difference(now.toUtc());
    _periodRefreshTimer = Timer(
      wait > Duration.zero ? wait : const Duration(seconds: 1),
      () {
        if (!mounted) return;
        setState(() {});
        _dropSelectionIfClosed();
        _schedulePeriodRefresh();
      },
    );
  }

  /// Re-checks the selection against the instant of this very tap.
  ///
  /// The chips may have been painted minutes ago. Revalidating here, against
  /// `nowUtc()` rather than the last render, is what stops a stale selection
  /// producing a reading — and it runs before anything is captured, saved or
  /// unlocked.
  bool _rejectClosedPeriod({DateTime? at, String? zone}) {
    final instant = at ?? widget.dependencies.nowUtc();
    if (_availability(_period, at: instant, zone: zone).selectable) {
      return false;
    }
    _dropSelectionIfClosed(at: instant, zone: zone);
    return true;
  }

  Future<void> _reveal() async {
    _dismissHandTut();
    if (_locked || _checkingEntitlement) return;
    _checkingEntitlement = true;
    try {
      final quota = widget.dependencies.quotaManager;
      await quota.ensureLoaded();
      if (!mounted) return;
      final local = widget.dependencies.nowLocal();
      if (!quota.isAvailable(local)) {
        setState(() {
          _isCooldown = true;
          _isQuotaExhaustedOverride =
              quota.bonusReadings == 0 &&
              quota.dailyFreeReadingsUsed(local) >= quota.maxDailyFreeReadings;
          _countdownString = quota.remainingTimeString(local);
          _syncPulseDuration();
        });
        _startCountdownTimer();
        _notifyCooldownLocked();
        return;
      }
      await _revealAvailable();
    } finally {
      _checkingEntitlement = false;
    }
  }

  Future<void> _revealAvailable() async {
    if (_locked) return;
    if (_isCooldown || _isQuotaExhausted) {
      _notifyCooldownLocked();
      return;
    }
    // The reading's moment is this tap, taken before any lookup, so a slow
    // one cannot move it — and it is also the instant every check below
    // judges the selection against.
    final instantUtc = widget.dependencies.nowUtc();
    // Cheap rejection first, against what the screen already knows.
    if (_rejectClosedPeriod(at: instantUtc)) return;
    // Then against the zone the reading is actually about to use. The screen
    // may have read its zone minutes ago, and a reader who has crossed a
    // border or whose device changed zone since then would otherwise have
    // their period judged by a clock that is no longer theirs.
    if (_period.localHours != null) {
      final zone = await _resolveTimezone();
      if (!mounted || _locked) return;
      // Unresolvable: `_resolveTimezone` has already dropped the selection
      // and shown why, so the period simply does not travel.
      if (zone == null) return;
      if (_rejectClosedPeriod(at: instantUtc, zone: zone)) return;
    }
    if (!_profile.safetyAcknowledged) {
      final agreed = await showResponsibleUseSheet(
        context,
        isFirstTimeAcknowledgement: true,
      );
      if (!agreed || !mounted) return;
      setState(() => _profile = _profile.copyWith(safetyAcknowledged: true));
      widget.onSafetyAcknowledged?.call(_profile);
    }
    // Checked again: the responsible-use sheet can sit open across a cutoff,
    // and this time against the tap's own instant, not the sheet's.
    if (_rejectClosedPeriod(at: instantUtc)) return;
    // A safety sheet or timezone lookup may have remained open while another
    // entry point consumed the last entitlement. UI state is not authority.
    if (!widget.dependencies.quotaManager.isAvailable(
      widget.dependencies.nowLocal(),
    )) {
      _notifyCooldownLocked();
      return;
    }
    setState(() => _locked = true);
    await Future<void>.delayed(const Duration(milliseconds: 360));
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LoadingPage(
          mode: widget.mode,
          period: _period,
          category: widget.category,
          profile: _profile,
          instantUtc: instantUtc,
          dependencies: widget.dependencies,
        ),
      ),
    );
  }

  Widget _noticeOverlay(bool compact) {
    final message = _notice;
    if (message == null) return const SizedBox.shrink();
    final isSuccess = message.startsWith('✨');
    final isExhausted = _isQuotaExhausted && !isSuccess;
    return CelestialFloatingNotice(
      message: message,
      opacity: _noticeFade,
      position: _noticeSlide,
      top: compact ? 44 : 50,
      noticeKey: const Key('ritual_locked_notice'),
      iconKey: const Key('ritual_notice_hourglass_icon'),
      isSuccess: isSuccess,
      isWarning: isExhausted,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isPeriodLocked(_period) || _isMacroTierLocked(_period)) {
      _period = TimePeriod.now;
    }
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return CelestialScaffold(
      // Keep the choice, reveal control and instruction in one top-to-bottom
      // flow. Spacing is kept compact and balanced so elements are never too far apart.
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 700;
                // Sized from the space actually available rather than from a
                // breakpoint, and capped by width so it never crowds the edges.
                final ringSize = math.min(
                  (constraints.maxHeight * 0.28).clamp(150.0, 220.0),
                  constraints.maxWidth * 0.62,
                );
                return Stack(
                  children: [
                    SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        compact ? 8 : 14,
                        20,
                        compact ? 12 : 24,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                              constraints.maxHeight - (compact ? 24 : 40),
                        ),
                        child: IntrinsicHeight(
                          child: _body(
                            compact,
                            ringSize,
                            ringSize * 0.825,
                            reduceMotion,
                          ),
                        ),
                      ),
                    ),
                    _noticeOverlay(compact),
                  ],
                );
              },
            ),
          ),
          // Lite & Plus are ad-free: no banner and no reserved blank slot.
          if (!widget.dependencies.adFreeActive)
            AdBannerSlot(
              ads: widget.dependencies.adService,
              placement: BannerPlacement.reveal,
              analytics: widget.dependencies.analytics,
            ),
        ],
      ),
    );
  }

  Widget _body(
    bool compact,
    double ringSize,
    double buttonSize,
    bool reduceMotion,
  ) {
    final l10n = AppLocalizations.of(context);
    final energySnapshot = _currentEnergySnapshot();
    final selectedPeriodElapsed = !_availability(_period).selectable;
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: _locked ? null : () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
            Expanded(
              child: Text(
                modeLabel(l10n, widget.mode),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: CompassColors.gold,
                  letterSpacing: trackingFor(context, 1.8),
                ),
              ),
            ),
            IconButton(
              key: const Key('ritual_responsible_use_button'),
              tooltip: l10n.responsibleUse,
              onPressed: _locked
                  ? null
                  : () => showResponsibleUseSheet(
                      context,
                      analytics: widget.dependencies.analytics,
                      ads: widget.dependencies.adService,
                      privacyPolicyUrl: widget.dependencies.privacyPolicyUrl,
                    ),
              icon: const Icon(Icons.shield_outlined, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _CategoryBadge(
          key: const Key('ritual_category_badge'),
          label: categoryLabel(l10n, widget.category),
          semanticsLabel: l10n.readingAreaSemantics(
            categoryLabel(l10n, widget.category),
          ),
        ),
        SizedBox(height: compact ? 6 : 10),
        _periodSelector(l10n),
        SizedBox(height: compact ? 14 : 20),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              enabled:
                  !_locked &&
                  !selectedPeriodElapsed &&
                  !_isCooldown &&
                  !_isQuotaExhausted,
              label:
                  '${l10n.reveal}, ${periodLabel(l10n, _period)}, '
                  '${modeLabel(l10n, widget.mode)}',
              child: GestureDetector(
                key: const Key('reveal_button'),
                onTap: _locked || selectedPeriodElapsed
                    ? null
                    : ((_isCooldown || _isQuotaExhausted)
                          ? _notifyCooldownLocked
                          : _reveal),
                child: Opacity(
                  opacity: selectedPeriodElapsed ? 0.45 : 1,
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      final pulse = reduceMotion || selectedPeriodElapsed
                          ? 0.0
                          : _pulseController.value;
                      // When quota is exhausted, breathing is significantly weaker and shallower
                      final ringScale = _locked
                          ? 0.96
                          : _isQuotaExhausted
                          ? 1 + pulse * 0.025
                          : 1 + pulse * 0.08;
                      final coreScale = _locked
                          ? 0.96
                          : _isQuotaExhausted
                          ? 1 + pulse * 0.006
                          : 1 + pulse * 0.02;

                      final isMacro = _period.isMacroHorizon;
                      final auraColor = _isQuotaExhausted
                          ? const Color(0xFFE27C7C)
                                .withValues(alpha: 0.07 + pulse * 0.08)
                          : _isCooldown
                          ? const Color(0xFFE2A84B)
                                .withValues(alpha: 0.16 + pulse * 0.20)
                          : isMacro
                          ? CompassColors.gold.withValues(
                              alpha: 0.22 + pulse * 0.28,
                            )
                          : CompassColors.blueLight.withValues(
                              alpha: 0.2 + pulse * 0.28,
                            );

                      return Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Transform.scale(
                            scale: ringScale,
                            child: Container(
                              width: ringSize,
                              height: ringSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: auraColor,
                                  width: _isQuotaExhausted ? 0.85 : 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: auraColor,
                                    blurRadius: _isQuotaExhausted
                                        ? 10 + pulse * 6
                                        : 22 + pulse * 24,
                                    spreadRadius: _isQuotaExhausted
                                        ? 0.2 + pulse * 0.6
                                        : pulse * 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: coreScale,
                            child: Container(
                              width: buttonSize,
                              height: buttonSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: _isQuotaExhausted
                                    ? const RadialGradient(
                                        colors: [
                                          Color(0xFF2B141C),
                                          Color(0xFF150E16),
                                        ],
                                      )
                                    : _isCooldown
                                    ? const RadialGradient(
                                        colors: [
                                          Color(0xFF231F2A),
                                          Color(0xFF131520),
                                        ],
                                      )
                                    : isMacro
                                    ? const RadialGradient(
                                        colors: [
                                          Color(0xFF433115),
                                          Color(0xFF1D150A),
                                        ],
                                      )
                                    : const RadialGradient(
                                        colors: [
                                          Color(0xFF286DA5),
                                          Color(0xFF153553),
                                        ],
                                      ),
                                border: Border.all(
                                  color: _isQuotaExhausted
                                      ? const Color(
                                          0xFFE27C7C,
                                        ).withValues(alpha: 0.45 + pulse * 0.15)
                                      : _isCooldown
                                      ? const Color(0xFFE2A84B)
                                            .withValues(alpha: 0.85)
                                      : isMacro
                                      ? CompassColors.gold
                                      : CompassColors.blueLight,
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _isQuotaExhausted
                                        ? const Color(0xFFE27C7C).withValues(
                                            alpha: 0.10 + pulse * 0.06,
                                          )
                                        : _isCooldown
                                        ? const Color(0xFFE2A84B)
                                              .withValues(alpha: 0.25)
                                        : isMacro
                                        ? CompassColors.gold.withValues(
                                            alpha: 0.32,
                                          )
                                        : CompassColors.blueLight.withValues(
                                            alpha: 0.3,
                                          ),
                                    blurRadius: _locked
                                        ? 44
                                        : _isQuotaExhausted
                                        ? 14 + pulse * 5
                                        : 26 + pulse * 10,
                                    spreadRadius: _locked
                                        ? 6
                                        : _isQuotaExhausted
                                        ? 0.5 + pulse * 0.5
                                        : 1 + pulse * 2,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Opacity(
                                    opacity: _isQuotaExhausted ? 0.72 : 1.0,
                                    child: ZodiacAvatar(
                                      size: compact ? 46 : 54,
                                      sign: widget.profile.zodiacSign,
                                      isVip: widget.dependencies.plusActive,
                                    ),
                                  ),
                                  SizedBox(height: compact ? 6 : 8),
                                  Text(
                                    _locked
                                        ? l10n.aligning
                                        : selectedPeriodElapsed
                                        ? l10n.periodPassedShort
                                        : l10n.reveal,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: compact ? 11.5 : 12.5,
                                      letterSpacing: trackingFor(context, 1.8),
                                      fontWeight: FontWeight.w700,
                                      color: _isQuotaExhausted
                                          ? const Color(0xFFF5BDBD)
                                          : _isCooldown
                                          ? const Color(0xFFF3E0A2)
                                          : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  _quotaBadge(
                                    accentColor: _isQuotaExhausted
                                        ? const Color(0xFFE27C7C)
                                        : _isCooldown
                                        ? const Color(0xFFE2A84B)
                                        : CompassColors.blueLight,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_showHandTut)
                            Positioned(
                              left:
                                  ringSize * 0.5 +
                                  buttonSize * 0.24 -
                                  _RevealHandTut.tapAnchor.dx,
                              top:
                                  ringSize * 0.5 +
                                  buttonSize * 0.30 -
                                  _RevealHandTut.tapAnchor.dy,
                              child: IgnorePointer(
                                child: ExcludeSemantics(
                                  child: _RevealHandTut(
                                    key: const Key('ritual_reveal_hand_tut'),
                                    animation: _handTutController,
                                    reduceMotion: reduceMotion,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            SizedBox(height: compact ? 14 : 18),
            Text(
              _locked
                  ? l10n.ritualLocked
                  : selectedPeriodElapsed
                  ? l10n.periodHasPassed(periodLabel(l10n, _period))
                  // Plus has no cooldown, but its six daily credits are real.
                  : _isQuotaExhausted
                  ? l10n.dailyQuotaExhaustedTitle
                  : (!energySnapshot.canSkipCooldown && _isCooldown)
                  ? l10n.energyCooldownTitle(_countdownString)
                  : l10n.tapWhenReady,
              key: const Key('ritual_ready_title'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize:
                    (_isQuotaExhausted ||
                        (!energySnapshot.canSkipCooldown && _isCooldown))
                    ? 15.5
                    : null,
                color: _isQuotaExhausted
                    ? const Color(0xFFE27C7C)
                    : (!energySnapshot.canSkipCooldown && _isCooldown)
                    ? const Color(0xFFF3E0A2)
                    : null,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              _offersRewardedCredit(energySnapshot)
                  ? l10n.watchAdPrompt
                  : l10n.keepChoiceInMind,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 12.5),
            ),
            if (_offersRewardedCredit(energySnapshot)) ...[
              SizedBox(height: compact ? 10 : 12),
              WatchAdButton(
                key: const Key('ritual_watch_ad_button'),
                onTap: _watchAdAndUnlock,
              ),
            ],
            if (widget.dependencies.plusEnabled &&
                !energySnapshot.isPlusActive) ...[
              SizedBox(height: compact ? 10 : 14),
              AnalysisEnergyPlusCard(
                key: const Key('ritual_energy_plus_card'),
                snapshot: energySnapshot,
                locale: widget.dependencies.localeController.locale,
                onTapPlus: _openPlusSheet,
                showPlusUpsell: widget.dependencies.plusEnabled,
              ),
            ],
            SizedBox(height: compact ? 8 : 10),
            Text(
              l10n.ritualSafety,
              key: const Key('ritual_responsible_use_note'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: CompassColors.secondary,
                fontSize: 11,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Free readers in cooldown or out of credits, and Plus VIP owners who spent
  /// all six, may opt in to a rewarded ad for a bonus credit when ads are
  /// enabled. Lite is strictly capped at 3 ad-free turns/day (upgrade to Plus
  /// for 6).
  bool _offersRewardedCredit(ReadingEnergySnapshot snapshot) =>
      widget.dependencies.adsEnabled &&
      !snapshot.isLiteActive &&
      (_isQuotaExhausted || (!snapshot.canSkipCooldown && _isCooldown));

  ReadingEnergySnapshot _currentEnergySnapshot() {
    return ReadingEnergySnapshot.fromQuota(
      quota: widget.dependencies.quotaManager,
      nowLocal: widget.dependencies.nowLocal(),
      isCooldownOverride: widget.dependencies.skipCooldownActive
          ? false
          : _isCooldown,
      isQuotaExhaustedOverride: _isQuotaExhausted,
      isPlusActiveOverride: widget.dependencies.plusActive,
      accessTierOverride: widget.dependencies.accessTier,
    );
  }

  Future<void> _openPlusSheet({
    PaywallTrigger trigger = PaywallTrigger.general,
  }) async {
    if (!widget.dependencies.plusEnabled) return;
    final snapshot = _currentEnergySnapshot();
    if (snapshot.isPlusActive) {
      await showAstraCueVipStatusSheet(
        context,
        locale: widget.dependencies.localeController.locale,
        snapshot: snapshot,
      );
    } else {
      await showAstraCuePlusSheet(
        context,
        locale: widget.dependencies.localeController.locale,
        snapshot: snapshot,
        snapshotResolver: _currentEnergySnapshot,
        plus: widget.dependencies.plus,
        trigger: trigger,
      );
    }
  }

  /// 2-row period selector:
  /// - Row 1: Intraday periods (`NOW`, `Morning`, `Midday`, `Afternoon`,
  ///   `Evening`). Elapsed periods are muted grey without a "· Passed" suffix.
  /// - Row 2: Long-term macro horizons (`Week`, `Month`, `Quarter`, `Year`)
  ///   gated strictly by paid tier (`LITE` / `PLUS`), never by rewarded ads.
  Widget _periodSelector(AppLocalizations l10n) {
    return Column(
      children: [
        Text(
          l10n.periodQuestion,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: CompassColors.secondary,
            letterSpacing: trackingFor(context, 0.7),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          key: const Key('ritual_period_selector'),
          alignment: WrapAlignment.center,
          spacing: 7,
          runSpacing: 2,
          children: TimePeriod.intradayValues.map((period) {
            final availability = _availability(period);
            final elapsed = !availability.selectable;
            final selected = period == _period;
            final label = periodLabel(l10n, period);
            // Elapsed intraday periods simply mute to grey without appending
            // "· Passed" / "· Đã qua", keeping chips compact across all 8 locales.
            final suffix = switch (availability.status) {
              PeriodStatus.available ||
              PeriodStatus.tooLittleTime ||
              PeriodStatus.passed => null,
              PeriodStatus.unknownTimezone =>
                _zoneLookup == _ZoneLookup.resolving
                    ? l10n.periodCheckingTimezone
                    : l10n.periodTimezoneUnknown,
            };
            final locked = _isPeriodLocked(period) && !elapsed;
            final chipText = Text(
              suffix == null ? label : '$label · $suffix',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: elapsed
                    ? CompassColors.muted.withValues(alpha: 0.62)
                    : locked
                    ? CompassColors.muted
                    : selected
                    ? Colors.white
                    : CompassColors.secondary,
              ),
            );
            final chip = Theme(
              data: Theme.of(context).copyWith(
                splashFactory: locked ? NoSplash.splashFactory : null,
                splashColor: locked ? Colors.transparent : null,
                highlightColor: locked ? Colors.transparent : null,
              ),
              child: ChoiceChip(
                key: Key('ritual_period_${period.name}'),
                label: chipText,
                selected: selected,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: elapsed || _locked
                    ? null
                    : (_) {
                        if (locked) {
                          _unlockPeriodWithAd(period);
                          return;
                        }
                        if (!_availability(period).selectable) {
                          setState(() {});
                          return;
                        }
                        setState(() => _period = period);
                      },
                backgroundColor: Colors.white.withValues(alpha: 0.04),
                disabledColor: Colors.white.withValues(alpha: 0.025),
                selectedColor: const Color(0xFF244C78),
                side: BorderSide(
                  color: elapsed
                      ? CompassColors.line.withValues(alpha: 0.35)
                      : selected
                      ? CompassColors.blueLight
                      : CompassColors.line,
                ),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              ),
            );

            return AdLockOptionWrapper(
              locked: locked,
              compact: true,
              badgeTop: -2.0,
              badgeRight: -1.0,
              trigger: _periodTrigger(period),
              child: chip,
            );
          }).toList(),
        ),
        if (widget.dependencies.plusEnabled) ...[
          const SizedBox(height: 8),
          _macroHorizonRow(l10n),
        ],
        if (_zoneLookup == _ZoneLookup.failed) _zoneRetry(l10n),
      ],
    );
  }

  Widget _macroHorizonRow(AppLocalizations l10n) {
    return Column(
      key: const Key('ritual_macro_period_selector'),
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      CompassColors.gold.withValues(alpha: 0.0),
                      CompassColors.gold.withValues(alpha: 0.40),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '✦ ${l10n.periodLongTermLabel}',
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: trackingFor(context, 1.1),
                  color: CompassColors.gold.withValues(alpha: 0.90),
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      CompassColors.gold.withValues(alpha: 0.40),
                      CompassColors.gold.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            for (var i = 0; i < TimePeriod.macroValues.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(child: _macroChip(l10n, TimePeriod.macroValues[i])),
            ],
          ],
        ),
      ],
    );
  }

  Widget _macroChip(AppLocalizations l10n, TimePeriod period) {
    final tierLocked = _isMacroTierLocked(period);
    final selected = _period == period;
    final isLiteHorizon =
        period == TimePeriod.week || period == TimePeriod.month;
    final label = periodLabel(l10n, period);

    final borderColor = selected
        ? (isLiteHorizon ? CompassColors.blueLight : CompassColors.gold)
        : tierLocked
        ? (isLiteHorizon
              ? CompassColors.blueLight.withValues(alpha: 0.40)
              : CompassColors.gold.withValues(alpha: 0.45))
        : CompassColors.line;

    final bgColor = selected
        ? (isLiteHorizon ? const Color(0xFF1A3E66) : const Color(0xFF3A2A10))
        : tierLocked
        ? (isLiteHorizon
              ? const Color(0xFF121F36).withValues(alpha: 0.9)
              : const Color(0xFF221A0E).withValues(alpha: 0.85))
        : Colors.white.withValues(alpha: 0.05);

    final textColor = selected
        ? Colors.white
        : tierLocked
        ? (isLiteHorizon
              ? const Color(0xFFC4E1FA)
              : const Color(0xFFF3DDA2))
        : CompassColors.text;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('ritual_period_${period.name}'),
            onTap: _locked
                ? null
                : () {
                    if (tierLocked) {
                      _openMacroPaywall(period);
                      return;
                    }
                    setState(() => _period = period);
                  },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: borderColor,
                  width: selected ? 1.35 : 0.95,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: (isLiteHorizon
                                  ? CompassColors.blueLight
                                  : CompassColors.gold)
                              .withValues(alpha: 0.25),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (tierLocked)
          Positioned(
            top: -6.5,
            right: 4,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                decoration: BoxDecoration(
                  color: isLiteHorizon
                      ? const Color(0xFF173558)
                      : const Color(0xFF3A280E),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isLiteHorizon
                        ? CompassColors.blueLight.withValues(alpha: 0.85)
                        : CompassColors.gold.withValues(alpha: 0.90),
                    width: 0.75,
                  ),
                ),
                child: Text(
                  isLiteHorizon ? 'LITE' : '✦ PLUS',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                    color: isLiteHorizon
                        ? const Color(0xFFBEE3FF)
                        : const Color(0xFFFFE8A3),
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Says why the named periods are unavailable, and offers to look again.
  ///
  /// Without this the chips would simply be dead, which reads as a bug. The
  /// reading itself is not blocked: NOW is still there, and still correct,
  /// because it needs no clock but the tap's own.
  Widget _zoneRetry(AppLocalizations l10n) {
    return Padding(
      key: const Key('ritual_timezone_retry'),
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Text(
            l10n.timezoneUnavailableNotice,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: CompassColors.muted),
          ),
          TextButton(
            key: const Key('ritual_timezone_retry_button'),
            onPressed: _locked ? null : _resolveTimezone,
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
    );
  }
}

/// How far the screen has got in reading the reader's own time zone.
enum _ZoneLookup { resolving, resolved, failed }

/// Compact, calm badge naming the area the reading concerns.
class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({
    super.key,
    required this.label,
    required this.semanticsLabel,
  });

  final String label;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: CompassColors.line),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: CompassColors.blueLight,
            letterSpacing: trackingFor(context, 0.9),
          ),
        ),
      ),
    );
  }
}

/// First-time animated Ghost Filigree Celestial Hand & luminous `✦` beacon
/// (`Phương án T2`) anchored cleanly inside the lower-right quadrant of the
/// Reveal core orb, with mathematically locked forward kinematics (`0.0 px`
/// fingertip-to-ripple offset at tap impact).
class _RevealHandTut extends StatelessWidget {
  const _RevealHandTut({
    super.key,
    required this.animation,
    required this.reduceMotion,
  });

  static const Size canvasSize = Size(72, 92);
  static const Offset tapAnchor = Offset(32, 32);

  final Animation<double> animation;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: canvasSize.width,
      height: canvasSize.height,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = reduceMotion ? 0.38 : animation.value;
          return CustomPaint(painter: _RevealHandTutPainter(progress: t));
        },
      ),
    );
  }
}

class _RevealHandTutPainter extends CustomPainter {
  const _RevealHandTutPainter({required this.progress});

  final double progress;

  static const Offset _tapCenter = _RevealHandTut.tapAnchor;
  // Index fingertip pad center in the local 38x46 slim celestial hand box.
  static const Offset _fingertipLocal = Offset(15.5, 4.5);
  static const double _baseHandScale = 1.18;
  static const double _rippleScale = 1.09;
  static const double _starScale = 1.12;
  static const double _hoverScale = 1.15;

  static final Path _handPath = _buildSlimHandPath();

  static Path _buildSlimHandPath() {
    return Path()
      ..moveTo(13.2, 5.2)
      ..cubicTo(13.2, 3.6, 14.2, 2.5, 15.5, 2.5)
      ..cubicTo(16.8, 2.5, 17.8, 3.6, 17.8, 5.2)
      ..lineTo(17.8, 17.5)
      // Graceful middle-finger tuck
      ..cubicTo(18.6, 16.9, 19.8, 16.7, 20.9, 17.1)
      ..cubicTo(22.0, 17.5, 22.8, 18.4, 23.0, 19.5)
      // Ring finger
      ..cubicTo(23.8, 18.9, 25.0, 18.8, 26.0, 19.3)
      ..cubicTo(27.0, 19.8, 27.6, 20.8, 27.7, 21.9)
      // Pinky finger
      ..cubicTo(28.5, 21.6, 29.5, 21.8, 30.2, 22.5)
      ..cubicTo(30.9, 23.2, 31.1, 24.2, 31.0, 25.6)
      ..lineTo(30.6, 30.8)
      ..cubicTo(30.2, 36.2, 26.2, 40.5, 20.5, 40.5)
      ..lineTo(17.2, 40.5)
      ..cubicTo(13.5, 40.5, 10.6, 38.4, 8.9, 35.1)
      ..lineTo(5.4, 28.4)
      ..cubicTo(4.6, 26.8, 5.2, 24.9, 6.7, 24.2)
      ..cubicTo(8.0, 23.6, 9.6, 24.1, 10.5, 25.4)
      ..lineTo(13.2, 29.0)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);

    // Subtle tap impact weight (peaks smoothly at t = 0.38).
    final impactWeight = t <= 0.38
        ? (t / 0.38)
        : (1.0 - ((t - 0.38) / 0.62)).clamp(0.0, 1.0);

    // 1. Soft radial celestial touch aura centered strictly at _tapCenter.
    const haloRadius = 16.0 * _rippleScale;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE8A3).withValues(alpha: 0.44 * impactWeight),
          CompassColors.blueLight.withValues(alpha: 0.24 * impactWeight),
          CompassColors.blueLight.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: _tapCenter, radius: haloRadius));
    canvas.drawCircle(_tapCenter, haloRadius, haloPaint);

    // 2. Twin expanding astral ripples (`blueLight` then `gold`) around _tapCenter.
    _drawRipple(
      canvas,
      t,
      start: 0.36,
      end: 0.92,
      color: CompassColors.blueLight,
      strokeWidth: 1.4,
    );
    _drawRipple(
      canvas,
      t,
      start: 0.46,
      end: 1.00,
      color: CompassColors.gold,
      strokeWidth: 1.2,
    );

    // 3. Luminous 4-point star beacon pulsing at the exact touch point.
    _drawFourPointStar(
      canvas,
      _tapCenter,
      (3.2 + impactWeight * 3.8) * _starScale,
      const Color(0xFFFFF5D6).withValues(alpha: 0.35 + impactWeight * 0.65),
    );

    // 4. Hand press motion: smooth descent diagonally onto _tapCenter.
    final double press;
    if (t <= 0.38) {
      press = Curves.easeInOut.transform(t / 0.38);
    } else if (t <= 0.58) {
      press = 1.0 - Curves.easeInOut.transform((t - 0.38) / 0.20);
    } else {
      press = 0.0;
    }

    // Forward kinematics pinned on _fingertipLocal so at press == 1.0
    // (hover = 0,0), the index fingertip meets _tapCenter with 0.0 px error.
    final hoverX = 5.5 * (1.0 - press) * _hoverScale;
    final hoverY = 6.5 * (1.0 - press) * _hoverScale;
    final handScale = _baseHandScale * (1.0 - 0.04 * press);
    final angleRad = (-8.0 + 4.0 * press) * math.pi / 180.0;

    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = const Color.fromRGBO(255, 255, 255, 0.92),
    );
    canvas.translate(_tapCenter.dx + hoverX, _tapCenter.dy + hoverY);
    canvas.rotate(angleRad);
    canvas.scale(handScale, handScale);
    canvas.translate(-_fingertipLocal.dx, -_fingertipLocal.dy);

    // Soft midnight drop shadow beneath the ghost hand.
    canvas.save();
    canvas.translate(0, 2.5);
    canvas.drawPath(
      _handPath,
      Paint()
        ..color = const Color(0xFF040812).withValues(alpha: 0.58)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6),
    );
    canvas.restore();

    // Luminous frosted midnight glass body gradient.
    final handBounds = _handPath.getBounds();
    canvas.drawPath(
      _handPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2A446E).withValues(alpha: 0.94),
            const Color(0xFF14223E).withValues(alpha: 0.86),
          ],
        ).createShader(handBounds),
    );

    // Crisp champagne-gold metallic outline (`T2` ghost filigree).
    canvas.drawPath(
      _handPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF8DF),
            Color(0xFFE4C47A),
            Color(0xFFB89242),
          ],
          stops: [0.0, 0.55, 1.0],
        ).createShader(handBounds)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Subtle filigree palm sheen line.
    canvas.drawLine(
      const Offset(15.5, 22.0),
      const Offset(15.5, 29.0),
      Paint()
        ..color = const Color(0xFFFFE8A3).withValues(alpha: 0.40)
        ..strokeWidth = 0.95
        ..strokeCap = StrokeCap.round,
    );

    // Delicate 4-point starlight pinpoint at the fingertip pad.
    _drawFourPointStar(
      canvas,
      const Offset(15.5, 5.2),
      2.4,
      const Color(0xFF8FD4F8).withValues(alpha: 0.90),
    );

    canvas.restore();
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawRipple(
    Canvas canvas,
    double t, {
    required double start,
    required double end,
    required Color color,
    required double strokeWidth,
  }) {
    if (t < start || t > end) return;
    final local = ((t - start) / (end - start)).clamp(0.0, 1.0);
    final eased = Curves.easeOut.transform(local);
    final radius = (4.0 + eased * 22.0) * _rippleScale;
    final alpha = (1.0 - eased) * 0.88;
    canvas.drawCircle(
      _tapCenter,
      radius,
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant _RevealHandTutPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
