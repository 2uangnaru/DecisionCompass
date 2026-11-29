// ignore_for_file: avoid_print
import 'package:decision_compass/app_locale.dart';
import 'package:decision_compass/data/action_guidance.dart';
import 'package:decision_compass/data/models/models.dart';
import 'package:decision_compass/local_engine/local_reading_engine.dart';
import 'package:flutter_test/flutter_test.dart';

const Map<AppLocale, List<String>> _forbiddenWords = <AppLocale, List<String>>{
  AppLocale.english: <String>[
    'invest', 'money', 'salary', 'loan', 'profit', 'buy', 'sell', 'pay',
    'relationship', 'partner', 'break up', 'walk away', 'leave them',
    'quit', 'resign', 'marry', 'divorce',
  ],
  AppLocale.vietnamese: <String>[
    'đầu tư', 'tiền', 'lương', 'vay', 'lợi nhuận', 'mua', 'bán',
    'chia tay', 'ly hôn', 'nghỉ việc', 'người yêu', 'kết hôn',
  ],
  AppLocale.spanish: <String>[
    'invertir', 'dinero', 'sueldo', 'préstamo', 'comprar', 'vender',
    'relación', 'pareja', 'romper', 'renunciar', 'casarte', 'divorcio',
  ],
  AppLocale.japanese: <String>[
    '投資', 'お金', '給料', '借金', '買う', '売る',
    '恋人', '別れ', '離婚', '退職', '結婚',
  ],
  AppLocale.thai: <String>[
    'ลงทุน', 'เงิน', 'เงินเดือน', 'กู้', 'ซื้อ', 'ขาย',
    'แฟน', 'เลิกกัน', 'หย่า', 'ลาออก', 'แต่งงาน',
  ],
  AppLocale.hindi: <String>[
    'निवेश', 'पैसा', 'वेतन', 'कर्ज', 'खरीद', 'बेचें', 'बेचना',
    'रिश्ता', 'साथी', 'तलाक', 'नौकरी छोड़', 'शादी',
  ],
  AppLocale.simplifiedChinese: <String>[
    '投资', '钱', '工资', '贷款', '买', '卖',
    '恋人', '分手', '离婚', '辞职', '结婚',
  ],
  AppLocale.korean: <String>[
    '투자', '돈', '급여', '대출', '구매', '사다', '팔다',
    '연인', '결혼', '이혼', '퇴사', '헤어지',
  ],
};

const List<String> _horizons = ['week', 'month', 'quarter', 'year'];
const List<String> _categories = [
  'career',
  'money',
  'love',
  'study',
  'friends',
  'general',
  'other',
];
const List<String> _modes = [
  'yes_no',
  'act_wait',
  'advance_retreat',
  'stay_go',
  'keep_let_go',
  'commit_withdraw',
  'left_right',
  'reason_emotion',
  'confront_avoid',
];

void main() {
  final contextVn = <String, Object?>{
    'instantUtc': '2026-11-12T05:00:00.000Z',
    'deviceTimezone': 'Asia/Ho_Chi_Minh',
  };

  test('1. Macro engine percentage distribution avoids 50-59.9% / 40-49.9% cleanly across diverse profiles', () {
    final profiles = <Map<String, Object?>>[];
    const countries = ['VN', 'US', 'IN', 'JP', 'KR', 'ES'];
    const times = ['03:15', '08:30', '13:45', '19:20', null];
    const convs = ['male', 'female', null];

    for (var i = 0; i < 36; i++) {
      final year = 1974 + (i * 7) % 31;
      final month = ((i * 5) % 12) + 1;
      final day = ((i * 11) % 27) + 1;
      profiles.add({
        'birthDate':
            '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
        'birthTime': times[i % times.length],
        'birthCountry': countries[i % countries.length],
        'traditionalProfile': convs[i % convs.length],
        'revision': 1,
      });
    }

    const cats = ['career', 'money', 'love', 'study'];
    var total = 0;
    var balancedCount = 0;
    var weak50sCount = 0;
    var decisive60s = 0;
    var decisive70s = 0;
    var decisive80s = 0;
    var firstSideWins = 0;
    var secondSideWins = 0;

    const firstLabels = {
      'yes_no': 'YES',
      'act_wait': 'ACT',
      'advance_retreat': 'ADVANCE',
      'stay_go': 'STAY',
      'keep_let_go': 'KEEP',
      'commit_withdraw': 'COMMIT',
      'left_right': 'LEFT',
      'reason_emotion': 'REASON',
      'confront_avoid': 'CONFRONT',
    };

    for (final h in _horizons) {
      for (var pIdx = 0; pIdx < profiles.length; pIdx++) {
        final calc = ReadingCalculator(profiles[pIdx]);
        final cat = cats[pIdx % cats.length];
        for (final mode in _modes) {
          final json = calc.calculate(
            context: contextVn,
            period: h,
            mode: mode,
            category: cat,
          );
          final resp = ReadingResponse.fromJson(json);
          expect(resp.macroProfile, isNotNull);
          total++;
          if (resp.status == ReadingStatus.balanced || resp.winner == null) {
            balancedCount++;
          } else {
            if (resp.winner == firstLabels[mode]) {
              firstSideWins++;
            } else {
              secondSideWins++;
            }
            final winPct = resp.percentages![resp.winner!]!;
            if (winPct < 60.0) {
              weak50sCount++;
            } else if (winPct < 70.0) {
              decisive60s++;
            } else if (winPct < 80.0) {
              decisive70s++;
            } else {
              decisive80s++;
            }
          }
        }
      }
    }

    final weakRate = weak50sCount / total;
    final decisiveRate = (decisive60s + decisive70s + decisive80s) / total;
    final firstRate = firstSideWins / (firstSideWins + secondSideWins);
    print('=== MACRO CALIBRATION ($total readings) ===');
    print('Balanced: $balancedCount (${(balancedCount / total * 100).toStringAsFixed(1)}%) | Weak 5x%: $weak50sCount (${(weakRate * 100).toStringAsFixed(1)}%) | >=60%: ${(decisiveRate * 100).toStringAsFixed(1)}%');
    print('60-69%: ${(decisive60s / total * 100).toStringAsFixed(1)}% | 70-79%: ${(decisive70s / total * 100).toStringAsFixed(1)}% | 80-87.5%: ${(decisive80s / total * 100).toStringAsFixed(1)}%');
    print('First-side vs Second-side: ${(firstRate * 100).toStringAsFixed(1)}% vs ${((1 - firstRate) * 100).toStringAsFixed(1)}%');
    expect(weakRate, lessThan(0.08));
    expect(decisiveRate, greaterThan(0.85));
    expect(firstRate, inInclusiveRange(0.35, 0.65),
        reason: 'Macro engine must stay balanced between first and second choices across diverse profiles');
  });

  test('2. ZERO DUPLICATION across all 4 horizons, 7 categories, and 9 modes in ALL 8 languages', () {
    final calc = ReadingCalculator({
      'birthDate': '1994-11-12',
      'birthTime': '09:30',
      'birthCountry': 'VN',
      'traditionalProfile': 'male',
      'revision': 1,
    });

    // Pre-compute readings for each axis.
    final byHorizon = <String, ReadingResponse>{
      for (final h in _horizons)
        h: ReadingResponse.fromJson(
          calc.calculate(
            context: contextVn,
            period: h,
            mode: 'act_wait',
            category: 'career',
          ),
        ),
    };
    final byCategory = <String, ReadingResponse>{
      for (final c in _categories)
        c: ReadingResponse.fromJson(
          calc.calculate(
            context: contextVn,
            period: 'year',
            mode: 'act_wait',
            category: c,
          ),
        ),
    };
    final byMode = <String, ReadingResponse>{
      for (final m in _modes)
        m: ReadingResponse.fromJson(
          calc.calculate(
            context: contextVn,
            period: 'quarter',
            mode: m,
            category: 'career',
          ),
        ),
    };

    for (final locale in AppLocale.values) {
      // A. 4 Horizons must produce 4 completely distinct headlines, shouldDos, avoids, conclusions.
      final hHead = <String>{};
      final hDo = <String>{};
      final hAvoid = <String>{};
      final hConc = <String>{};
      for (final h in _horizons) {
        final g = resolveActionGuidance(locale: locale, reading: byHorizon[h]!);
        expect(g.conclusionTitle, isNotNull);
        expect(g.conclusion, isNotNull);
        hHead.add(g.headline);
        hDo.add(g.shouldDo);
        hAvoid.add(g.avoid);
        hConc.add(g.conclusion!);
      }
      expect(hHead.length, 4, reason: '${locale.tag} horizons headline collision');
      expect(hDo.length, 4, reason: '${locale.tag} horizons shouldDo collision');
      expect(hAvoid.length, 4, reason: '${locale.tag} horizons avoid collision');
      expect(hConc.length, 4, reason: '${locale.tag} horizons conclusion collision');

      // B. 7 Categories must produce 7 completely distinct headlines, shouldDos, avoids, conclusions.
      final cHead = <String>{};
      final cDo = <String>{};
      final cAvoid = <String>{};
      final cConc = <String>{};
      for (final c in _categories) {
        final g = resolveActionGuidance(locale: locale, reading: byCategory[c]!);
        cHead.add(g.headline);
        cDo.add(g.shouldDo);
        cAvoid.add(g.avoid);
        cConc.add(g.conclusion!);
      }
      expect(cHead.length, 7, reason: '${locale.tag} categories headline collision');
      expect(cDo.length, 7, reason: '${locale.tag} categories shouldDo collision');
      expect(cAvoid.length, 7, reason: '${locale.tag} categories avoid collision');
      expect(cConc.length, 7, reason: '${locale.tag} categories conclusion collision');

      // C. 9 Modes must produce 9 completely distinct headlines, shouldDos, avoids, conclusions.
      final mHead = <String>{};
      final mDo = <String>{};
      final mAvoid = <String>{};
      final mConc = <String>{};
      for (final m in _modes) {
        final g = resolveActionGuidance(locale: locale, reading: byMode[m]!);
        mHead.add(g.headline);
        mDo.add(g.shouldDo);
        mAvoid.add(g.avoid);
        mConc.add(g.conclusion!);
      }
      expect(mHead.length, 9, reason: '${locale.tag} modes headline collision');
      expect(mDo.length, 9, reason: '${locale.tag} modes shouldDo collision');
      expect(mAvoid.length, 9, reason: '${locale.tag} modes avoid collision');
      expect(mConc.length, 9, reason: '${locale.tag} modes conclusion collision');
    }
  });

  test('3. ZERO forbidden words, ZERO digits in headlines, ZERO intraday leakage, clean 2 paragraphs & Hindi danda across all 8 locales', () {
    final calcVn = ReadingCalculator({
      'birthDate': '1990-05-15',
      'birthTime': '08:00',
      'birthCountry': 'VN',
      'traditionalProfile': 'male',
      'revision': 1,
    });
    final calcUs = ReadingCalculator({
      'birthDate': '1997-10-24',
      'birthTime': '15:30',
      'birthCountry': 'US',
      'traditionalProfile': 'female',
      'revision': 1,
    });

    final errors = <String>[];
    final digitRe = RegExp(r'[0-9%]');

    for (final calc in [calcVn, calcUs]) {
      for (final h in _horizons) {
        for (final c in _categories) {
          for (final m in _modes) {
            final reading = ReadingResponse.fromJson(
              calc.calculate(
                context: contextVn,
                period: h,
                mode: m,
                category: c,
              ),
            );
            for (final locale in AppLocale.values) {
              final g = resolveActionGuidance(locale: locale, reading: reading);
              final paras = g.headline.split('\n\n');
              if (paras.length != 2) {
                errors.add('${locale.tag} $h $c $m: expected 2 paragraphs, got ${paras.length}');
              }
              if (digitRe.hasMatch(g.headline)) {
                errors.add('${locale.tag} $h $c $m: digit/% found in headline: ${g.headline}');
              }

              // Check no intraday leakage on macro horizons.
              final combinedLower =
                  '${g.headline} ${g.shouldDo} ${g.avoid} ${g.conclusion ?? ''}'
                      .toLowerCase();
              if (g.conclusion == null || g.conclusion!.trim().isEmpty) {
                errors.add('${locale.tag} $h $c $m missing macro conclusion');
              }
              if (digitRe.hasMatch(g.conclusion ?? '')) {
                errors.add('${locale.tag} $h $c $m digit/% in conclusion: ${g.conclusion}');
              }
              if (locale == AppLocale.vietnamese) {
                for (final bad in ['buổi sáng', 'buổi chiều', 'buổi tối', 'hôm nay', '1–2 ngày']) {
                  if (combinedLower.contains(bad)) {
                    errors.add('vi $h $c $m leaked intraday term "$bad"');
                  }
                }
              }
              if (locale == AppLocale.english && h != 'week') {
                for (final bad in ['waxing moon', 'waning moon', 'this morning', 'this afternoon']) {
                  if (combinedLower.contains(bad)) {
                    errors.add('en $h $c $m leaked intraday/lunar term "$bad"');
                  }
                }
              }
              if (locale == AppLocale.hindi) {
                if (g.headline.contains('.') ||
                    g.shouldDo.contains('.') ||
                    g.avoid.contains('.') ||
                    (g.conclusion?.contains('.') ?? false)) {
                  errors.add('hi $h $c $m contains Western period "."');
                }
                if (!g.avoid.endsWith('।') || !(g.conclusion?.endsWith('।') ?? false)) {
                  errors.add('hi $h $c $m avoid/conclusion does not end with danda ।');
                }
              }

              // Forbidden ethical copy words.
              for (final w in _forbiddenWords[locale]!) {
                if (combinedLower.contains(w.toLowerCase())) {
                  errors.add('${locale.tag} $h $c $m contains forbidden word "$w": $combinedLower');
                }
              }
            }
          }
        }
      }
    }

    expect(errors, isEmpty, reason: errors.take(15).join('\n'));
  });

  test('4. Distinct profiles produce deeply personalized, non-colliding Vietnamese & English macro readings (visual audit)', () {
    final testProfiles = [
      ('1990-05-15', '08:00', 'VN', 'male', 'Nam 15/05/1990'),
      ('1997-10-24', '15:30', 'VN', 'female', 'Nữ 24/10/1997'),
      ('1986-02-18', '21:10', 'VN', 'male', 'Nam 18/02/1986'),
      ('2001-07-09', '06:45', 'VN', 'female', 'Nữ 09/07/2001'),
    ];

    final viYearHeadlines = <String>{};
    for (final (dob, tob, country, conv, label) in testProfiles) {
      final resp = ReadingResponse.fromJson(
        calculateReading(
          profile: {
            'birthDate': dob,
            'birthTime': tob,
            'birthCountry': country,
            'traditionalProfile': conv,
            'revision': 1,
          },
          context: contextVn,
          period: 'year',
          mode: 'act_wait',
          category: 'career',
        ),
      );
      final g = resolveActionGuidance(locale: AppLocale.vietnamese, reading: resp);
      viYearHeadlines.add(g.headline);
      final pct = resp.winner == null ? '50.0' : '${resp.percentages![resp.winner!]}';
      print('\n--- [$label] NĂM · CÔNG VIỆC · ${resp.winner ?? 'BALANCED'} ($pct%) ---');
      print('Signature: ${resp.macroProfile!.toJson()}');
      print('BỐI CẢNH:\n${g.headline}');
      print('NÊN: ${g.shouldDo}');
      print('TRÁNH: ${g.avoid}');
      print('${g.conclusionTitle}: ${g.conclusion}');
    }
    expect(viYearHeadlines.length, testProfiles.length,
        reason: 'Distinct birth profiles must receive distinct annual headlines');
  });
}
