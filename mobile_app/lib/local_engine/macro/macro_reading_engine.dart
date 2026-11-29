/// Separated Macro Horizon Calculation Engine (`week`, `month`, `quarter`, `year`).
///
/// Runs completely offline and deterministically from the compiled natal charts
/// (`BaZiChart`, `BuiltZiWei`, `NatalSky`, `BirthContext`), without sharing
/// intraday hourly/daily weights or 14-day comparison baselines.
library;

import 'dart:convert';

import '../astronomy/astronomy.dart';
import '../bazi/bazi.dart';
import '../calendar/calendar.dart';
import '../core/bounded_cache.dart';
import '../core/core.dart';
import '../core/numbers.dart';
import '../core/scoring.dart' as base_scoring show MomentSignals, horizon, median;
import '../core/sha256.dart';
import '../time/local_time.dart';
import '../ziwei/ziwei.dart';
import 'macro_modules.dart';
import 'macro_scoring.dart';

class _MacroSample {
  const _MacroSample({
    required this.calendar,
    required this.modules,
    required this.evidence,
    required this.signals,
  });

  final CalendarAt calendar;
  final Map<String, ModuleResult> modules;
  final Evidence evidence;
  final base_scoring.MomentSignals signals;
}

class _MacroBucket {
  const _MacroBucket({
    required this.startDate,
    required this.endDate,
    required this.sampleDates,
  });

  final String startDate;
  final String endDate;
  final List<String> sampleDates;
}

/// Dedicated per-profile evaluator for `week`, `month`, `quarter`, and `year`.
class MacroReadingEvaluator {
  MacroReadingEvaluator({
    required this.birthDate,
    required this.profileJson,
    required this.birth,
    required this.baZi,
    required this.ziWei,
    required this.natal,
  });

  final String birthDate;
  final Map<String, Object?> profileJson;
  final BirthContext birth;
  final BaZiChart baZi;
  final BuiltZiWei ziWei;
  final NatalSky natal;

  final BoundedCache<String, _MacroSample> _sampleCache =
      BoundedCache<String, _MacroSample>(1024);

  String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  double? _anchorAt(String date, String clock, String zone) {
    final candidates = localCandidates(date, clock, zone);
    return candidates.isEmpty ? null : candidates.first;
  }

  double? _resolveNoon(String date, String zone) =>
      _anchorAt(date, '12:00', zone) ?? _anchorAt(date, '13:00', zone);

  double _resolveBoundaryStart(String date, String zone, double fallback) =>
      _anchorAt(date, '00:00', zone) ??
      _anchorAt(date, '01:00', zone) ??
      _resolveNoon(date, zone) ??
      fallback;

  double _resolveBoundaryEnd(String date, String zone, double fallback) =>
      _anchorAt(date, '23:59', zone) ??
      _anchorAt(date, '22:59', zone) ??
      _resolveNoon(date, zone) ??
      fallback;

  _MacroSample? _evaluateDate(
    String date,
    String zone,
    String category,
    String horizon,
  ) {
    final key = '$date|$zone|$category|$horizon';
    final cached = _sampleCache.get(key);
    if (cached != null) return cached;

    final ms = _resolveNoon(date, zone);
    if (ms == null) return null;

    final cal = calendarAt(ms, zone);
    final sky = skyAt(ms);
    final modules = <String, ModuleResult>{
      'B': scoreBaZiMacro(baZi, cal, ms, horizon),
      'Z': scoreZiWeiMacro(ziWei, cal, category, horizon),
      'T': almanac(cal),
      'W': westernMacro(ms, sky, birth, natal, category, horizon),
      'V': scoreVedicMacro(ms, birth, natal, horizon),
      'N': numerologyMacro(birthDate, cal.local.date, horizon),
      'U': cosmic(sky),
    };
    final evidence = combineMacro(modules, horizon, category);

    final (anchorStem, anchorBranch) = switch (horizon) {
      'year' => (cal.year.stem, cal.year.branch),
      'quarter' || 'month' => (cal.month.stem, cal.month.branch),
      _ => (cal.day.stem, cal.day.branch),
    };

    final sig = macroMomentSignals(
      modules,
      horizon,
      category,
      anchorStem: anchorStem,
      anchorBranch: anchorBranch,
    );

    return _sampleCache.set(
      key,
      _MacroSample(
        calendar: cal,
        modules: modules,
        evidence: evidence,
        signals: sig,
      ),
    );
  }

  /// Representative sample dates for a shifted horizon (`offset = 0` is the
  /// target horizon, `-1` is the previous week/month/quarter/year, `+1` is the
  /// next one). Used for horizon-matched `T`, `M`, and `priorScores`.
  List<String> _representativeDatesForOffset(
    DateTime todayUtc,
    String horizon,
    int offset,
  ) {
    if (horizon == 'week') {
      final monday = todayUtc.add(Duration(days: -(todayUtc.weekday - 1) + offset * 7));
      return [
        _fmtDate(monday.add(const Duration(days: 1))),
        _fmtDate(monday.add(const Duration(days: 3))),
        _fmtDate(monday.add(const Duration(days: 5))),
      ];
    } else if (horizon == 'month') {
      final target = DateTime.utc(todayUtc.year, todayUtc.month + offset, 1);
      final last = DateTime.utc(target.year, target.month + 1, 0).day;
      return [
        _fmtDate(DateTime.utc(target.year, target.month, 5)),
        _fmtDate(DateTime.utc(target.year, target.month, 15)),
        _fmtDate(DateTime.utc(target.year, target.month, 25.clamp(1, last))),
      ];
    } else if (horizon == 'quarter') {
      final qIdx = ((todayUtc.month - 1) ~/ 3) + offset;
      final startMonth = qIdx * 3 + 1;
      return [
        _fmtDate(DateTime.utc(todayUtc.year, startMonth, 15)),
        _fmtDate(DateTime.utc(todayUtc.year, startMonth + 1, 15)),
        _fmtDate(DateTime.utc(todayUtc.year, startMonth + 2, 15)),
      ];
    } else {
      // year: 4 seasonal midpoints (Feb, May, Aug, Nov)
      final y = todayUtc.year + offset;
      return [
        _fmtDate(DateTime.utc(y, 2, 15)),
        _fmtDate(DateTime.utc(y, 5, 15)),
        _fmtDate(DateTime.utc(y, 8, 15)),
        _fmtDate(DateTime.utc(y, 11, 15)),
      ];
    }
  }

  /// Evaluates the aggregate raw signals and unadjusted mode score for a
  /// horizon slice given its evaluated samples + neighboring period samples.
  ({Map<String, double> raw, Map<String, double> normalized, double score})
  _scoreHorizonSlice({
    required List<_MacroSample> samples,
    required List<_MacroSample> prior1Samples,
    required List<_MacroSample> prior2Samples,
    required List<_MacroSample> nextSamples,
    required String horizon,
    required String mode,
  }) {
    double meanOf(
      List<_MacroSample> list,
      double Function(base_scoring.MomentSignals) pick,
    ) {
      if (list.isEmpty) return 0.0;
      return list.map((s) => pick(s.signals)).reduce((a, b) => a + b) / list.length;
    }

    final p = meanOf(samples, (s) => s.p);
    final c = meanOf(samples, (s) => s.c);
    final l = meanOf(samples, (s) => s.l);
    final q = meanOf(samples, (s) => s.q);
    final r = meanOf(samples, (s) => s.r);
    final y = meanOf(samples, (s) => s.y);
    final i = meanOf(samples, (s) => s.i);
    final k = meanOf(samples, (s) => s.k);
    final sVal = meanOf(samples, (s) => s.s);

    // T_macro: how favorable this horizon is compared to the next horizon.
    final nextQ = nextSamples.isEmpty ? q : meanOf(nextSamples, (x) => x.q);
    final tMacro = clampUnit((q - nextQ) / 0.25);

    // M_macro: change momentum relative to the prior 2 horizons of same scale.
    final priorCs = <double>[
      if (prior1Samples.isNotEmpty) meanOf(prior1Samples, (x) => x.c),
      if (prior2Samples.isNotEmpty) meanOf(prior2Samples, (x) => x.c),
    ];
    final mMacro = priorCs.isEmpty
        ? c
        : c - priorCs.reduce((a, b) => a + b) / priorCs.length;

    // G_macro: grounding — support minus pressure, comparing early vs late half.
    final half = (samples.length / 2).ceil().clamp(1, samples.length);
    final earlyP = meanOf(samples.sublist(0, half), (x) => x.p);
    final lateP = samples.length > half
        ? meanOf(samples.sublist(half), (x) => x.p)
        : earlyP;
    final gMacro = 0.35 * p - 0.45 * c - 0.20 * (lateP - earlyP);

    // H_macro: durable median across sub-samples of this horizon.
    final hMacro = samples.isEmpty
        ? 0.0
        : base_scoring.horizon([for (final sm in samples) sm.signals]);

    final raw = <String, double>{
      'P': p,
      'C': c,
      'L': l,
      'T': tMacro,
      'M': mMacro,
      'R': r,
      'G': gMacro,
      'H': hMacro,
      'Y': y,
      'I': i,
      'K': k,
      'S': sVal,
    };
    final normalized = normalizeMacroSignals(horizon, raw);
    final score = computeMacroModeScore(mode, normalized);
    return (raw: raw, normalized: normalized, score: score);
  }

  List<_MacroSample> _samplesForOffset(
    DateTime todayUtc,
    String zone,
    String category,
    String horizon,
    int offset,
  ) {
    final dates = _representativeDatesForOffset(todayUtc, horizon, offset);
    return <_MacroSample>[
      for (final d in dates)
        if (_evaluateDate(d, zone, category, horizon) case final sm?) sm,
    ];
  }

  /// Calculates a complete Macro Horizon reading (`week`, `month`, `quarter`, `year`).
  Map<String, Object?> calculate({
    required Map<String, Object?> base,
    required double now,
    required String zone,
    required String period,
    required String mode,
    required String category,
    required Map<String, String> resolvedProviders,
    required Map<String, Object?> dailyBrief,
    required Map<String, Object?> Function(Map<String, ModuleResult>)
    moduleSummaryBuilder,
  }) {
    final localNow = localAt(now, zone);
    final todayUtc = DateTime.utc(localNow.year, localNow.month, localNow.day);
    final todayStr = _fmtDate(todayUtc);

    final String horizonId;
    final buckets = <_MacroBucket>[];

    if (period == 'week') {
      final monday = todayUtc.add(Duration(days: -(todayUtc.weekday - 1)));
      final sunday = monday.add(const Duration(days: 6));
      horizonId = '${_fmtDate(monday)}..${_fmtDate(sunday)}';
      for (var i = 0; i < 7; i++) {
        final d = _fmtDate(monday.add(Duration(days: i)));
        buckets.add(_MacroBucket(startDate: d, endDate: d, sampleDates: [d]));
      }
    } else if (period == 'month') {
      final y = localNow.year;
      final m = localNow.month;
      final lastDay = DateTime.utc(y, m + 1, 0).day;
      horizonId = '$y-${m.toString().padLeft(2, '0')}';
      final bounds = <(int, int)>[
        (1, 7),
        (8, 14),
        (15, 21),
        (22, lastDay),
      ];
      for (final (s, e) in bounds) {
        final sDate = _fmtDate(DateTime.utc(y, m, s));
        final eDate = _fmtDate(DateTime.utc(y, m, e));
        final mid1 = _fmtDate(DateTime.utc(y, m, (s + 1).clamp(s, e)));
        final mid2 = _fmtDate(DateTime.utc(y, m, (e - 1).clamp(s, e)));
        buckets.add(
          _MacroBucket(
            startDate: sDate,
            endDate: eDate,
            sampleDates: mid1 == mid2 ? [mid1] : [mid1, mid2],
          ),
        );
      }
    } else if (period == 'quarter') {
      final y = localNow.year;
      final q = ((localNow.month - 1) ~/ 3) + 1;
      final startMonth = (q - 1) * 3 + 1;
      horizonId = '$y-Q$q';
      for (var m = startMonth; m < startMonth + 3; m++) {
        final lastDay = DateTime.utc(y, m + 1, 0).day;
        buckets.add(
          _MacroBucket(
            startDate: _fmtDate(DateTime.utc(y, m, 1)),
            endDate: _fmtDate(DateTime.utc(y, m, 15)),
            sampleDates: [
              _fmtDate(DateTime.utc(y, m, 5)),
              _fmtDate(DateTime.utc(y, m, 12)),
            ],
          ),
        );
        buckets.add(
          _MacroBucket(
            startDate: _fmtDate(DateTime.utc(y, m, 16)),
            endDate: _fmtDate(DateTime.utc(y, m, lastDay)),
            sampleDates: [
              _fmtDate(DateTime.utc(y, m, 19.clamp(16, lastDay))),
              _fmtDate(DateTime.utc(y, m, 26.clamp(16, lastDay))),
            ],
          ),
        );
      }
    } else {
      // year: 12 monthly buckets, 3 samples per month (5th, 15th, 25th)
      final y = localNow.year;
      horizonId = '$y';
      for (var m = 1; m <= 12; m++) {
        final lastDay = DateTime.utc(y, m + 1, 0).day;
        buckets.add(
          _MacroBucket(
            startDate: _fmtDate(DateTime.utc(y, m, 1)),
            endDate: _fmtDate(DateTime.utc(y, m, lastDay)),
            sampleDates: [
              _fmtDate(DateTime.utc(y, m, 5)),
              _fmtDate(DateTime.utc(y, m, 15)),
              _fmtDate(DateTime.utc(y, m, 25.clamp(1, lastDay))),
            ],
          ),
        );
      }
    }

    final allSamples = <_MacroSample>[];
    final bucketScores = <double>[];
    final upcomingCandidates = <Map<String, Object?>>[];
    final allCandidates = <Map<String, Object?>>[];

    for (final bucket in buckets) {
      final bSamples = <_MacroSample>[
        for (final d in bucket.sampleDates)
          if (_evaluateDate(d, zone, category, period) case final sm?) sm,
      ];
      if (bSamples.isEmpty) continue;
      allSamples.addAll(bSamples);

      // Score each sub-window using the same mode mixture so peak windows
      // align directly with the decision mode being asked.
      final bResult = _scoreHorizonSlice(
        samples: bSamples,
        prior1Samples: const [],
        prior2Samples: const [],
        nextSamples: const [],
        horizon: period,
        mode: mode,
      );
      bucketScores.add(bResult.score);

      final avgCov =
          bSamples.map((s) => s.evidence.coverage).reduce((a, b) => a + b) /
          bSamples.length;
      final startMs = _resolveBoundaryStart(bucket.startDate, zone, now);
      final endMs = _resolveBoundaryEnd(bucket.endDate, zone, now);

      // Rank windows by alignment magnitude in the favorable direction of mode.
      final winPercent = macroDisplayPercent(bResult.score);
      final winObj = <String, Object?>{
        'startUtc': toIsoStringUtc(startMs),
        'endUtc': toIsoStringUtc(endMs),
        'startLocal': localAt(startMs, zone).iso,
        'endLocal': localAt(endMs, zone).iso,
        'score': winPercent,
        'dataCoverage': jsNumber(roundTen(avgCov)),
        'hourBranch': 6,
        'meaning': 'symbolic_timing_score_not_probability',
      };
      allCandidates.add(winObj);
      if (bucket.endDate.compareTo(todayStr) >= 0) {
        upcomingCandidates.add(winObj);
      }
    }

    int compareWin(Map<String, Object?> a, Map<String, Object?> b) {
      final byScore = (b['score']! as int).compareTo(a['score']! as int);
      if (byScore != 0) return byScore;
      return (a['startUtc']! as String).compareTo(b['startUtc']! as String);
    }

    upcomingCandidates.sort(compareWin);
    allCandidates.sort(compareWin);

    // Prefer upcoming/remaining windows; pad from full horizon only if fewer
    // than 2 buckets remain (e.g., final day of the week/month/year).
    final windows = <Map<String, Object?>>[...upcomingCandidates.take(2)];
    if (windows.length < 2) {
      for (final c in allCandidates) {
        if (windows.length >= 2) break;
        final dup = windows.any((w) => w['startUtc'] == c['startUtc']);
        if (!dup) windows.add(c);
      }
    }

    // Neighbor horizons for true macro T, M, and same-scale history contrast.
    final prior1 = _samplesForOffset(todayUtc, zone, category, period, -1);
    final prior2 = _samplesForOffset(todayUtc, zone, category, period, -2);
    final next1 = _samplesForOffset(todayUtc, zone, category, period, 1);

    final currentScored = _scoreHorizonSlice(
      samples: allSamples,
      prior1Samples: prior1,
      prior2Samples: prior2,
      nextSamples: next1,
      horizon: period,
      mode: mode,
    );

    final priorCount = switch (period) {
      'week' => 4,
      'month' => 6,
      'quarter' => 4,
      _ => 4, // year: prior 4 years
    };
    final priorScores = <double>[];
    for (var k = 1; k <= priorCount; k++) {
      final pSamples = _samplesForOffset(todayUtc, zone, category, period, -k);
      if (pSamples.isEmpty) continue;
      final pNext = k == 1
          ? allSamples
          : _samplesForOffset(todayUtc, zone, category, period, -(k - 1));
      final pScored = _scoreHorizonSlice(
        samples: pSamples,
        prior1Samples: const [],
        prior2Samples: const [],
        nextSamples: pNext,
        horizon: period,
        mode: mode,
      );
      priorScores.add(pScored.score);
    }

    final adjusted = adjustMacroAgainstHistory(currentScored.score, priorScores);
    final tenths = macroDisplayTenths(adjusted);

    final fused = allSamples.isEmpty
        ? Evidence()
        : weightedTimeAverage(<({double duration, Evidence evidence})>[
            for (final sm in allSamples) (duration: 1.0, evidence: sm.evidence),
          ]);

    final result = decision(mode, adjusted, fused.coverage, tenths);

    // Extract real spiritual signature from all evaluated samples.
    final macroProfile = _extractMacroProfile(
      horizon: period,
      samples: allSamples,
      bucketScores: bucketScores,
      rawSignals: currentScored.raw,
    );

    final readingKey = sha256Hex(
      jsonEncode(<String, Object?>{
        'profile': profileJson,
        'rules': '$rulesetVersion|$macroScoringVersion',
        'providers': resolvedProviders,
        'zone': zone,
        'period': period,
        'horizon': horizonId,
        'category': category,
      }),
    );

    final anchorSample = allSamples.isNotEmpty
        ? allSamples[allSamples.length ~/ 2]
        : _evaluateDate(todayStr, zone, category, period);

    return <String, Object?>{
      ...base,
      'status': result.status,
      'winner': result.winner,
      'percentages': result.percentages == null
          ? null
          : <String, Object?>{
              for (final e in result.percentages!.entries)
                e.key: jsNumber(e.value / 10),
            },
      if (result.dataCoverage != null)
        'dataCoverage': jsNumber(result.dataCoverage!),
      if (result.modeScore != null) 'modeScore': jsNumber(result.modeScore!),
      if (result.modeBasis != null) 'modeBasis': result.modeBasis,
      if (result.meaning != null) 'meaning': result.meaning,
      'readingKey': readingKey,
      'axisScores': <String, Object?>{
        'action': jsNumber(roundTen(fused.a)),
        'change': jsNumber(roundTen(fused.c)),
        'selected': jsNumber(roundTen(adjusted)),
      },
      'macroProfile': macroProfile,
      'scoring': <String, Object?>{
        'system': macroScoringVersion,
        'scaleVersion': 'macro-cohort-v1',
        'anchorLocal': '${localNow.date}T12:00',
        'signals': <String, Object?>{
          for (final entry in currentScored.raw.entries)
            entry.key: jsNumber(roundTen(entry.value)),
        },
        'normalized': <String, Object?>{
          for (final entry in currentScored.normalized.entries)
            entry.key: jsNumber(roundTen(entry.value)),
        },
        'rawModeScore': jsNumber(roundTen(currentScored.score)),
        'priorDatesUsed': priorScores.length,
        'priorMedian': priorScores.isEmpty
            ? null
            : jsNumber(roundTen(base_scoring.median(priorScores))),
        'adjustedModeScore': jsNumber(roundTen(adjusted)),
        'meaning': 'symbolic_alignment_not_success_probability',
      },
      'evaluatedAtUtc': toIsoStringUtc(now),
      'luckyWindows': windows,
      'windowStatus': windows.length == 2
          ? 'two_available'
          : windows.length == 1
          ? 'one_remaining'
          : 'no_15_minute_window',
      'dailyBrief': dailyBrief,
      'segments': <Object?>[
        if (anchorSample != null)
          <String, Object?>{
            'startUtc': toIsoStringUtc(now),
            'endUtc': toIsoStringUtc(now + msPerHour),
            'includedFromUtc': toIsoStringUtc(now),
            'durationSeconds': 3600,
            'modules': moduleSummaryBuilder(anchorSample.modules),
          },
      ],
      'monetizationHandledByApp': true,
    };
  }

  Map<String, Object?> _extractMacroProfile({
    required String horizon,
    required List<_MacroSample> samples,
    required List<double> bucketScores,
    required Map<String, double> rawSignals,
  }) {
    // 1. Dominant BaZi Ten God family across all samples.
    final famTotals = <String, double>{
      'wealth': 0.0,
      'authority': 0.0,
      'output': 0.0,
      'resource': 0.0,
      'peer': 0.0,
    };
    var combTotal = 0.0;
    var clashTotal = 0.0;
    var frictionTotal = 0.0;
    String? decadePillar;
    String dayMasterStrength = 'balanced';
    final baziPatternVotes = <String, int>{};

    // 2. Dominant Zi Wei Four Transformation + multi-layer pattern.
    final mutagenTotals = <String, double>{
      'lu': 0.0,
      'quan': 0.0,
      'ke': 0.0,
      'ji': 0.0,
    };
    final ziWeiPatternVotes = <String, int>{};

    // 3. Dominant Western/Vedic planet power + 5-planet retrogrades + Dasha harmony.
    final planetTotals = <String, double>{
      'jupiter': 0.0,
      'saturn': 0.0,
      'mars': 0.0,
      'venus': 0.0,
      'mercury': 0.0,
      'sun': 0.0,
    };
    final retroCounts = <String, int>{
      'mercury': 0,
      'venus': 0,
      'mars': 0,
      'jupiter': 0,
      'saturn': 0,
    };
    final dashaHarmonyVotes = <String, int>{};
    var sunLonSum = 0.0;
    var cycleArchetype = 1;

    // Cross-tradition directional votes (Eastern, Western, Vedic, Numerology).
    var eastSum = 0.0;
    var westSum = 0.0;
    var vedicSum = 0.0;
    var numSum = 0.0;

    for (final sm in samples) {
      eastSum += (sm.modules['B']?.evidence.a ?? 0.0) +
          (sm.modules['Z']?.evidence.a ?? 0.0);
      westSum += sm.modules['W']?.evidence.a ?? 0.0;
      vedicSum += sm.modules['V']?.evidence.a ?? 0.0;
      numSum += sm.modules['N']?.evidence.a ?? 0.0;

      final bDiag = sm.modules['B']?.diagnostics;
      if (bDiag != null) {
        final fm = bDiag['familyMass'];
        if (fm is Map) {
          for (final k in famTotals.keys) {
            famTotals[k] = famTotals[k]! + ((fm[k] as num?)?.toDouble() ?? 0.0);
          }
        }
        combTotal += (bDiag['combinationScore'] as num?)?.toDouble() ?? 0.0;
        clashTotal += (bDiag['clashScore'] as num?)?.toDouble() ?? 0.0;
        frictionTotal += (bDiag['frictionScore'] as num?)?.toDouble() ?? 0.0;
        decadePillar ??= bDiag['activeDecadePillar'] as String?;
        final dms = bDiag['dayMasterStrength'] as String?;
        if (dms != null) dayMasterStrength = dms;
        final bPat = bDiag['baziSpecialPattern'] as String?;
        if (bPat != null && bPat != 'none') {
          baziPatternVotes[bPat] = (baziPatternVotes[bPat] ?? 0) + 1;
        }
      }

      final zDiag = sm.modules['Z']?.diagnostics;
      if (zDiag != null) {
        final mm = zDiag['mutagenMass'];
        if (mm is Map) {
          for (final k in mutagenTotals.keys) {
            mutagenTotals[k] =
                mutagenTotals[k]! + ((mm[k] as num?)?.toDouble() ?? 0.0);
          }
        }
        final zPat = zDiag['ziWeiPattern'] as String?;
        if (zPat != null && zPat != 'none') {
          ziWeiPatternVotes[zPat] = (ziWeiPatternVotes[zPat] ?? 0) + 1;
        }
      }

      final wDiag = sm.modules['W']?.diagnostics;
      if (wDiag != null) {
        final pp = wDiag['planetPower'];
        if (pp is Map) {
          for (final k in planetTotals.keys) {
            planetTotals[k] =
                planetTotals[k]! + ((pp[k] as num?)?.toDouble() ?? 0.0);
          }
        }
        final rList = wDiag['retrogradePlanets'];
        if (rList is List) {
          for (final pName in rList.whereType<String>()) {
            if (retroCounts.containsKey(pName)) {
              retroCounts[pName] = retroCounts[pName]! + 1;
            }
          }
        } else if (wDiag['mercuryRetrograde'] == true) {
          retroCounts['mercury'] = retroCounts['mercury']! + 1;
        }
        sunLonSum += (wDiag['sunLongitude'] as num?)?.toDouble() ?? 0.0;
      }

      final vDiag = sm.modules['V']?.diagnostics;
      if (vDiag != null) {
        final dh = vDiag['dashaHarmony'] as String?;
        if (dh != null) {
          dashaHarmonyVotes[dh] = (dashaHarmonyVotes[dh] ?? 0) + 1;
        }
      }
    }

    if (samples.isNotEmpty) {
      final midSample = samples[samples.length ~/ 2];
      cycleArchetype =
          (midSample.modules['N']?.diagnostics['cycleArchetype'] as int?) ?? 1;
    }

    String maxKey(Map<String, double> map, String fallback) {
      var best = fallback;
      var bestVal = -1.0;
      for (final e in map.entries) {
        if (e.value > bestVal) {
          bestVal = e.value;
          best = e.key;
        }
      }
      return best;
    }

    String topVote(Map<String, int> votes, String fallback) {
      var best = fallback;
      var bestCount = 0;
      for (final e in votes.entries) {
        if (e.value > bestCount) {
          bestCount = e.value;
          best = e.key;
        }
      }
      return best;
    }

    final dominantTenGod = maxKey(famTotals, 'resource');
    final baziSpecialPattern = topVote(baziPatternVotes, 'none');
    final ziWeiPattern = topVote(ziWeiPatternVotes, 'none');
    final dashaHarmony = topVote(dashaHarmonyVotes, 'neutral');

    final n = samples.isEmpty ? 1 : samples.length;
    final avgComb = combTotal / n;
    final avgClash = clashTotal / n;
    final avgFriction = frictionTotal / n;
    final String branchRelation;
    if (avgClash >= 0.08 && avgClash >= avgComb) {
      branchRelation = 'clash';
    } else if (avgComb >= 0.08 && avgComb > avgClash) {
      branchRelation = 'combination';
    } else if (avgFriction >= 0.08) {
      branchRelation = 'friction';
    } else {
      branchRelation = 'steady';
    }

    final ziWeiMutagen = maxKey(mutagenTotals, 'ke');

    final retrogradePlanets = <String>[
      for (final e in retroCounts.entries)
        if (samples.isNotEmpty && (e.value / samples.length) >= 0.30) e.key,
    ];
    final mercuryRetrograde = retrogradePlanets.contains('mercury');
    final topPlanet = maxKey(planetTotals, 'jupiter');
    final String planetArchetype;
    if (mercuryRetrograde && (horizon == 'week' || horizon == 'month')) {
      planetArchetype = 'mercury_review';
    } else {
      planetArchetype = switch (topPlanet) {
        'jupiter' => 'jupiter_flow',
        'saturn' => 'saturn_structure',
        'mars' => 'mars_drive',
        'venus' => 'venus_harmony',
        'mercury' => 'mercury_review',
        _ => 'solar_focus',
      };
    }

    // Cross-tradition convergence across Eastern, Western, Vedic, Numerology.
    final traditionSigns = <int>[
      if (eastSum.abs() > 0.02 * n) (eastSum > 0 ? 1 : -1),
      if (westSum.abs() > 0.02 * n) (westSum > 0 ? 1 : -1),
      if (vedicSum.abs() > 0.02 * n) (vedicSum > 0 ? 1 : -1),
      if (numSum.abs() > 0.02 * n) (numSum > 0 ? 1 : -1),
    ];
    final posVotes = traditionSigns.where((s) => s > 0).length;
    final negVotes = traditionSigns.where((s) => s < 0).length;
    final maxAgree = posVotes > negVotes ? posVotes : negVotes;
    final String convergence;
    if (traditionSigns.length >= 3 && maxAgree == traditionSigns.length) {
      convergence = 'high';
    } else if (maxAgree >= 3 || (traditionSigns.length <= 2 && maxAgree >= 2)) {
      convergence = 'moderate';
    } else {
      convergence = 'mixed';
    }

    // 4. P × C tension quadrant.
    final p = rawSignals['P'] ?? 0.0;
    final c = rawSignals['C'] ?? 0.0;
    final String tensionState;
    if (p >= 0 && c < 0) {
      tensionState = 'steady_tail';
    } else if (p >= 0 && c >= 0) {
      tensionState = 'opportunity_wave';
    } else if (p < 0 && c < 0) {
      tensionState = 'quiet_build';
    } else {
      tensionState = 'high_friction';
    }

    // 5. Trajectory shape across sub-window buckets.
    final trajectoryShape = _classifyTrajectory(bucketScores);

    // 6. Astronomical season index (0=Spring, 1=Summer, 2=Autumn, 3=Winter).
    final avgSunLon = samples.isEmpty
        ? 0.0
        : (samples[samples.length ~/ 2].modules['W']?.diagnostics['sunLongitude']
                    as num?)
                ?.toDouble() ??
            (sunLonSum / n);
    final seasonIndex = ((jsModDouble(avgSunLon, 360.0)) ~/ 90) % 4;

    return <String, Object?>{
      'horizon': horizon,
      'dominantTenGod': dominantTenGod,
      'branchRelation': branchRelation,
      'ziWeiMutagen': ziWeiMutagen,
      'planetArchetype': planetArchetype,
      'cycleArchetype': cycleArchetype,
      'tensionState': tensionState,
      'trajectoryShape': trajectoryShape,
      'mercuryRetrograde': mercuryRetrograde,
      'seasonIndex': seasonIndex,
      if (decadePillar != null) 'decadePillar': decadePillar,
      'dayMasterStrength': dayMasterStrength,
      'baziSpecialPattern': baziSpecialPattern,
      'ziWeiPattern': ziWeiPattern,
      'dashaHarmony': dashaHarmony,
      'convergence': convergence,
      if (retrogradePlanets.isNotEmpty) 'retrogradePlanets': retrogradePlanets,
    };
  }

  String _classifyTrajectory(List<double> scores) {
    if (scores.length < 3) return 'steady';
    final third = (scores.length / 3).ceil().clamp(1, scores.length - 1);
    final firstAvg =
        scores.sublist(0, third).reduce((a, b) => a + b) / third;
    final lastStart = (scores.length - third).clamp(0, scores.length - 1);
    final lastSlice = scores.sublist(lastStart);
    final lastAvg = lastSlice.reduce((a, b) => a + b) / lastSlice.length;
    final midSlice = scores.length > 2 * third
        ? scores.sublist(third, lastStart)
        : <double>[scores[scores.length ~/ 2]];
    final midAvg = midSlice.reduce((a, b) => a + b) / midSlice.length;

    final maxVal = scores.reduce((a, b) => a > b ? a : b);
    final minVal = scores.reduce((a, b) => a < b ? a : b);
    final spread = maxVal - minVal;

    // Count direction reversals to detect alternating waves.
    var flips = 0;
    for (var i = 1; i + 1 < scores.length; i++) {
      final d1 = scores[i] - scores[i - 1];
      final d2 = scores[i + 1] - scores[i];
      if ((d1 > 0.04 && d2 < -0.04) || (d1 < -0.04 && d2 > 0.04)) {
        flips++;
      }
    }

    if (spread < 0.12) return 'steady';
    if (lastAvg - firstAvg > 0.10 && lastAvg >= midAvg - 0.04) {
      return 'back_loaded';
    }
    if (firstAvg - lastAvg > 0.10 && firstAvg >= midAvg - 0.04) {
      return 'front_loaded';
    }
    if (midAvg > firstAvg + 0.08 && midAvg > lastAvg + 0.08) {
      return 'mid_peak';
    }
    if (flips >= 2 || spread >= 0.25) return 'wave';
    return 'steady';
  }
}
