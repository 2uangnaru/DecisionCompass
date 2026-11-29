/// Master-grade long-term metaphysical evaluators for the separated Macro Engine
/// (`week`, `month`, `quarter`, `year`).
///
/// Goes substantially deeper than the intraday engine by implementing classical
/// long-horizon techniques across all five traditions:
/// 1. BaZi (Tử Bình): Day Master seasonal+root strength (Thân Vượng/Nhược),
///    Tiao Hou climate balancing (Điều Hầu), Five Stem Combinations & Clashes,
///    Three Harmonies & Seasonal Triads (Tam Hợp/Tam Hội), Decade×Year
///    cross-interaction (Tuế Vận Giao Chiến), Thiên Khắc Địa Xung, Thái Tuế,
///    and Day-Pillar Void Branches (Tuần Không / Không Vong).
/// 2. Zi Wei (Tử Vi Đẩu Số): Tam Phương Tứ Chính intersection, stacked multi-layer
///    Four Transformations (Song Lộc / Song Kỵ / Tam Kỳ Gia Hội), Palace-Stem
///    Flying Star Mutagens (Phi Hóa), and Sát Phá Lang vs Cơ Nguyệt Đồng Lương
///    palace archetype weighting.
/// 3. Western Astrology: Hellenistic Annual Profections & Time Lord of the Year,
///    Applying vs Separating aspect potency, true 5-planet apparent retrograde
///    velocity detection, and Cardinal/Seasonal ingress awareness.
/// 4. Vedic Astrology (Jyotish): Exact 120-year Vimshottari Mahadasha &
///    Antardasha (Bhukti) with Naisargika Maitri (planetary friendship), plus
///    Guru/Shani Gochara with classical Vedha obstruction & Sade Sati.
/// 5. Numerology: 4 Life Pinnacles (Đỉnh Cao) & Challenge Numbers combined with
///    Personal Year / Personal Month harmonic resonance.
library;

import 'dart:math' as math;

import '../astronomy/astronomy.dart';
import '../bazi/bazi.dart';
import '../calendar/calendar.dart';
import '../core/core.dart';
import '../core/numbers.dart';
import '../time/local_time.dart';
import '../vedic/vedic.dart';
import '../ziwei/ziwei.dart';
import '../ziwei/ziwei_chart.dart';
import '../ziwei/ziwei_data.dart' show stemMutagens;

// =============================================================================
// 1. MASTER BAZI MACRO SCORER (Tử Bình Cao Cấp)
// =============================================================================

const Map<String, List<double>> _baseGodVectors = <String, List<double>>{
  'peer': <double>[.08, -.20],
  'competitor': <double>[.04, .22],
  'expression': <double>[.26, .22],
  'challenge': <double>[.10, .36],
  'opportunity': <double>[.22, .30],
  'stewardship': <double>[.18, -.18],
  'pressure': <double>[-.22, .22],
  'responsibility': <double>[.12, -.14],
  'reflection': <double>[-.14, -.10],
  'support': <double>[.22, -.18],
};

const Map<String, Map<String, double>> _baziMacroLayerWeights =
    <String, Map<String, double>>{
      'week': <String, double>{
        'decade': 0.08,
        'yearly': 0.17,
        'monthly': 0.35,
        'daily': 0.40,
      },
      'month': <String, double>{
        'decade': 0.15,
        'yearly': 0.25,
        'monthly': 0.55,
        'daily': 0.05,
      },
      'quarter': <String, double>{
        'decade': 0.28,
        'yearly': 0.37,
        'monthly': 0.35,
      },
      'year': <String, double>{
        'decade': 0.38,
        'yearly': 0.52,
        'monthly': 0.10,
      },
    };

const List<List<int>> _sixCombinations = <List<int>>[
  <int>[0, 1],
  <int>[2, 11],
  <int>[3, 10],
  <int>[4, 9],
  <int>[5, 8],
  <int>[6, 7],
];

const List<List<int>> _threeHarmonies = <List<int>>[
  <int>[8, 0, 4], // Thân-Tý-Thìn (Thủy cục)
  <int>[11, 3, 7], // Hợi-Mão-Mùi (Mộc cục)
  <int>[2, 6, 10], // Dần-Ngọ-Tuất (Hỏa cục)
  <int>[5, 9, 1], // Tỵ-Dậu-Sửu (Kim cục)
];

const List<List<int>> _threeSeasons = <List<int>>[
  <int>[2, 3, 4], // Dần-Mão-Thìn (Phương Đông Mộc)
  <int>[5, 6, 7], // Tỵ-Ngọ-Mùi (Phương Nam Hỏa)
  <int>[8, 9, 10], // Thân-Dậu-Tuất (Phương Tây Kim)
  <int>[11, 0, 1], // Hợi-Tý-Sửu (Phương Bắc Thủy)
];

bool _inPairs(int a, int b, List<List<int>> rows) => rows.any(
  (row) => (a == row[0] && b == row[1]) || (a == row[1] && b == row[0]),
);

/// Classical Heavenly Stem Clash (Thiên Can Tương Xung): Giáp-Canh, Ất-Tân,
/// Bính-Nhâm, Đinh-Quý.
bool _stemClash(int a, int b) {
  final lo = a < b ? a : b;
  final hi = a < b ? b : a;
  return (lo == 0 && hi == 6) ||
      (lo == 1 && hi == 7) ||
      (lo == 2 && hi == 8) ||
      (lo == 3 && hi == 9);
}

/// Classical Five Stem Combinations (Thiên Can Ngũ Hợp): Giáp-Kỷ, Ất-Canh, ...
bool _stemCombination(int a, int b) => jsMod(a - b, 10) == 5;

/// Classical Day-Pillar Void Branches (Tuần Không / Không Vong).
Set<int> _voidBranches(Pillar dayPillar) {
  final start = jsMod(dayPillar.branch - dayPillar.stem - 2, 12);
  return <int>{start, jsMod(start + 1, 12)};
}

String _tenGodFamily(String god) => switch (god) {
  'opportunity' || 'stewardship' => 'wealth',
  'pressure' || 'responsibility' => 'authority',
  'expression' || 'challenge' => 'output',
  'support' || 'reflection' => 'resource',
  _ => 'peer',
};

/// Evaluates Day Master strength (`strong`, `weak`, `balanced`) from seasonal
/// distribution + Thông Căn (branch roots).
String _evaluateDayMasterStrength(BaZiChart chart) {
  const rootWeights = <double>[0.125, 0.45, 0.30, 0.125];
  var rootScore = 0.0;
  for (final pos in chart.rootPositions) {
    if (pos >= 0 && pos < rootWeights.length) {
      rootScore += rootWeights[pos];
    }
  }
  final effective = 0.62 * chart.supportIndex + 0.38 * rootScore;
  if (effective > 0.53) return 'strong';
  if (effective < 0.41) return 'weak';
  return 'balanced';
}

/// Adjusts Ten God vector by Day Master strength (Dụng Thần / Kỵ Thần logic):
/// - Thân Vượng (`strong`) thrives on Output, Wealth, and Authority (can carry
///   pressure/responsibility) while excessive Resource/Peer stagnates.
/// - Thân Nhược (`weak`) thrives on Resource & Peer support while heavy
///   Authority/Output/Wealth drains stamina and raises caution.
List<double> _strengthAdjustedGodVector(String god, String dmStrength) {
  final base = _baseGodVectors[god] ?? const <double>[0.0, 0.0];
  final fam = _tenGodFamily(god);
  var a = base[0];
  var c = base[1];
  if (dmStrength == 'strong') {
    switch (fam) {
      case 'wealth' || 'output':
        a += 0.18;
      case 'authority':
        a += 0.22; // Thân vượng gánh được Quan Sát → thăng tiến!
        c += 0.05;
      case 'resource' || 'peer':
        a -= 0.16; // Ấn/Tỷ quá vượng gây trì trệ
    }
  } else if (dmStrength == 'weak') {
    switch (fam) {
      case 'resource' || 'peer':
        a += 0.24; // Thân nhược đắc Ấn/Tỷ nâng đỡ
        c -= 0.08;
      case 'authority':
        a -= 0.22; // Sát trọng thân khinh → áp lực lớn
        c += 0.18;
      case 'wealth' || 'output':
        a -= 0.12;
        c += 0.10;
    }
  }
  return <double>[clampUnit(a), clampUnit(c)];
}

/// Classical Tiao Hou (Điều Hầu) climate balance: Winter charts welcome Fire;
/// Summer charts welcome Water.
double _tiaoHouBonus(int? birthMonthBranch, int transitElement) {
  if (birthMonthBranch == null) return 0.0;
  // Winter: Hợi(11), Tý(0), Sửu(1)
  if (birthMonthBranch == 11 || birthMonthBranch == 0 || birthMonthBranch == 1) {
    if (transitElement == 1) return 0.16; // Fire warms winter chart
    if (transitElement == 4) return -0.08; // Excess water chills further
  }
  // Summer: Tỵ(5), Ngọ(6), Mùi(7)
  if (birthMonthBranch == 5 || birthMonthBranch == 6 || birthMonthBranch == 7) {
    if (transitElement == 4) return 0.16; // Water cools summer chart
    if (transitElement == 1) return -0.08; // Excess fire parches
  }
  return 0.0;
}

List<double> _macroBranchVector(int a, int b) {
  if (a == b) return const <double>[.08, -.16];
  if (jsMod(a - b, 12) == 6) return const <double>[-.48, .48];
  if (_inPairs(a, b, _sixCombinations)) return const <double>[.48, -.36];
  final rels = relations(a, b);
  if (rels.contains('punishment') || rels.contains('self_punishment')) {
    return const <double>[-.26, .28];
  }
  if (rels.contains('harm') || rels.contains('break')) {
    return const <double>[-.18, .20];
  }
  return const <double>[0.0, 0.0];
}

ModuleResult scoreBaZiMacro(
  BaZiChart chart,
  CalendarAt cal,
  double ms,
  String horizon,
) {
  final dayPillar = chart.pillars[2]!;
  final dayMaster = dayPillar.stem;
  final dmStrength = _evaluateDayMasterStrength(chart);
  final birthMonthBranch = chart.pillars[1]?.branch;
  final voids = _voidBranches(dayPillar);

  const positionWeights = <double>[.15, .25, .45, .15];
  final known = <({int idx, Pillar pillar, double weight})>[
    for (var i = 0; i < chart.pillars.length; i++)
      if (chart.pillars[i] != null)
        (idx: i, pillar: chart.pillars[i]!, weight: positionWeights[i]),
  ];
  final total = known.fold<double>(0, (s, x) => s + x.weight);
  final decade = decadeAt(chart, ms);

  final layerWeights =
      _baziMacroLayerWeights[horizon] ?? _baziMacroLayerWeights['month']!;
  final timing = <String, Pillar>{
    if (layerWeights.containsKey('yearly')) 'yearly': cal.year,
    if (layerWeights.containsKey('monthly')) 'monthly': cal.month,
    if (layerWeights.containsKey('daily')) 'daily': cal.day,
    if (layerWeights.containsKey('decade') && decade != null)
      'decade': decade.pillar,
  };

  final parts = <(double, Evidence)>[];
  final godMass = <String, double>{};
  final familyMass = <String, double>{
    'wealth': 0.0,
    'authority': 0.0,
    'output': 0.0,
    'resource': 0.0,
    'peer': 0.0,
  };
  var godTotal = 0.0;

  var combinationScore = 0.0;
  var clashScore = 0.0;
  var frictionScore = 0.0;
  var heavenEarthClash = false;

  for (final entry in timing.entries) {
    final wLayer = layerWeights[entry.key]!;
    final p = entry.value;
    final hidden = hiddenStems[p.branch];
    final stems = <(double, int)>[
      (.45, p.stem),
      for (final s in hidden) (.55 / hidden.length, s),
    ];

    // 1. Strength-aware Ten God vector + Tiao Hou climate adjustment.
    var ga = 0.0;
    var gc = 0.0;
    for (final (sw, s) in stems) {
      final vec = _strengthAdjustedGodVector(tenGod(dayMaster, s), dmStrength);
      final th = _tiaoHouBonus(birthMonthBranch, s ~/ 2);
      ga += sw * clampUnit(vec[0] + th);
      gc += sw * vec[1];
    }

    // 2. Heavenly Stem Ngũ Hợp / Tứ Xung against Natal Day & Month stems.
    var stemInterA = 0.0;
    var stemInterC = 0.0;
    for (final x in known) {
      final wPos = x.weight / total;
      if (_stemCombination(p.stem, x.pillar.stem)) {
        stemInterA += 0.25 * wPos;
        stemInterC -= 0.15 * wPos;
      } else if (_stemClash(p.stem, x.pillar.stem)) {
        stemInterA -= 0.28 * wPos;
        stemInterC += 0.30 * wPos;
        if (jsMod(p.branch - x.pillar.branch, 12) == 6 &&
            (x.idx == 1 || x.idx == 2) &&
            (entry.key == 'yearly' || entry.key == 'decade')) {
          heavenEarthClash = true;
        }
      }
    }

    // 3. Earthly Branch interactions + Void Branch (Không Vong) dampening.
    var ba = 0.0;
    var bc = 0.0;
    for (final x in known) {
      final wPos = x.weight / total;
      final bv = _macroBranchVector(p.branch, x.pillar.branch);
      ba += wPos * bv[0];
      bc += wPos * bv[1];

      final rels = relations(p.branch, x.pillar.branch);
      final w = wLayer * wPos;
      if (rels.contains('combination')) combinationScore += w;
      if (rels.contains('clash')) clashScore += w;
      if (rels.contains('harm') ||
          rels.contains('break') ||
          rels.contains('punishment') ||
          rels.contains('self_punishment')) {
        frictionScore += w;
      }
    }

    // Không Vong (Void Branch) reduces extremes slightly & adds reflective tone.
    if (voids.contains(p.branch)) {
      ba *= 0.65;
      ga *= 0.85;
    }

    final blended = blend(<(double, Evidence)>[
      (.50, Evidence(clampUnit(ga), clampUnit(gc), 1)),
      (.35, Evidence(clampUnit(ba), clampUnit(bc), 1)),
      (.15, Evidence(clampUnit(stemInterA), clampUnit(stemInterC), 1)),
    ]);
    parts.add((
      wLayer,
      Evidence(blended.a, blended.c, blended.coverage * chart.coverage),
    ));

    for (final (stemWeight, stem) in stems) {
      final god = tenGod(dayMaster, stem);
      final w = wLayer * stemWeight;
      godMass[god] = (godMass[god] ?? 0) + w;
      final fam = _tenGodFamily(god);
      familyMass[fam] = (familyMass[fam] ?? 0) + w;
      godTotal += w;
    }
  }

  // 4. Macro Structural Patterns (Tam Hợp/Tam Hội, Tuế Vận Giao Chiến, Thái Tuế, Không Vong).
  final natalBranches = <int>{for (final x in known) x.pillar.branch};
  final combinedBranches = <int>{
    ...natalBranches,
    cal.year.branch,
    if (decade != null) decade.pillar.branch,
    if (horizon != 'year') cal.month.branch,
  };

  var newlyCompletedHarmony = false;
  for (final triad in [..._threeHarmonies, ..._threeSeasons]) {
    if (!triad.every(natalBranches.contains) &&
        triad.every(combinedBranches.contains)) {
      newlyCompletedHarmony = true;
      break;
    }
  }

  var decadeYearSync = false;
  var decadeYearClash = false;
  if (decade != null) {
    if (decade.pillar.branch == cal.year.branch &&
        decade.pillar.stem == cal.year.stem) {
      decadeYearSync = true; // Tuế Vận Tịnh Lâm
    } else if (_inPairs(decade.pillar.branch, cal.year.branch, _sixCombinations)) {
      decadeYearSync = true; // Tuế Vận Tương Hợp
    } else if (jsMod(decade.pillar.branch - cal.year.branch, 12) == 6) {
      decadeYearClash = true; // Tuế Vận Tương Xung
    }
  }

  final natalYearBranch = chart.pillars[0]?.branch;
  final thaiTue = natalYearBranch != null &&
      (cal.year.branch == natalYearBranch ||
          jsMod(cal.year.branch - natalYearBranch, 12) == 6);

  final primaryBranch = switch (horizon) {
    'year' => cal.year.branch,
    'quarter' || 'month' => cal.month.branch,
    _ => cal.day.branch,
  };
  final hitsVoid = voids.contains(primaryBranch);

  // Apply classical macro structural modifier onto the blended BaZi evidence.
  var structA = 0.0;
  var structC = 0.0;
  String specialPattern = 'none';
  if (heavenEarthClash) {
    structA -= 0.28;
    structC += 0.35;
    specialPattern = 'heaven_earth_clash';
  } else if (decadeYearClash) {
    structA -= 0.20;
    structC += 0.30;
    specialPattern = 'decade_year_clash';
  } else if (newlyCompletedHarmony) {
    structA += 0.22;
    structC -= 0.12;
    specialPattern = 'three_harmony';
  } else if (decadeYearSync) {
    structA += 0.18;
    structC += 0.08;
    specialPattern = 'decade_year_sync';
  } else if (thaiTue && (horizon == 'year' || horizon == 'quarter')) {
    structA -= 0.12;
    structC += 0.22;
    specialPattern = 'thai_tue';
  } else if (hitsVoid) {
    structA -= 0.06;
    structC -= 0.08;
    specialPattern = 'void_branch';
  }

  if (godTotal > 0) {
    for (final god in godMass.keys.toList()) {
      godMass[god] = godMass[god]! / godTotal;
    }
    for (final fam in familyMass.keys.toList()) {
      familyMass[fam] = familyMass[fam]! / godTotal;
    }
  }

  final fusedBase = blend(parts);
  final finalEv = Evidence(
    clampUnit(fusedBase.a + 0.30 * structA),
    clampUnit(fusedBase.c + 0.30 * structC),
    fusedBase.coverage,
  );

  return ModuleResult(finalEv, <String, Object?>{
    'transitGodMass': godTotal > 0 ? godMass : null,
    'familyMass': familyMass,
    'supportIndex': chart.supportIndex,
    'dayMasterStrength': dmStrength,
    'baziSpecialPattern': specialPattern,
    'combinationScore': combinationScore,
    'clashScore': clashScore,
    'frictionScore': frictionScore,
    'activeDecadePillar': decade?.pillar.text,
  });
}

// =============================================================================
// 2. MASTER ZI WEI MACRO SCORER (Tử Vi Tam Phương Tứ Chính + Điệp Hóa + Phi Hóa)
// =============================================================================

const Map<String, List<double>> _zwMajorStars = <String, List<double>>{
  '紫微': <double>[.20, -.20],
  '天机': <double>[.10, .45],
  '太阳': <double>[.30, .20],
  '武曲': <double>[.25, -.20],
  '天同': <double>[-.10, -.35],
  '廉贞': <double>[.10, .25],
  '天府': <double>[.20, -.45],
  '太阴': <double>[-.10, -.25],
  '贪狼': <double>[.15, .48],
  '巨门': <double>[-.15, .20],
  '天相': <double>[.15, -.38],
  '天梁': <double>[.10, -.42],
  '七杀': <double>[.10, .55],
  '破军': <double>[-.10, .65],
};

const Map<String, List<double>> _zwAuxStars = <String, List<double>>{
  '左辅': <double>[.20, -.10],
  '右弼': <double>[.20, -.10],
  '文昌': <double>[.20, 0.0],
  '文曲': <double>[.20, 0.0],
  '天魁': <double>[.20, -.10],
  '天钺': <double>[.20, -.10],
  '擎羊': <double>[-.25, .22],
  '陀罗': <double>[-.25, -.10],
  '火星': <double>[-.25, .22],
  '铃星': <double>[-.25, .15],
  '地空': <double>[-.25, .30],
  '地劫': <double>[-.25, .30],
};

const Set<String> _satPhaLang = <String>{'七杀', '破军', '贪狼'};
const Set<String> _coNguyetDongLuong = <String>{'天机', '太阴', '天同', '天梁'};

const Map<String, double> _zwBrightness = <String, double>{
  '庙': 1.0,
  '旺': .95,
  '得': .85,
  '利': .80,
  '平': .70,
  '不': .60,
  '陷': .50,
};

const Map<String, List<double>> _zwTransforms = <String, List<double>>{
  '禄': <double>[.36, -.10],
  '权': <double>[.22, .20],
  '科': <double>[.26, -.20],
  '忌': <double>[-.46, .20],
};

const List<String> _zwMutagenKinds = <String>['禄', '权', '科', '忌'];
const Map<String, String> _zwMutagenKeys = <String, String>{
  '禄': 'lu',
  '权': 'quan',
  '科': 'ke',
  '忌': 'ji',
};

const Map<String, Map<String, double>> _ziWeiMacroLayers =
    <String, Map<String, double>>{
      'week': <String, double>{
        'natal': 0.10,
        'decadal': 0.12,
        'yearly': 0.18,
        'monthly': 0.30,
        'daily': 0.30,
      },
      'month': <String, double>{
        'natal': 0.12,
        'decadal': 0.18,
        'yearly': 0.25,
        'monthly': 0.45,
      },
      'quarter': <String, double>{
        'natal': 0.12,
        'decadal': 0.23,
        'yearly': 0.30,
        'monthly': 0.35,
      },
      'year': <String, double>{
        'natal': 0.12,
        'decadal': 0.33,
        'yearly': 0.45,
        'monthly': 0.10,
      },
    };

double _zwProximity(int palace, int target) {
  final offset = jsMod(palace - target, 12);
  return switch (offset) {
    0 => 1.0,
    4 || 8 => 0.65, // Tam Hợp
    6 => 0.55, // Xung Chiếu (Tứ Chính)
    _ => 0.0,
  };
}

int _zwPalaceOfStar(List<ZiweiStar> stars, String name) {
  for (final star in stars) {
    if (star.name == name) return star.palace;
  }
  return -1;
}

({Evidence evidence, Map<String, double> mutagenMass, String pattern})
_scoreZiWeiChartMacro(
  ZiweiAstrolabe chart,
  String date,
  int timeIndex,
  String category,
  String horizon,
) {
  final spec = ziweiCategoryTargets[category] ?? ziweiCategoryTargets['general']!;
  final targets = <({int index, double weight})>[
    for (final t in spec)
      () {
        final idx = chart.palaces.indexWhere((p) => t.palaces.contains(p.name));
        return (index: idx < 0 ? 0 : idx, weight: t.weight);
      }(),
  ];

  double weightedProximity(int palaceIndex) => targets.fold<double>(
    0,
    (sum, t) => sum + t.weight * _zwProximity(palaceIndex, t.index),
  );

  final stars = chart.stars;
  final parts = <(double, Evidence)>[];

  // 1. Major & Auxiliary Stars in Tam Phương Tứ Chính + Sát Phá Lang archetype.
  var splWeight = 0.0;
  var cndlWeight = 0.0;
  for (final starSpec in <(double, Map<String, List<double>>, double)>[
    (.35, _zwMajorStars, 4.0),
    (.17, _zwAuxStars, 3.0),
  ]) {
    final selected = stars.where((s) => starSpec.$2.containsKey(s.name)).toList();
    final values = <double>[
      for (var k = 0; k < 2; k++)
        selected.fold<double>(
          0,
          (sum, s) {
            final prox = weightedProximity(s.palace);
            if (k == 0 && prox > 0) {
              if (_satPhaLang.contains(s.name)) splWeight += prox;
              if (_coNguyetDongLuong.contains(s.name)) cndlWeight += prox;
            }
            return sum +
                starSpec.$2[s.name]![k] *
                    (_zwBrightness[s.brightness] ?? 1.0) *
                    prox /
                    starSpec.$3;
          },
        ),
    ];
    parts.add((
      starSpec.$1,
      Evidence(clampUnit(values[0]), clampUnit(values[1]), 1.0),
    ));
  }

  // 2. Multi-Layer Four Transformations + Điệp Hóa (Stacked Song Lộc / Song Kỵ / Tam Kỳ).
  final layers = _ziWeiMacroLayers[horizon] ?? _ziWeiMacroLayers['month']!;
  final horoscope = horoscopeFor(chart, date, timeIndex);
  final natalEvents = <({String kind, int palace})>[
    for (final s in stars)
      if (_zwTransforms.containsKey(s.mutagen))
        (kind: s.mutagen, palace: s.palace),
  ];

  final transformed = <(double, Evidence)>[];
  final mutagenMass = <String, double>{
    'lu': 0.0,
    'quan': 0.0,
    'ke': 0.0,
    'ji': 0.0,
  };
  final layerHits = <String, int>{'lu': 0, 'quan': 0, 'ke': 0, 'ji': 0};

  for (final entry in layers.entries) {
    final layer = entry.key;
    final data = horoscope[layer];
    final index = layer == 'natal' ? null : data?.index;
    if (layer != 'natal' && (data == null || index == null || index < 0)) {
      continue;
    }

    final events = layer == 'natal'
        ? natalEvents
        : <({String kind, int palace})>[
            for (var i = 0; i < data!.mutagen.length; i++)
              (
                kind: _zwMutagenKinds[i],
                palace: _zwPalaceOfStar(stars, data.mutagen[i]),
              ),
          ];

    double reach(({String kind, int palace}) e) {
      if (e.palace < 0) return 0;
      final targetReach = weightedProximity(e.palace);
      if (index == null) return targetReach;
      return 0.58 * targetReach + 0.42 * _zwProximity(e.palace, index);
    }

    final v = <double>[
      for (var k = 0; k < 2; k++)
        clampUnit(
          events.fold<double>(
            0,
            (sum, e) => sum + reach(e) * _zwTransforms[e.kind]![k] / 2.0,
          ),
        ),
    ];
    transformed.add((entry.value, Evidence(v[0], v[1], 1.0)));

    for (final e in events) {
      final mk = _zwMutagenKeys[e.kind];
      if (mk != null) {
        final r = reach(e);
        mutagenMass[mk] = (mutagenMass[mk] ?? 0.0) + entry.value * r;
        if (weightedProximity(e.palace) >= 0.50) {
          layerHits[mk] = (layerHits[mk] ?? 0) + 1;
        }
      }
    }
  }

  // 3. Palace-Stem Flying Star Mutagen (Phi Hóa) from the active Yearly/Decadal palace!
  var flyingLu = false;
  var flyingJi = false;
  var flyA = 0.0;
  var flyC = 0.0;
  final activeLayerKey = horizon == 'year' ? 'yearly' : 'monthly';
  final activeIdx = horoscope[activeLayerKey]?.index ?? horoscope['yearly']?.index;
  if (activeIdx != null && activeIdx >= 0 && activeIdx < chart.palaces.length) {
    final activeStem = chart.palaces[activeIdx].heavenlyStem % 10;
    final flyStars = stemMutagens[activeStem];
    final luPalace = _zwPalaceOfStar(stars, flyStars[0]);
    final jiPalace = _zwPalaceOfStar(stars, flyStars[3]);
    if (luPalace >= 0 && weightedProximity(luPalace) >= 0.55) {
      flyingLu = true;
      flyA += 0.25;
      flyC -= 0.08;
    }
    if (jiPalace >= 0 && weightedProximity(jiPalace) >= 0.55) {
      flyingJi = true;
      flyA -= 0.28;
      flyC += 0.20;
    }
  }

  // 4. Classical Multi-Layer Pattern Synthesis.
  var patA = flyA;
  var patC = flyC + (splWeight > cndlWeight + 0.5 ? 0.12 : (cndlWeight > splWeight + 0.5 ? -0.10 : 0.0));
  String pattern = 'none';

  if (layerHits['lu']! >= 1 && layerHits['quan']! >= 1 && layerHits['ke']! >= 1) {
    pattern = 'triad_auspicious'; // Tam Kỳ Gia Hội
    patA += 0.28;
    patC -= 0.10;
  } else if (layerHits['ji']! >= 2) {
    pattern = 'double_ji'; // Song Kỵ
    patA -= 0.28;
    patC += 0.26;
  } else if (layerHits['lu']! >= 2) {
    pattern = 'double_lu'; // Song Lộc
    patA += 0.24;
    patC -= 0.08;
  } else if (flyingJi) {
    pattern = 'flying_ji';
  } else if (flyingLu) {
    pattern = 'flying_lu';
  }

  parts.add((.36, blend(transformed)));
  parts.add((.12, Evidence(clampUnit(patA), clampUnit(patC), 1.0)));

  return (evidence: blend(parts), mutagenMass: mutagenMass, pattern: pattern);
}

ModuleResult scoreZiWeiMacro(
  BuiltZiWei built,
  CalendarAt cal,
  String category,
  String horizon,
) {
  if (built.charts.isEmpty) {
    return ModuleResult(Evidence(), <String, Object?>{
      'mutagenMass': const <String, double>{},
      'ziWeiPattern': 'none',
      'category': category,
    });
  }

  final scored = [
    for (final entry in built.charts)
      _scoreZiWeiChartMacro(
        entry.chart,
        cal.local.date,
        6,
        category,
        horizon,
      ),
  ];

  final aggMutagen = <String, double>{
    'lu': 0.0,
    'quan': 0.0,
    'ke': 0.0,
    'ji': 0.0,
  };
  final patternVotes = <String, int>{};
  for (final s in scored) {
    for (final k in aggMutagen.keys) {
      aggMutagen[k] = aggMutagen[k]! + (s.mutagenMass[k] ?? 0.0) / scored.length;
    }
    if (s.pattern != 'none') {
      patternVotes[s.pattern] = (patternVotes[s.pattern] ?? 0) + 1;
    }
  }

  // Only surface a Zi Wei pattern when a clear majority of scenarios agree.
  var dominantPattern = 'none';
  var bestVotes = 0;
  for (final e in patternVotes.entries) {
    if (e.value > bestVotes && e.value * 2 >= scored.length) {
      bestVotes = e.value;
      dominantPattern = e.key;
    }
  }

  if (scored.length == 1) {
    return ModuleResult(scored[0].evidence, <String, Object?>{
      'mutagenMass': aggMutagen,
      'ziWeiPattern': dominantPattern,
      'category': category,
      'scenarioCount': 1,
    });
  }

  final meanA =
      scored.map((s) => s.evidence.a).reduce((a, b) => a + b) / scored.length;
  final meanC =
      scored.map((s) => s.evidence.c).reduce((a, b) => a + b) / scored.length;
  final inputFactor =
      (built.unknownHour ? .80 : 1.0) * (built.unknownConvention ? .85 : 1.0);
  final minCov = scored
      .map((s) => s.evidence.coverage)
      .reduce((a, b) => a < b ? a : b);

  return ModuleResult(
    Evidence(clampUnit(meanA), clampUnit(meanC), minCov * inputFactor),
    <String, Object?>{
      'mutagenMass': aggMutagen,
      'ziWeiPattern': dominantPattern,
      'category': category,
      'scenarioCount': scored.length,
    },
    'scenario_analysis',
  );
}

// =============================================================================
// 3. MASTER WESTERN MACRO SCORER
//    (Annual Profections + Time Lord + Applying/Separating + 5-Planet Rx)
// =============================================================================

const Map<String, Map<String, double>> _westernMacroTransitWeights =
    <String, Map<String, double>>{
      'week': <String, double>{
        'moon': 0.22,
        'mercury': 0.26,
        'venus': 0.22,
        'mars': 0.16,
        'sun': 0.14,
        'jupiter': 0.0,
        'saturn': 0.0,
      },
      'month': <String, double>{
        'sun': 0.24,
        'mars': 0.20,
        'venus': 0.20,
        'mercury': 0.16,
        'jupiter': 0.10,
        'saturn': 0.10,
        'moon': 0.0,
      },
      'quarter': <String, double>{
        'jupiter': 0.26,
        'saturn': 0.26,
        'mars': 0.20,
        'sun': 0.18,
        'venus': 0.10,
        'mercury': 0.0,
        'moon': 0.0,
      },
      'year': <String, double>{
        'jupiter': 0.40,
        'saturn': 0.40,
        'mars': 0.10,
        'sun': 0.10,
        'venus': 0.0,
        'mercury': 0.0,
        'moon': 0.0,
      },
    };

const Map<String, double> _macroNatalWeights = <String, double>{
  'sun': 0.30,
  'moon': 0.20,
  'mercury': 0.12,
  'venus': 0.13,
  'mars': 0.11,
  'jupiter': 0.07,
  'saturn': 0.07,
};

/// Traditional Hellenistic domicile ruler for each tropical sign (0=Aries..11=Pisces).
const List<String> _signRulers = <String>[
  'mars', // Aries
  'venus', // Taurus
  'mercury', // Gemini
  'moon', // Cancer
  'sun', // Leo
  'mercury', // Virgo
  'venus', // Libra
  'mars', // Scorpio
  'jupiter', // Sagittarius
  'saturn', // Capricorn
  'saturn', // Aquarius
  'jupiter', // Pisces
];

double _signedDelta(double a, double b) => jsModDouble(a - b + 180.0, 360.0) - 180.0;

/// Macro aspect with Applying (1.22×) vs Separating (0.78×) potency weighting.
({Aspect aspect, bool applying}) _macroDynamicAspect(
  double transitNow,
  double transitNextDay,
  double natal,
  String body,
) {
  final distNow = _signedDelta(transitNow, natal).abs();
  final distNext = _signedDelta(transitNextDay, natal).abs();
  const angles = <int>[0, 60, 90, 120, 180];
  var bestAngle = angles[0];
  for (final candidate in angles) {
    if ((distNow - candidate).abs() < (distNow - bestAngle).abs()) {
      bestAngle = candidate;
    }
  }
  final orb = (body == 'jupiter' || body == 'saturn') ? 6.0 : 4.5;
  final errNow = (distNow - bestAngle).abs();
  final errNext = (distNext - bestAngle).abs();
  final baseStrength = math.max(0.0, 1.0 - errNow / orb);
  final applying = errNext < errNow;
  final strength = baseStrength * (applying ? 1.22 : 0.78);

  final double aVal;
  final double cVal;
  switch (bestAngle) {
    case 0:
      aVal = body == 'jupiter' || body == 'venus'
          ? 0.45
          : body == 'saturn'
          ? -0.35
          : 0.15;
      cVal = body == 'mars' || body == 'saturn' ? 0.40 : 0.15;
    case 60:
      aVal = 0.50;
      cVal = 0.20;
    case 90:
      aVal = -0.50;
      cVal = 0.36;
    case 120:
      aVal = 0.65;
      cVal = -0.25;
    case 180:
      aVal = -0.56;
      cVal = 0.36;
    default:
      aVal = 0.0;
      cVal = 0.0;
  }
  return (
    aspect: Aspect(bestAngle, strength, strength * aVal, strength * cVal),
    applying: applying,
  );
}

ModuleResult westernMacro(
  double ms,
  Sky sky,
  BirthContext birth,
  NatalSky natal,
  String category,
  String horizon,
) {
  final skyNext = skyAt(ms + msPerDay);
  final baseTransit =
      _westernMacroTransitWeights[horizon] ?? _westernMacroTransitWeights['month']!;
  final catProfile = westernCategoryProfiles[category];
  final natalWeights = catProfile ?? _macroNatalWeights;

  // 1. Hellenistic Annual Profection & Time Lord of the Year.
  String? timeLord;
  int? profectionHouse;
  final natalSunLon = natal.positions['sun'];
  if (natalSunLon != null && birth.intervals.isNotEmpty) {
    final birthMs = birth.intervals[0].start;
    final ageYears = ((ms - birthMs) / (365.2425 * msPerDay)).floor().clamp(0, 120);
    final natalSunSign = (jsModDouble(natalSunLon, 360.0) ~/ 30) % 12;
    final profectedSign = (natalSunSign + ageYears) % 12;
    profectionHouse = (ageYears % 12) + 1;
    timeLord = _signRulers[profectedSign];
  }

  // 2. Real 5-planet apparent retrograde velocity detection.
  final retrogradePlanets = <String>[];
  for (final body in const ['mercury', 'venus', 'mars', 'jupiter', 'saturn']) {
    final dailySpeed = _signedDelta(skyNext.positions[body]!, sky.positions[body]!);
    if (dailySpeed <= 0.005) {
      retrogradePlanets.add(body);
    }
  }
  final mercuryRetrograde = retrogradePlanets.contains('mercury');

  // 3. Blend horizon weights (65%) + category emphasis (25%) + Annual Profection Time Lord (10%).
  final transitWeights = <String, double>{};
  var wSum = 0.0;
  for (final body in bodies.keys) {
    final hW = baseTransit[body] ?? 0.0;
    final cW = catProfile?[body] ?? hW;
    final lordBoost = (body == timeLord && (horizon == 'year' || horizon == 'quarter'))
        ? 0.14
        : 0.0;
    final blendedW = (horizon != 'week' && body == 'moon')
        ? 0.0
        : (0.65 * hW + 0.25 * cW + lordBoost);
    transitWeights[body] = blendedW;
    wSum += blendedW;
  }
  if (wSum > 0) {
    for (final body in transitWeights.keys.toList()) {
      transitWeights[body] = transitWeights[body]! / wSum;
    }
  }

  var a = 0.0;
  var c = 0.0;
  var q = 0.0;
  var timeLordScore = 0.0;
  final aspects = <Map<String, Object?>>[];
  final planetPower = <String, double>{
    'jupiter': 0.0,
    'saturn': 0.0,
    'mars': 0.0,
    'venus': 0.0,
    'mercury': 0.0,
    'sun': 0.0,
  };

  for (final transit in transitWeights.entries) {
    if (transit.value <= 0) continue;
    final isRx = retrogradePlanets.contains(transit.key);
    for (final natalEntry in natalWeights.entries) {
      final natalPos = natal.positions[natalEntry.key];
      if (natalPos == null) continue;
      final w = transit.value * natalEntry.value;
      final dyn = _macroDynamicAspect(
        sky.positions[transit.key]!,
        skyNext.positions[transit.key]!,
        natalPos,
        transit.key,
      );
      final hit = dyn.aspect;
      // Domain-aware retrograde reflection shift: Rx turns outward force inward.
      var hitA = hit.a;
      var hitC = hit.c;
      if (isRx && hit.strength > 0) {
        hitA -= 0.08 * hit.strength;
        hitC += 0.06 * hit.strength;
      }
      q += w;
      a += w * hitA;
      c += w * hitC;
      if (transit.key == timeLord) {
        timeLordScore += w * hitA;
      }
      if (hit.strength > 0) {
        if (planetPower.containsKey(transit.key)) {
          planetPower[transit.key] =
              planetPower[transit.key]! + w * hit.strength * (1.0 + hit.a.abs());
        }
        aspects.add(<String, Object?>{
          'a': hitA,
          'c': hitC,
          'transit': transit.key,
          'natal': natalEntry.key,
          'angle': hit.angle,
          'strength': hit.strength,
          'applying': dyn.applying,
        });
      }
    }
  }

  // Domain-specific retrograde modulation (Venus Rx for love/money, Mars Rx for career).
  var rxModA = 0.0;
  var rxModC = 0.0;
  if (retrogradePlanets.contains('venus') &&
      (category == 'love' || category == 'money')) {
    rxModA -= 0.14;
    rxModC += 0.12;
  }
  if (retrogradePlanets.contains('mars') && category == 'career') {
    rxModA -= 0.12;
    rxModC += 0.15;
  }

  return ModuleResult(
    q > 0
        ? Evidence(
            clampUnit(2.6 * a / q + rxModA),
            clampUnit(2.6 * c / q + rxModC),
            q < 1 ? q : 1,
          )
        : Evidence(),
    <String, Object?>{
      'aspects': aspects,
      'planetPower': planetPower,
      'mercuryRetrograde': mercuryRetrograde,
      'retrogradePlanets': retrogradePlanets,
      'timeLord': timeLord,
      'profectionHouse': profectionHouse,
      'timeLordScore': timeLordScore,
      'sunLongitude': sky.positions['sun'] ?? 0.0,
    },
  );
}

// =============================================================================
// 4. MASTER VEDIC MACRO SCORER
//    (Vimshottari Mahadasha + Antardasha + Guru/Shani Gochara + Vedha)
// =============================================================================

const List<String> _dashaOrder = <String>[
  'ketu',
  'venus',
  'sun',
  'moon',
  'mars',
  'rahu',
  'jupiter',
  'saturn',
  'mercury',
];

const List<double> _dashaYears = <double>[
  7.0, // Ketu
  20.0, // Venus
  6.0, // Sun
  10.0, // Moon
  7.0, // Mars
  18.0, // Rahu
  16.0, // Jupiter
  19.0, // Saturn
  17.0, // Mercury
];

/// Classical Naisargika Maitri (natural planetary friendships).
const Map<String, Set<String>> _vedicFriends = <String, Set<String>>{
  'sun': {'moon', 'mars', 'jupiter'},
  'moon': {'sun', 'mercury'},
  'mars': {'sun', 'moon', 'jupiter'},
  'mercury': {'sun', 'venus'},
  'jupiter': {'sun', 'moon', 'mars'},
  'venus': {'mercury', 'saturn'},
  'saturn': {'mercury', 'venus'},
  'rahu': {'venus', 'saturn', 'mercury'},
  'ketu': {'mars', 'jupiter', 'sun'},
};

const Map<String, Set<String>> _vedicEnemies = <String, Set<String>>{
  'sun': {'venus', 'saturn', 'rahu'},
  'moon': {'rahu', 'ketu'},
  'mars': {'mercury', 'rahu'},
  'mercury': {'moon'},
  'jupiter': {'mercury', 'venus'},
  'venus': {'sun', 'moon'},
  'saturn': {'sun', 'moon', 'mars'},
  'rahu': {'sun', 'moon', 'mars'},
  'ketu': {'moon', 'venus'},
};

/// Classical intrinsic action/change bias of each Dasha Graha.
const Map<String, List<double>> _dashaTone = <String, List<double>>{
  'jupiter': <double>[0.35, -0.10],
  'venus': <double>[0.28, -0.12],
  'mercury': <double>[0.20, 0.10],
  'sun': <double>[0.24, 0.12],
  'moon': <double>[0.12, -0.15],
  'mars': <double>[0.18, 0.35],
  'rahu': <double>[-0.08, 0.45],
  'saturn': <double>[-0.22, -0.18],
  'ketu': <double>[-0.25, 0.15],
};

({String maha, String antara, String harmony, List<double> vector})
_computeVimshottari(double natalMoonSidereal, double ageYears) {
  final nakSpan = 360.0 / 27.0;
  final exactNak = jsModDouble(natalMoonSidereal, 360.0) / nakSpan;
  final nakIdx = exactNak.floor() % 27;
  final fracElapsed = exactNak - exactNak.floor();
  final startLordIdx = nakIdx % 9;
  final firstRemaining = _dashaYears[startLordIdx] * (1.0 - fracElapsed);

  var cursor = 0.0;
  var mahaIdx = startLordIdx;
  var mahaElapsed = 0.0;

  if (ageYears < firstRemaining) {
    mahaElapsed = _dashaYears[startLordIdx] * fracElapsed + ageYears;
  } else {
    cursor = firstRemaining;
    var step = 1;
    while (step <= 24) {
      final idx = (startLordIdx + step) % 9;
      final dur = _dashaYears[idx];
      if (ageYears < cursor + dur) {
        mahaIdx = idx;
        mahaElapsed = ageYears - cursor;
        break;
      }
      cursor += dur;
      step++;
    }
  }

  // Exact Antardasha (Bhukti) inside the active Mahadasha.
  final mahaDur = _dashaYears[mahaIdx];
  var subCursor = 0.0;
  var antaraIdx = mahaIdx;
  for (var s = 0; s < 9; s++) {
    final idx = (mahaIdx + s) % 9;
    final subDur = (mahaDur * _dashaYears[idx]) / 120.0;
    if (mahaElapsed < subCursor + subDur || s == 8) {
      antaraIdx = idx;
      break;
    }
    subCursor += subDur;
  }

  final maha = _dashaOrder[mahaIdx];
  final antara = _dashaOrder[antaraIdx];
  final mTone = _dashaTone[maha]!;
  final aTone = _dashaTone[antara]!;

  final isFriend = maha == antara ||
      (_vedicFriends[maha]?.contains(antara) ?? false);
  final isEnemy = _vedicEnemies[maha]?.contains(antara) ?? false;

  final String harmony;
  var relA = 0.0;
  var relC = 0.0;
  if (isFriend) {
    harmony = 'supportive';
    relA = 0.24;
    relC = -0.10;
  } else if (isEnemy) {
    harmony = 'testing';
    relA = -0.26;
    relC = 0.24;
  } else {
    harmony = 'neutral';
    relA = 0.02;
  }

  final a = clampUnit(0.45 * mTone[0] + 0.30 * aTone[0] + relA);
  final c = clampUnit(0.45 * mTone[1] + 0.30 * aTone[1] + relC);
  return (maha: maha, antara: antara, harmony: harmony, vector: <double>[a, c]);
}

/// Classical Guru (Jupiter) Gochara with Vedha obstruction check.
const Map<int, int> _guruVedhaHouse = <int, int>{
  2: 12,
  5: 4,
  7: 3,
  9: 10,
  11: 8,
};

List<double> _guruGocharaVector(int house, int shaniHouse) {
  final base = switch (house) {
    2 || 5 || 7 || 9 || 11 => const <double>[.55, -.15],
    1 || 4 || 10 => const <double>[.15, .10],
    3 || 6 => const <double>[-.20, .25],
    8 || 12 => const <double>[-.45, .35],
    _ => const <double>[0.0, 0.0],
  };
  // Classical Vedha: if Shani occupies Guru's obstruction house, dampen Guru's lift.
  if (_guruVedhaHouse[house] == shaniHouse) {
    return <double>[base[0] * 0.35, base[1] + 0.12];
  }
  return base;
}

List<double> _shaniGocharaVector(int house) => switch (house) {
  3 || 6 || 11 => const <double>[.50, -.10],
  10 => const <double>[.15, .20],
  5 || 7 || 9 => const <double>[-.10, .15],
  4 => const <double>[-.30, .25],
  12 || 1 || 2 => const <double>[-.38, .35], // Sade Sati
  8 => const <double>[-.50, .40], // Ashtama Shani
  _ => const <double>[0.0, 0.0],
};

ModuleResult scoreVedicMacro(
  double ms,
  BirthContext birth,
  NatalSky natal,
  String horizon,
) {
  final sky = skyAt(ms);
  final ayanamsa = ayanamsaLahiri(ms);
  final moonTrop = sky.positions['moon'];
  final sunTrop = sky.positions['sun'];
  final jupTrop = sky.positions['jupiter'];
  final satTrop = sky.positions['saturn'];
  if (moonTrop == null || sunTrop == null || jupTrop == null || satTrop == null) {
    return ModuleResult(Evidence(), const <String, Object?>{}, 'unavailable');
  }

  // Reference natal Moon (exact if birth time known, else midpoint noon Moon for Dasha/Gochara).
  double? natalMoonSid;
  int? natalRashi;
  var dashaHarmony = 'neutral';
  String? mahaLord;
  String? antaraLord;
  var dashaVec = const <double>[0.0, 0.0];

  if (birth.intervals.isNotEmpty) {
    final birthMs = birth.intervals[0].start;
    final natalAyan = ayanamsaLahiri(birthMs);
    final natalMoonTrop =
        natal.positions['moon'] ?? skyAt(birthMs).positions['moon'];
    if (natalMoonTrop != null) {
      natalMoonSid = toSidereal(natalMoonTrop, natalAyan);
      natalRashi = (natalMoonSid / 30.0).floor() % 12;
      final ageYears = math.max(0.0, (ms - birthMs) / (365.2425 * msPerDay));
      final vim = _computeVimshottari(natalMoonSid, ageYears);
      mahaLord = vim.maha;
      antaraLord = vim.antara;
      dashaHarmony = vim.harmony;
      dashaVec = vim.vector;
    }
  }

  final jupRashi = (toSidereal(jupTrop, ayanamsa) / 30.0).floor() % 12;
  final satRashi = (toSidereal(satTrop, ayanamsa) / 30.0).floor() % 12;
  final moonSid = toSidereal(moonTrop, ayanamsa);
  final moonRashi = (moonSid / 30.0).floor() % 12;
  final nakshatra = (moonSid / (360.0 / 27.0)).floor() % 27;
  final nakVec = nakshatraVectors[nakshatra];

  final jupHouse = natalRashi == null ? 0 : jsMod(jupRashi - natalRashi, 12) + 1;
  final satHouse = natalRashi == null ? 0 : jsMod(satRashi - natalRashi, 12) + 1;
  final moonHouse = natalRashi == null ? 0 : jsMod(moonRashi - natalRashi, 12) + 1;

  final jupVec = jupHouse == 0
      ? const <double>[0.0, 0.0]
      : _guruGocharaVector(jupHouse, satHouse);
  final satVec = satHouse == 0
      ? const <double>[0.0, 0.0]
      : _shaniGocharaVector(satHouse);
  final moonVec = moonHouse == 0
      ? const <double>[0.0, 0.0]
      : gocharaVector(moonHouse);

  final double a;
  final double c;
  if (horizon == 'week') {
    final elongation = jsModDouble(moonTrop - sunTrop, 360.0);
    final tithi = (elongation / 12.0).floor() + 1;
    final tithiVec = tithiVector(tithi);
    a = 0.25 * nakVec[0] +
        0.20 * moonVec[0] +
        0.10 * tithiVec[0] +
        0.25 * dashaVec[0] +
        0.10 * jupVec[0] +
        0.10 * satVec[0];
    c = 0.25 * nakVec[1] +
        0.20 * moonVec[1] +
        0.10 * tithiVec[1] +
        0.25 * dashaVec[1] +
        0.10 * jupVec[1] +
        0.10 * satVec[1];
  } else if (horizon == 'month') {
    a = 0.35 * dashaVec[0] + 0.30 * jupVec[0] + 0.25 * satVec[0] + 0.10 * nakVec[0];
    c = 0.35 * dashaVec[1] + 0.30 * jupVec[1] + 0.25 * satVec[1] + 0.10 * nakVec[1];
  } else {
    // Quarter & Year: Vimshottari Mahadasha/Antardasha + Guru/Shani Gochara with Vedha!
    a = 0.44 * dashaVec[0] + 0.30 * jupVec[0] + 0.26 * satVec[0];
    c = 0.44 * dashaVec[1] + 0.30 * jupVec[1] + 0.26 * satVec[1];
  }

  final coverage = natalRashi != null
      ? (birth.clock != null ? 1.0 : 0.85)
      : 0.50;

  return ModuleResult(
    Evidence(clampUnit(a), clampUnit(c), coverage),
    <String, Object?>{
      'guruHouse': jupHouse,
      'shaniHouse': satHouse,
      'sadeSati': satHouse == 12 || satHouse == 1 || satHouse == 2,
      'mahadasha': mahaLord,
      'antardasha': antaraLord,
      'dashaHarmony': dashaHarmony,
      'nakshatra': nakshatraNames[nakshatra],
    },
  );
}

// =============================================================================
// 5. MASTER NUMEROLOGY MACRO SCORER (4 Life Pinnacles + Challenges + Personal Cycle)
// =============================================================================

int _numDigitSum(int n) =>
    n.abs().toString().split('').fold<int>(0, (s, c) => s + int.parse(c));

int _numReduce(int n) => n <= 0 ? 1 : 1 + ((n - 1) % 9);

const Map<int, List<double>> _numMacroVectors = <int, List<double>>{
  1: <double>[.55, .55],
  2: <double>[-.20, -.30],
  3: <double>[.38, .20],
  4: <double>[.10, -.55],
  5: <double>[.28, .65],
  6: <double>[.12, -.45],
  7: <double>[-.55, -.20],
  8: <double>[.48, .12],
  9: <double>[-.18, .55],
};

ModuleResult numerologyMacro(
  String birthDate,
  String currentDate,
  String horizon,
) {
  final birth = birthDate.split('-').map(int.parse).toList();
  final current = currentDate.split('-').map(int.parse).toList();

  final bY = _numReduce(_numDigitSum(birth[0]));
  final bM = _numReduce(_numDigitSum(birth[1]));
  final bD = _numReduce(_numDigitSum(birth[2]));
  final lifePath = _numReduce(bY + bM + bD);

  final personalYear = _numReduce(birth[1] + birth[2] + _numDigitSum(current[0]));
  final personalMonth = _numReduce(personalYear + current[1]);
  final personalDay = _numReduce(personalMonth + current[2]);

  // Classical 4 Life Pinnacles (Đỉnh Cao Cuộc Đời) & Active Challenge Number.
  final age = math.max(0, current[0] - birth[0]);
  final p1End = 36 - lifePath;
  final p2End = p1End + 9;
  final p3End = p2End + 9;

  final p1 = _numReduce(bM + bD);
  final p2 = _numReduce(bD + bY);
  final p3 = _numReduce(p1 + p2);
  final p4 = _numReduce(bM + bY);

  final activePinnacle = age <= p1End
      ? p1
      : age <= p2End
      ? p2
      : age <= p3End
      ? p3
      : p4;

  final c1 = (bM - bD).abs();
  final c2 = (bD - bY).abs();
  final activeChallenge = age <= p1End
      ? c1
      : age <= p2End
      ? c2
      : (c1 - c2).abs();

  // Harmonic resonance between Personal Cycle & Active Pinnacle.
  final cycleArchetype =
      (horizon == 'year' || horizon == 'quarter') ? personalYear : personalMonth;
  final harmonicBonus = (cycleArchetype == activePinnacle ||
          (cycleArchetype % 3 == activePinnacle % 3))
      ? 0.14
      : (cycleArchetype == activeChallenge ? -0.14 : 0.0);

  final List<double> weights = switch (horizon) {
    'week' => const <double>[0.10, 0.15, 0.40, 0.20, 0.15],
    'month' => const <double>[0.12, 0.25, 0.48, 0.0, 0.15],
    'quarter' => const <double>[0.12, 0.40, 0.28, 0.0, 0.20],
    _ => const <double>[0.20, 0.52, 0.0, 0.0, 0.28], // year
  };
  final numbers = <int>[
    lifePath,
    personalYear,
    personalMonth,
    personalDay,
    activePinnacle,
  ];

  var a = harmonicBonus;
  var c = 0.0;
  for (var i = 0; i < numbers.length; i++) {
    a += weights[i] * _numMacroVectors[numbers[i]]![0];
    c += weights[i] * _numMacroVectors[numbers[i]]![1];
  }

  return ModuleResult(Evidence(clampUnit(a), clampUnit(c), 1.0), <String, Object?>{
    'lifePath': lifePath,
    'personalYear': personalYear,
    'personalMonth': personalMonth,
    'personalDay': personalDay,
    'activePinnacle': activePinnacle,
    'activeChallenge': activeChallenge,
    'cycleArchetype': cycleArchetype,
  });
}
