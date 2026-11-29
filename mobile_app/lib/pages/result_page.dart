import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/action_guidance.dart';
import '../analytics/analytics_event.dart';
import '../analytics/reading_analytics_attempt.dart';
import '../analytics/reward_analytics_attempt.dart';
import '../data/history_entry.dart';
import '../data/models/models.dart' as engine;
import '../l10n/app_localizations.dart';
import '../localized_presentation.dart';
import '../models.dart';
import '../reading_dependencies.dart';
import '../reading_mapping.dart';
import '../services/ad_runtime.dart';
import '../result_palette.dart';
import '../theme.dart';
import '../widgets/astracue_plus_ui.dart';
import '../widgets/celestial_ui.dart';
import '../widgets/responsible_use_sheet.dart';
import 'history_page.dart';

/// Renders a real engine reading. Nothing here invents a direction: every
/// status the contract defines gets its own explicit presentation.
///
/// Every reading reaching this page is saved to history exactly once, per
/// the UX spec's "auto-saved" behavior — there is no separate save action to
/// forget to wire up.
class ResultPage extends StatefulWidget {
  const ResultPage({
    super.key,
    required this.reading,
    required this.dependencies,
    this.autoSave = true,
    this.closesToCurrentReading = false,
    this.analyticsAttempt,
    this.protectFirstDailyFlow = false,
    this.billableResult = false,
  });

  /// Names the route holding the reading the app just calculated.
  ///
  /// A saved reading opened from History sits two routes above it — History,
  /// then the snapshot — so leaving the snapshot has to skip the page in
  /// between rather than reveal it. Naming the route is what makes that one
  /// action instead of two.
  static const String currentReadingRouteName = 'result/current';

  final engine.ReadingResponse reading;
  final ReadingDependencies dependencies;

  /// False when reopening an immutable snapshot from History.
  final bool autoSave;
  final bool protectFirstDailyFlow;
  final bool billableResult;
  final ReadingAnalyticsAttempt? analyticsAttempt;

  /// Whether leaving this page should go back to the reading the app just
  /// calculated rather than to the page that pushed it.
  ///
  /// Only true for a snapshot opened from a History that was itself opened
  /// from that reading. Reached from Home instead, there is no such route to
  /// return to and leaving means going back to History as before.
  final bool closesToCurrentReading;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  engine.ReadingResponse get reading => widget.reading;

  /// Top floating notice matching RitualPage/HomePage so repeated taps never
  /// queue SnackBars.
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

  Widget _noticeOverlay() {
    final message = _notice;
    if (message == null) return const SizedBox.shrink();
    return CelestialFloatingNotice(
      message: message,
      opacity: _noticeFade,
      position: _noticeSlide,
      noticeKey: const Key('result_ad_notice'),
      iconKey: const Key('result_notice_hourglass_icon'),
    );
  }

  /// The reader's current local day, watched rather than read once at build:
  /// a Result left open past midnight stops being "today", and its unread
  /// mark has to go with it.
  late String _today;
  Timer? _dayChangeTimer;
  Timer? _cooldownTimer;
  bool _saving = false;
  bool _saved = false;
  bool _saveFailed = false;
  bool _sharing = false;

  /// Null while the device allowance is being read: blurred, no button yet.
  bool? _guidanceLocked;
  bool _rewardBusy = false;

  DecisionMode get _mode => fromEngineMode(reading.mode);
  TimePeriod get _period => fromEnginePeriod(reading.period);

  /// Label/percentage pairs from the response, winner first.
  ///
  /// The label is translated from the side of the pair the engine named, not
  /// from the English word it sent, so a reading reopened from History after a
  /// language switch still shows the same side. The number is unchanged: only
  /// its decimal separator follows the language.
  List<({String label, String percent})> _splits(AppLocalizations l10n) {
    final values = reading.percentages?.values;
    if (values == null) return const [];
    final localeName = intlLocaleOf(context);
    // One decimal, formatted once here: the two sides are integer tenths in
    // the DTO, so they always read as adding to 100.0.
    final entries = values.entries
        .map(
          (entry) => (
            label: localizedChoice(l10n, _mode, entry.key),
            percent: formatScore(localeName, entry.value),
            isWinner: entry.key == (reading.winner ?? _englishFirst),
          ),
        )
        .toList();
    return [
      for (final entry in entries)
        if (entry.isWinner) (label: entry.label, percent: entry.percent),
      for (final entry in entries)
        if (!entry.isWinner) (label: entry.label, percent: entry.percent),
    ];
  }

  /// The engine's own word for the first side of this mode's pair. Never
  /// shown — only matched against, when a response omits `winner`.
  String get _englishFirst => englishChoiceLabels[_mode]!.first;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.dependencies.quotaManager.addListener(_onQuotaChanged);
    widget.dependencies.plus?.addListener(_onPlusChanged);
    final local = widget.dependencies.nowLocal();
    _today = '${local.year}-${local.month}-${local.day}';
    _scheduleDayChange();
    _scheduleCooldownTick();
    _resolveGuidanceLock();
    if (widget.autoSave) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.analyticsAttempt?.completed();
          if (widget.billableResult) {
            unawaited(
              widget.dependencies.adService.markReadingViewed(
                widget.dependencies.nowLocal(),
              ),
            );
          }
        }
      });
      _saving = true;
      unawaited(_saveToHistory());
    } else {
      _saved = true;
    }
  }

  @override
  void dispose() {
    _dayChangeTimer?.cancel();
    _cooldownTimer?.cancel();
    _noticeTimer?.cancel();
    _noticeAnimation.dispose();
    widget.dependencies.quotaManager.removeListener(_onQuotaChanged);
    widget.dependencies.plus?.removeListener(_onPlusChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onQuotaChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshIfNewDay();
  }

  void _refreshIfNewDay() {
    final local = widget.dependencies.nowLocal();
    final day = '${local.year}-${local.month}-${local.day}';
    if (day != _today) setState(() => _today = day);
    _scheduleDayChange();
  }

  void _scheduleDayChange() {
    _dayChangeTimer?.cancel();
    final local = widget.dependencies.nowLocal();
    final next = DateTime(local.year, local.month, local.day + 1);
    final remaining = next.difference(local);
    _dayChangeTimer = Timer(
      remaining > Duration.zero ? remaining : const Duration(seconds: 1),
      () {
        if (mounted) _refreshIfNewDay();
      },
    );
  }

  void _scheduleCooldownTick() {
    _cooldownTimer?.cancel();
    var previous = _currentEnergySnapshot();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final snap = _currentEnergySnapshot();
      // Repaint the final transition too: the fresh snapshot is already
      // ready, but the screen can still be displaying the previous countdown.
      // Counts also cover a quota change followed by expiry before this tick.
      if (snap.isCoolingDown ||
          snap.isDailyFreeExhausted ||
          previous.isCoolingDown ||
          previous.isDailyFreeExhausted ||
          snap.remainingFreeTurns != previous.remainingFreeTurns ||
          snap.bonusTurns != previous.bonusTurns) {
        setState(() {});
      }
      previous = snap;
    });
  }

  /// `readingKey` leaves the mode out: every mode read in one time segment
  /// shares it. Guidance differs per mode, so the lock must not.
  String get _guidanceKey => '$_historyId|${reading.mode.toJson()}';

  bool get _showsGuidance =>
      reading.status == engine.ReadingStatus.ready ||
      reading.status == engine.ReadingStatus.balanced;

  /// A new billable reading spends the device allowance; a saved snapshot
  /// only looks its state up. Storage failure leaves guidance readable.
  Future<void> _resolveGuidanceLock() async {
    final locks = widget.dependencies.guidanceLocks;
    if (!widget.dependencies.adsEnabled || locks == null || !_showsGuidance) {
      _guidanceLocked = false;
      return;
    }
    bool locked;
    try {
      locked = widget.autoSave && widget.billableResult
          ? await locks.admit(_guidanceKey)
          : await locks.isLocked(_guidanceKey);
      // Lite & Plus bypass the ad gate; the reading stays open after revocation.
      if (locked && widget.dependencies.adFreeActive) {
        await locks.unlock(_guidanceKey);
        locked = false;
      }
    } catch (_) {
      locked = false;
    }
    if (mounted) setState(() => _guidanceLocked = locked);
  }

  void _onPlusChanged() {
    if (!mounted) return;
    if (widget.dependencies.adFreeActive && _guidanceLocked == true) {
      unawaited(_resolveGuidanceLock());
    }
    setState(() {});
  }

  /// Opens this reading's guidance only on the SDK's earned callback, and
  /// only once the choice is saved. Grants no reading credit.
  Future<void> _watchAdForGuidance() async {
    final locks = widget.dependencies.guidanceLocks;
    if (locks == null || _rewardBusy) return;
    _rewardBusy = true;
    final reward = RewardAnalyticsAttempt(
      analytics: widget.dependencies.analytics,
      mode: reading.mode,
      category: reading.category,
      period: reading.period,
      language: widget.dependencies.localeController.locale,
      placement: RewardPlacement.guidance,
      grantSource: RewardGrantSource.sdk,
    );
    AdOutcome outcome;
    try {
      outcome = await widget.dependencies.adService.showRewarded(
        placement: 'guidance',
        onEarnedReward: () async {
          await locks.unlock(_guidanceKey);
          reward.granted();
        },
      );
    } finally {
      _rewardBusy = false;
    }
    if (!mounted) return;
    if (outcome == AdOutcome.rewarded) {
      setState(() => _guidanceLocked = false);
      return;
    }
    final notice = rewardOutcomeNotice(AppLocalizations.of(context), outcome);
    if (notice != null) {
      _showNotice(notice);
    }
  }

  ReadingEnergySnapshot _currentEnergySnapshot() {
    return ReadingEnergySnapshot.fromQuota(
      quota: widget.dependencies.quotaManager,
      nowLocal: widget.dependencies.nowLocal(),
      isPlusActiveOverride: widget.dependencies.plusActive,
      accessTierOverride: widget.dependencies.accessTier,
    );
  }

  Future<void> _openPlusSheet() async {
    if (!widget.dependencies.plusEnabled) return;
    final snapshot = _currentEnergySnapshot();
    if (snapshot.isPlusActive) {
      await showAstraCueVipStatusSheet(
        context,
        locale: widget.dependencies.localeController.locale,
        snapshot: snapshot,
        plus: widget.dependencies.plus,
      );
    } else {
      await showAstraCuePlusSheet(
        context,
        locale: widget.dependencies.localeController.locale,
        snapshot: snapshot,
        snapshotResolver: _currentEnergySnapshot,
        plus: widget.dependencies.plus,
      );
    }
  }

  /// A reading's own `readingKey` varies by profile, time segment, period
  /// and category (see `eb88f48`) but NOT by mode, so two modes read in one
  /// segment share it. Some statuses (e.g. `period_elapsed`) omit it, so
  /// those fall back to a key built from the same fields plus the reveal
  /// instant.
  String get _historyId =>
      reading.readingKey ??
      '${reading.context.instantUtc}_${reading.mode.toJson()}_'
          '${reading.period.toJson()}_${reading.category.toJson()}';

  Future<void> _saveToHistory() async {
    if (!_saving)
      setState(() {
        _saving = true;
        _saveFailed = false;
      });
    try {
      await widget.dependencies.historyRepository.save(
        HistoryEntry(
          id: _historyId,
          reading: reading,
          savedAtUtc: DateTime.parse(reading.context.instantUtc),
        ),
      );
      if (mounted)
        setState(() {
          _saving = false;
          _saved = true;
          _saveFailed = false;
        });
    } catch (_) {
      if (mounted)
        setState(() {
          _saving = false;
          _saved = false;
          _saveFailed = true;
        });
    }
  }

  Future<void> _shareReading() async {
    if (_sharing) return;
    _sharing = true;
    widget.dependencies.analytics.record(
      AnalyticsEvent.shareRequested(fromHistory: !widget.autoSave),
    );
    final l10n = AppLocalizations.of(context);
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareTextForReading(l10n, intlLocaleOf(context), reading),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.shareUnavailable)));
      }
    } finally {
      _sharing = false;
    }
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryPage(
          dependencies: widget.dependencies,
          // This page is the current reading, so a snapshot opened from the
          // History about to be pushed has somewhere to come back to.
          openedFromCurrentReading: true,
          protectFirstDailyFlow: widget.protectFirstDailyFlow,
        ),
      ),
    );
  }

  /// Leaves this page the way its close control and the system Back button
  /// should: in one action.
  void _close() {
    if (widget.closesToCurrentReading) {
      Navigator.of(context)
          .popUntil(ModalRoute.withName(ResultPage.currentReadingRouteName));
      return;
    }
    Navigator.of(context).pop();
  }

  /// Back to where a new reading is started.
  ///
  /// Always returns directly to Home so the reader can choose a new decision,
  /// while the Back / Close buttons continue to return to History when opened
  /// from History.
  void _tryAnotherDirection() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final splits = _splits(l10n);
    final category = categoryLabel(l10n, reading.category);
    final palette = resultPaletteFor(
      mode: _mode,
      status: reading.status,
      winner: reading.winner,
    );
    return PopScope(
      // The system Back gesture has to agree with the close control: from a
      // saved snapshot both mean "back to the reading I was looking at", and
      // letting Back fall through would reveal History on the way and need a
      // second press. `canPop` stays true everywhere else, so nothing is
      // trapped — this only redirects a pop that was going to happen anyway.
      canPop: !widget.closesToCurrentReading,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _close();
      },
      child: CelestialScaffold(
        topColor: palette.top,
        bottomColor: palette.bottom,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('result_close'),
                    onPressed: _close,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Text(
                      modeLabel(l10n, _mode),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: CompassColors.gold,
                        letterSpacing: trackingFor(context, 1.7),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('result_share'),
                    tooltip: l10n.shareTooltip,
                    onPressed:
                        reading.status == engine.ReadingStatus.ready ||
                            reading.status == engine.ReadingStatus.balanced
                        ? _shareReading
                        : null,
                    icon: const Icon(Icons.ios_share_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Sourced from the response, so a server that evaluated a
              // different legal category is shown truthfully.
              Semantics(
                label: l10n.readingAreaSemantics(category),
                child: Container(
                  key: const Key('result_category_badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _period.isMacroHorizon
                        ? CompassColors.gold.withValues(alpha: 0.14)
                        : Colors.white.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: _period.isMacroHorizon
                          ? CompassColors.gold.withValues(alpha: 0.65)
                          : Colors.white24,
                    ),
                  ),
                  child: Text(
                    _period.isMacroHorizon
                        ? '✦ $category · ${periodLabel(l10n, _period)}'
                        : category,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _period.isMacroHorizon
                          ? const Color(0xFFFFE8A3)
                          : Colors.white,
                      letterSpacing: trackingFor(context, 0.9),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              switch (reading.status) {
                engine.ReadingStatus.ready => _Direction(
                  winnerLabel: splits.isEmpty
                      ? ''
                      : localizedChoice(
                          l10n,
                          _mode,
                          reading.winner ?? _englishFirst,
                        ),
                  splits: splits,
                  accent: palette.accent,
                ),
                engine.ReadingStatus.balanced => _Balanced(splits: splits),
                engine.ReadingStatus.insufficientData => _Explanation(
                  key: const Key('result_insufficient_data'),
                  headline: l10n.insufficientHeading,
                  body: l10n.insufficientBody,
                ),
                // The heading and body are complete sentences that do not name
                // the period: dropping a translated chip label into a sentence
                // frame is ungrammatical in several of these languages, and the
                // period is already on the badge above.
                engine.ReadingStatus.periodElapsed => _Explanation(
                  key: const Key('result_period_elapsed'),
                  headline: l10n.periodElapsedHeading,
                  body: l10n.periodElapsedBody,
                ),
              },
              const SizedBox(height: 24),
              if (reading.status == engine.ReadingStatus.ready ||
                  reading.status == engine.ReadingStatus.balanced) ...() {
                final resolvedGuidance = resolveActionGuidance(
                  locale: widget.dependencies.localeController.locale,
                  reading: reading,
                );
                return <Widget>[
                  _CosmicContextCard(guidance: resolvedGuidance),
                  const SizedBox(height: 14),
                  _ActionGuidanceCard(
                    guidance: resolvedGuidance,
                    blurred: _currentEnergySnapshot().isAdFree
                        ? false
                        : (_guidanceLocked != false),
                    onWatchAd: _currentEnergySnapshot().isAdFree
                        ? null
                        : (_guidanceLocked == true
                              ? _watchAdForGuidance
                              : null),
                  ),
                  if (_period.isMacroHorizon &&
                      resolvedGuidance.conclusion != null &&
                      resolvedGuidance.conclusion!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _MacroConclusionCard(
                      title: resolvedGuidance.conclusionTitle ?? '',
                      conclusion: resolvedGuidance.conclusion!,
                    ),
                  ],
                  if (_period != TimePeriod.now &&
                      reading.luckyWindows.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _LuckyWindows(reading: reading, period: _period),
                  ],
                ];
              }(),
              if (!_currentEnergySnapshot().isPlusActive) ...[
                const SizedBox(height: 18),
                AnalysisEnergyPlusCard(
                  key: const Key('result_energy_plus_card'),
                  snapshot: _currentEnergySnapshot(),
                  locale: widget.dependencies.localeController.locale,
                  isPostReadingResult: true,
                  showPlusUpsell: widget.dependencies.plusEnabled,
                  onTapPlus: _openPlusSheet,
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('result_try_another'),
                onPressed: _tryAnotherDirection,
                icon: const Icon(Icons.explore_rounded),
                label: Text(l10n.tryAnotherDirection),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('result_history_action'),
                // Back to History is deliberately still a single pop: it is
                // the one control that is *meant* to reveal the page underneath.
                onPressed: !widget.autoSave
                    ? () => Navigator.of(context).pop()
                    : _saveFailed
                    ? _saveToHistory
                    : _saved
                    ? _openHistory
                    : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: Colors.white30),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: Icon(
                  _saveFailed
                      ? Icons.refresh_rounded
                      : Icons.bookmark_added_rounded,
                ),
                label: Text(
                  !widget.autoSave
                      ? l10n.backToHistory
                      : _saveFailed
                      ? l10n.saveFailedRetry
                      : _saving
                      ? l10n.savingToHistory
                      : l10n.viewHistory,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 18),
              InkWell(
                key: const Key('result_responsible_use_link'),
                onTap: () => showResponsibleUseSheet(
                  context,
                  analytics: widget.dependencies.analytics,
                  ads: widget.dependencies.adService,
                  privacyPolicyUrl: widget.dependencies.privacyPolicyUrl,
                ),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text.rich(
                    TextSpan(
                      text: '${l10n.everydayReflection}\n',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white60,
                        fontSize: 11,
                        height: 1.45,
                      ),
                      children: [
                        TextSpan(
                          text: l10n.responsibleUseLink,
                          style: const TextStyle(
                            color: CompassColors.gold,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
            _noticeOverlay(),
          ],
        ),
      ),
    );
  }
}

/// Share only the result the user chose to disclose, never birth details,
/// location, input snapshots or diagnostics.
///
/// Written in the language the reader is using, from the same keys the screen
/// renders — the engine's English winner token is translated, never pasted.
String shareTextForReading(
  AppLocalizations l10n,
  String localeName,
  engine.ReadingResponse reading,
) {
  final mode = fromEngineMode(reading.mode);
  final winner = reading.winner;
  final percent = winner == null ? null : reading.percentages?[winner];
  final direction = winner == null
      ? l10n.balancedResult
      : percent == null
      ? localizedChoice(l10n, mode, winner)
      : '${localizedChoice(l10n, mode, winner)} · '
            '${formatScore(localeName, percent)}%';
  return '${l10n.appName} · ${categoryLabel(l10n, reading.category)} · '
      '${modeLabel(l10n, mode)}\n'
      '$direction\n'
      '${l10n.shareDisclaimer}';
}

class _Direction extends StatelessWidget {
  const _Direction({
    required this.winnerLabel,
    required this.splits,
    required this.accent,
  });

  /// Already translated by the mode it belongs to.
  final String winnerLabel;
  final List<({String label, String percent})> splits;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final winner = splits.isEmpty ? null : splits.first;
    final counterpart = splits.length < 2 ? null : splits[1];
    return Column(
      key: const Key('result_ready'),
      children: [
        Text(
          l10n.yourDirection,
          key: const Key('result_direction_heading'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Colors.white70,
            letterSpacing: trackingFor(context, 2.4),
          ),
        ),
        const SizedBox(height: 14),
        _WinnerHeadline(
          label: winnerLabel,
          percent: winner?.percent,
          accent: accent,
        ),
        if (counterpart != null) ...[
          const SizedBox(height: 14),
          Text(
            '${counterpart.label}  ${counterpart.percent}%',
            key: const Key('result_counterpart_label'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white70),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          l10n.resultBasis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}

/// The winning choice, and its percentage beneath it.
///
/// They are sized together rather than independently. `HACIA DELANTE` and
/// `VỀ PHÍA TRƯỚC` are three times the length of `YES`, and a shrink-to-fit
/// box on its own would quietly reduce the choice until a fixed-size
/// percentage was the biggest thing on the screen — which inverts what the
/// result is saying. Here the choice takes the largest size that fits in at
/// most two lines, and the percentage is always a third of whatever that
/// turned out to be.
class _WinnerHeadline extends StatelessWidget {
  const _WinnerHeadline({
    required this.label,
    required this.percent,
    required this.accent,
  });

  final String label;
  final String? percent;
  final Color accent;

  /// The English treatment, unchanged: `YES` still renders at 114.
  static const _maxSize = 114.0;

  /// Below this the choice stops being the headline and starts being a
  /// caption, so it will not shrink further.
  static const _minSize = 28.0;

  /// What the percentage is worth relative to the choice. 114 × this is 38,
  /// which is the size the English result has always used.
  static const _percentRatio = 1 / 3;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final displayFamily = Theme.of(context).textTheme.displayLarge?.fontFamily;
    final displayFallback = Theme.of(context)
        .textTheme
        .displayLarge
        ?.fontFamilyFallback;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        var size = _maxSize;
        while (size > _minSize &&
            !_fits(
              label,
              size,
              width,
              scaler,
              direction,
              displayFamily,
              displayFallback,
            )) {
          size -= 2;
        }
        final percentSize = size * _percentRatio;
        return Column(
          children: [
            SizedBox(
              key: const Key('result_winner_box'),
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Text(
                  label,
                  key: const Key('result_winner_label'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: _style(size, displayFamily, displayFallback),
                ),
              ),
            ),
            if (percent != null) ...[
              const SizedBox(height: 8),
              Text(
                '$percent%',
                key: const Key('result_winner_percent'),
                style: Theme.of(context).textTheme.headlineLarge
                    ?.copyWith(color: accent, fontSize: percentSize),
              ),
            ],
          ],
        );
      },
    );
  }

  TextStyle _style(
    double size,
    String? fontFamily,
    List<String>? fontFamilyFallback,
  ) => TextStyle(
    color: accent,
    fontSize: size,
    height: 1,
    fontWeight: FontWeight.w700,
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    letterSpacing: 0,
    shadows: [Shadow(color: accent.withValues(alpha: 0.28), blurRadius: 24)],
  );

  /// Whether [label] lays out inside [width] on a single line.
  bool _fits(
    String label,
    double size,
    double width,
    TextScaler scaler,
    TextDirection direction,
    String? fontFamily,
    List<String>? fontFamilyFallback,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: _style(size, fontFamily, fontFamilyFallback),
      ),
      textAlign: TextAlign.center,
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout(maxWidth: width);
    final fits = !painter.didExceedMaxLines && painter.width <= width;
    painter.dispose();
    return fits;
  }
}

class _Balanced extends StatelessWidget {
  const _Balanced({required this.splits});

  final List<({String label, String percent})> splits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      key: const Key('result_balanced'),
      children: [
        Text(
          l10n.balancedHeading,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Colors.white70,
            letterSpacing: trackingFor(context, 2.4),
          ),
        ),
        const SizedBox(height: 20),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.balancedResult,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayLarge,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 18,
          children: splits
              .map(
                (split) => Text(
                  '${split.label}  ${split.percent}%',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: Colors.white70),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.balancedExplanation,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({super.key, required this.headline, required this.body});

  final String headline;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          headline,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Colors.white70,
            letterSpacing: trackingFor(context, 2.4),
          ),
        ),
        const SizedBox(height: 18),
        const Icon(Icons.blur_on_rounded, size: 58, color: CompassColors.gold),
        const SizedBox(height: 18),
        Text(
          body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Colors.white70, height: 1.5),
        ),
      ],
    );
  }
}

class _CosmicContextCard extends StatelessWidget {
  const _CosmicContextCard({required this.guidance});

  final ActionGuidance guidance;

  @override
  Widget build(BuildContext context) {
    final paragraphs = guidance.headline.split('\n\n');
    return GlassCard(
      key: const Key('result_cosmic_context'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: CompassColors.gold,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  guidance.contextTitle,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CompassColors.gold,
                    letterSpacing: trackingFor(context, 1.2),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < paragraphs.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Text(
              paragraphs[i],
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: CompassColors.text,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionGuidanceCard extends StatelessWidget {
  const _ActionGuidanceCard({
    required this.guidance,
    this.blurred = false,
    this.onWatchAd,
  });

  final ActionGuidance guidance;

  /// The tags stay readable; only their text is blurred.
  final bool blurred;

  /// Shown over the blurred text once the lock is known.
  final VoidCallback? onWatchAd;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.checklist_rounded,
              color: CompassColors.teal,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                guidance.title,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: CompassColors.teal,
                  letterSpacing: trackingFor(context, 1.2),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _GuidanceItem(
          tag: guidance.shouldDoTag,
          tagColor: CompassColors.teal,
          icon: Icons.check_circle_outline_rounded,
          text: guidance.shouldDo,
          blurred: blurred,
        ),
        const SizedBox(height: 10),
        _GuidanceItem(
          tag: guidance.avoidTag,
          tagColor: const Color(0xFFE27C7C),
          icon: Icons.remove_circle_outline_rounded,
          text: guidance.avoid,
          blurred: blurred,
        ),
      ],
    );
    return GlassCard(
      key: const Key('result_action_guidance'),
      // Centred on the whole card, title included, so it reads as the
      // card's middle rather than sitting low between the two rows.
      child: Stack(
        children: [
          content,
          if (onWatchAd != null)
            Positioned.fill(
              child: Center(
                child: WatchAdButton(
                  key: const Key('result_guidance_watch_ad_button'),
                  onTap: onWatchAd!,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GuidanceItem extends StatelessWidget {
  const _GuidanceItem({
    required this.tag,
    required this.tagColor,
    required this.icon,
    required this.text,
    this.blurred = false,
  });

  final String tag;
  final Color tagColor;
  final IconData icon;
  final String text;
  final bool blurred;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, color: tagColor, size: 15),
        ),
        const SizedBox(width: 6),
        Text(
          tag,
          style: TextStyle(
            color: tagColor,
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: ExcludeSemantics(
            excluding: blurred,
            child: ImageFiltered(
              enabled: blurred,
              imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Text(
                text,
                style: const TextStyle(
                  color: CompassColors.secondary,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LuckyWindows extends StatelessWidget {
  const _LuckyWindows({required this.reading, required this.period});

  final engine.ReadingResponse reading;
  final TimePeriod period;

  /// Reads the wall clock the engine already resolved for the user's zone,
  /// then prints it in the reader's own clock convention. The offset is
  /// intentionally ignored rather than re-applied through the device
  /// timezone, which would shift the window.
  static String _clock(String localeName, String localIso) {
    final match = RegExp(r'T(\d{2}):(\d{2})').firstMatch(localIso);
    if (match == null) return '';
    return formatClock(
      localeName,
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
    );
  }

  static DateTime? _localCalendarDate(String localIso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(localIso);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  String _windowRangeText(String localeName, engine.LuckyWindow window) {
    if (!period.isMacroHorizon) {
      return '${_clock(localeName, window.startLocal)} – '
          '${_clock(localeName, window.endLocal)}';
    }
    final start = _localCalendarDate(window.startLocal);
    final end = _localCalendarDate(window.endLocal);
    if (start == null) {
      return '${_clock(localeName, window.startLocal)} – '
          '${_clock(localeName, window.endLocal)}';
    }
    return switch (period) {
      TimePeriod.week => formatWeekdayShortDate(localeName, start),
      TimePeriod.year => formatMonthYear(localeName, start),
      TimePeriod.month || TimePeriod.quarter => end == null ||
              (start.year == end.year &&
                  start.month == end.month &&
                  start.day == end.day)
          ? formatShortDate(localeName, start)
          : '${formatShortDate(localeName, start)} – '
                '${formatShortDate(localeName, end)}',
      _ => '${_clock(localeName, window.startLocal)} – '
          '${_clock(localeName, window.endLocal)}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = intlLocaleOf(context);
    // One complete heading per period. A translated chip label dropped into
    // an English frame ("in Morning") is ungrammatical in several of these
    // languages, so there is no interpolation here at all.
    final heading = luckyTimesHeading(l10n, period);
    return GlassCard(
      key: const Key('result_lucky_windows'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heading != null)
            Text(heading, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          ...() {
            final topWindows = reading.luckyWindows.take(2).toList();
            return [
              for (var i = 0; i < topWindows.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: (period.isMacroHorizon && i == topWindows.length - 1)
                        ? 0
                        : 10,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: CompassColors.gold,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _windowRangeText(localeName, topWindows[i]),
                          ),
                        ),
                        Text(
                          '${formatWholeNumber(localeName, topWindows[i].score.round())}%',
                          style: TextStyle(
                            color: period.isMacroHorizon
                                ? const Color(0xFFFFE8A3)
                                : CompassColors.blueLight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ];
          }(),
          // Caveat applies to intraday hourly slots; omit on macro horizons.
          if (!period.isMacroHorizon)
            Text(
              l10n.luckyTimesCaveat,
              key: const Key('result_lucky_times_caveat'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: CompassColors.muted),
            ),
        ],
      ),
    );
  }
}

/// Executive closing synthesis card rendered exclusively for Macro Horizons
/// (`week`, `month`, `quarter`, `year`), distilling the multi-tradition reading
/// into one cohesive bottom-line takeaway.
class _MacroConclusionCard extends StatelessWidget {
  const _MacroConclusionCard({
    required this.title,
    required this.conclusion,
  });

  final String title;
  final String conclusion;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('result_macro_conclusion'),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            CompassColors.gold.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: CompassColors.gold.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.explore_rounded,
                color: Color(0xFFFFE8A3),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFFFFE8A3),
                    letterSpacing: trackingFor(context, 1.3),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            conclusion,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: CompassColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
