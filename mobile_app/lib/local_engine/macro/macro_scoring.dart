/// Separated scoring, signal normalization, and display curve for Macro Horizons
/// (`week`, `month`, `quarter`, `year`).
///
/// Completely decoupled from intraday `scoring.dart` so macro readings never
/// suffer from hourly/daily noise or variance collapse toward 50–59%.
library;

import 'dart:math' as math;

import '../core/core.dart';
import '../core/numbers.dart';
import '../core/scoring.dart';

const String macroScoringVersion = 'macro-v1.0';

/// Horizon- and category-aware fusion weights across the 7 engine module IDs.
///
/// For `quarter` and `year`, daily almanac (`T`) and lunar-phase (`U`) are
/// dropped to `0` so 100% of fusion weight rests on true macro systems
/// (BaZi, Zi Wei, Western slow planets, Vedic Guru/Shani, Numerology).
Map<String, double> macroModuleWeightsFor(String horizon, String category) {
  final base = Map<String, double>.of(weightsFor(category));
  final double tFactor;
  final double uFactor;
  switch (horizon) {
    case 'week':
      tFactor = 0.85;
      uFactor = 0.85;
    case 'month':
      tFactor = 0.35;
      uFactor = 0.50;
    case 'quarter':
      tFactor = 0.0;
      uFactor = 0.0;
    case 'year':
      tFactor = 0.0;
      uFactor = 0.0;
    default:
      tFactor = 0.5;
      uFactor = 0.5;
  }

  base['T'] = (base['T'] ?? 0.0) * tFactor;
  base['U'] = (base['U'] ?? 0.0) * uFactor;

  // Slightly emphasize Numerology Personal Year/Month on long horizons.
  if (horizon == 'quarter' || horizon == 'year') {
    base['N'] = (base['N'] ?? 0.12) * 1.25;
  }

  final total = base.values.fold<double>(0.0, (a, b) => a + b);
  if (total <= 0) return weightsFor(category);
  return <String, double>{
    for (final e in base.entries) e.key: e.value / total,
  };
}

/// Fuses macro module outputs using horizon-aware weights.
Evidence combineMacro(
  Map<String, ModuleResult> modules,
  String horizon,
  String category,
) {
  final wMap = macroModuleWeightsFor(horizon, category);
  var a = 0.0;
  var c = 0.0;
  var coverage = 0.0;
  for (final entry in wMap.entries) {
    final weight = entry.value;
    if (weight <= 0) continue;
    final mod = modules[entry.key];
    if (mod == null) continue;
    final e = mod.evidence;
    final w = weight * e.coverage;
    a += w * e.a;
    c += w * e.c;
    coverage += w;
  }
  return Evidence(clampUnit(a), clampUnit(c), coverage < 1 ? coverage : 1);
}

/// Per-horizon normalization scales (calibrated against multi-profile cohorts
/// so macro signals span [-1, 1] cleanly without collapsing into 50–59% or
/// saturating at the upper cap).
const Map<String, Map<String, double>> macroScales =
    <String, Map<String, double>>{
      'week': <String, double>{
        'P': 0.220,
        'C': 0.280,
        'L': 0.360,
        'T': 0.220,
        'M': 0.210,
        'R': 0.180,
        'G': 0.190,
        'H': 0.200,
        'Y': 0.620,
        'I': 0.720,
        'K': 0.750,
        'S': 0.480,
      },
      'month': <String, double>{
        'P': 0.210,
        'C': 0.260,
        'L': 0.340,
        'T': 0.200,
        'M': 0.200,
        'R': 0.175,
        'G': 0.185,
        'H': 0.195,
        'Y': 0.580,
        'I': 0.680,
        'K': 0.650,
        'S': 0.450,
      },
      'quarter': <String, double>{
        'P': 0.200,
        'C': 0.250,
        'L': 0.330,
        'T': 0.190,
        'M': 0.190,
        'R': 0.170,
        'G': 0.180,
        'H': 0.190,
        'Y': 0.560,
        'I': 0.660,
        'K': 0.600,
        'S': 0.430,
      },
      'year': <String, double>{
        'P': 0.195,
        'C': 0.240,
        'L': 0.320,
        'T': 0.185,
        'M': 0.185,
        'R': 0.165,
        'G': 0.175,
        'H': 0.185,
        'Y': 0.540,
        'I': 0.640,
        'K': 0.580,
        'S': 0.420,
      },
    };

/// Macro mode signal mixtures — tailored for long-term horizons.
const Map<String, Map<String, double>> macroModeSignals =
    <String, Map<String, double>>{
      'yes_no': <String, double>{'P': 0.45, 'C': 0.20, 'L': 0.35},
      'act_wait': <String, double>{'P': 0.30, 'C': 0.10, 'T': 0.30, 'L': 0.30},
      'advance_retreat': <String, double>{'P': 0.30, 'M': 0.50, 'L': 0.20},
      'stay_go': <String, double>{'G': 0.65, 'P': 0.25, 'L': 0.10},
      'keep_let_go': <String, double>{'R': 0.65, 'P': 0.25, 'L': 0.10},
      'commit_withdraw': <String, double>{
        'H': 0.55,
        'R': 0.25,
        'P': 0.15,
        'L': 0.05,
      },
      'left_right': <String, double>{'I': 0.55, 'P': 0.25, 'Y': 0.15, 'L': 0.05},
      'reason_emotion': <String, double>{'K': 0.45, 'P': 0.35, 'L': 0.20},
      'confront_avoid': <String, double>{
        'S': 0.50,
        'C': 0.25,
        'P': 0.15,
        'L': 0.10,
      },
    };

final Map<String, double> macroModeGain = <String, double>{
  for (final entry in macroModeSignals.entries)
    entry.key:
        1.0 /
        math.sqrt(entry.value.values.fold<double>(0.0, (sum, w) => sum + w * w)),
};

/// Monotonic display curve exponent for macro horizons.
///
/// Preserves exact sign of [score] (never flips a winner, never invents a
/// floor), while ensuring genuine multi-tradition leanings render decisively
/// in the 62%–84% range rather than clustering in 50%–59% or pegging at cap.
const double macroDisplayExponent = 0.42;

/// Dead-zone where opposing traditions genuinely cancel out into Balanced.
const double macroBalancedThreshold = 0.015;

/// Contrast weight against prior same-scale horizons.
const double macroHistoryPush = 0.45;

Map<String, double> normalizeMacroSignals(
  String horizon,
  Map<String, double> raw,
) {
  final table = macroScales[horizon] ?? macroScales['month']!;
  return <String, double>{
    for (final entry in raw.entries)
      entry.key: jsTanh(entry.value / (table[entry.key] ?? 0.20)),
  };
}

double computeMacroModeScore(String mode, Map<String, double> normalized) {
  final mixture = macroModeSignals[mode];
  if (mixture == null) throw const EngineFailure('INVALID_DECISION_MODE');
  var score = 0.0;
  for (final entry in mixture.entries) {
    final value = normalized[entry.key] ?? 0.0;
    score += entry.value * value;
  }
  return clampUnit(score * macroModeGain[mode]!);
}

double adjustMacroAgainstHistory(double score, List<double> priorHorizons) {
  if (priorHorizons.isEmpty) return clampUnit(score);
  return clampUnit(score + macroHistoryPush * (score - median(priorHorizons)));
}

/// Converts a calibrated macro score in [-1, 1] into tenths of a percent
/// (500 = 50.0% balanced, up to 895 = 89.5% max).
int macroDisplayTenths(double score) {
  final s = clampUnit(score);
  if (s.abs() < macroBalancedThreshold) return 500;
  final sign = s < 0 ? -1 : 1;
  final expanded = (sign * math.pow(s.abs(), macroDisplayExponent)).toDouble();
  // Cap smoothly at 87.5% (875 tenths) so readings stay credible and never hit 99%.
  final tenths = (500 + 375 * clampUnit(expanded) + 0.5).floor();
  return tenths.clamp(125, 875);
}

int macroDisplayPercent(double score) =>
    jsRound(macroDisplayTenths(score) / 10).toInt();

/// Extracts macro-scale moment signals from one evaluated macro sample.
MomentSignals macroMomentSignals(
  Map<String, ModuleResult> modules,
  String horizon,
  String category, {
  required int anchorStem,
  required int anchorBranch,
}) {
  final w = macroModuleWeightsFor(horizon, category);
  // Center structural positive baselines of BaZi/ZiWei/Numerology vectors so
  // first-side vs second-side outcomes remain balanced around 0 across profiles.
  final p = prospect(modules, w) - 0.052;
  final c = changePressure(modules, w) - 0.020;

  // Macro luck/support axis: uses Vedic Guru/Shani + Numerology Personal Cycle
  // (+ Almanac only for week/month where T weight > 0), centered cleanly.
  final double l;
  if (horizon == 'quarter' || horizon == 'year') {
    final vMod = modules['V']!.evidence;
    final nMod = modules['N']!.evidence;
    l = (0.55 * vMod.coverage * vMod.a + 0.45 * nMod.coverage * nMod.a) - 0.062;
  } else if (horizon == 'month') {
    final tMod = modules['T']!.evidence;
    final vMod = modules['V']!.evidence;
    final nMod = modules['N']!.evidence;
    l = (0.15 * tMod.coverage * tMod.a +
            0.45 * vMod.coverage * vMod.a +
            0.40 * nMod.coverage * nMod.a) -
        0.055;
  } else {
    l = luck(modules) - 0.025;
  }

  final godMass = transitGodMass(modules);
  final ziWeiSupport =
      (modules['Z']!.evidence.coverage * modules['Z']!.evidence.a) - 0.035;
  final baZiSupport =
      (modules['B']!.evidence.coverage * modules['B']!.evidence.a) - 0.042;

  // Faculty K (Reason vs Emotion) on macro horizons: Mercury + Saturn (structure/logic)
  // vs Moon + Venus (intuition/feeling).
  var rational = 0.0;
  var intuitive = 0.0;
  final aspects = modules['W']?.diagnostics['aspects'];
  if (aspects is List) {
    for (final hit in aspects) {
      if (hit is! Map) continue;
      final a = (hit['a'] as num?)?.toDouble() ?? 0.0;
      final tr = hit['transit'] as String?;
      final na = hit['natal'] as String?;
      if (tr == 'mercury' || tr == 'saturn' || na == 'mercury' || na == 'saturn') {
        rational += a;
      }
      if (tr == 'moon' || tr == 'venus' || na == 'moon' || na == 'venus') {
        intuitive += a;
      }
    }
  }
  // Add small BaZi/Numerology structural tie-breaker when outer aspects are quiet.
  final kVal = (rational - intuitive) +
      0.20 * ((modules['B']?.diagnostics['supportIndex'] as num?)?.toDouble() ?? 0.40 - 0.40);

  final cycleNum =
      (modules['N']?.diagnostics['cycleArchetype'] as int?) ??
      (modules['N']?.diagnostics['personalMonth'] as int?) ??
      1;

  return MomentSignals(
    p: p,
    c: c,
    l: l,
    q: alignment(p, l),
    ziWeiSupport: ziWeiSupport,
    baZiSupport: baZiSupport,
    r: release(p, c, ziWeiSupport),
    i: receptivity(godMass),
    k: kVal,
    s: confrontation(
      (modules['B']?.diagnostics['supportIndex'] as num?)?.toDouble(),
      godMass,
      horizon == 'week' ? modules['T']?.diagnostics['officer'] : null,
    ),
    y: polarity(
      dayStem: anchorStem,
      hourBranch: anchorBranch,
      personalDay: cycleNum,
      ziWeiChange: modules['Z']!.evidence.coverage * modules['Z']!.evidence.c,
      westernChange: modules['W']!.evidence.coverage * modules['W']!.evidence.c,
      baZiChange: modules['B']!.evidence.coverage * modules['B']!.evidence.c,
    ),
  );
}
