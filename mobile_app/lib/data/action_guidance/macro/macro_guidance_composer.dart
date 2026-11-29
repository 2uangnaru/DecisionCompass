import '../../../app_locale.dart';
import '../../action_guidance.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_en.dart';
import 'macro_copy_es.dart';
import 'macro_copy_hi.dart';
import 'macro_copy_ja.dart';
import 'macro_copy_ko.dart';
import 'macro_copy_th.dart';
import 'macro_copy_types.dart';
import 'macro_copy_vi.dart';
import 'macro_copy_zh.dart';

const Map<AppLocale, MacroCopyPack> _macroPacks = <AppLocale, MacroCopyPack>{
  AppLocale.vietnamese: MacroCopyVi(),
  AppLocale.english: MacroCopyEn(),
  AppLocale.spanish: MacroCopyEs(),
  AppLocale.simplifiedChinese: MacroCopyZh(),
  AppLocale.japanese: MacroCopyJa(),
  AppLocale.korean: MacroCopyKo(),
  AppLocale.thai: MacroCopyTh(),
  AppLocale.hindi: MacroCopyHi(),
};

/// Resolves complete, chart-accurate, zero-collision [ActionGuidance] for any
/// Macro Horizon reading (`week`, `month`, `quarter`, `year`) across all 8
/// languages without touching or recycling intraday guidance strings.
ActionGuidance resolveMacroActionGuidance({
  required AppLocale locale,
  required ReadingResponse reading,
  required CosmicLean lean,
  required String title,
  required String contextTitle,
  required String shouldDoTag,
  required String avoidTag,
}) {
  final pack = _macroPacks[locale] ?? const MacroCopyEn();
  final anchor = extractCosmicAnchor(
    reading: reading,
    locale: locale,
    lean: lean,
  );
  final profile = resolveEffectiveMacroProfile(reading);
  final variant = macroVariantIndex(reading);

  final p1s1 = pack.buildAnchorSentence(anchor: anchor, profile: profile);
  final p1s2 = pack.buildSpiritualSignatureSentence(
    anchor: anchor,
    profile: profile,
    category: reading.category,
    variant: variant,
  );
  final p2s1 = pack.buildStrategySentence(
    period: reading.period,
    mode: reading.mode,
    lean: lean,
    profile: profile,
    variant: variant,
  );
  final p2s2 = pack.buildTrajectorySentence(
    period: reading.period,
    lean: lean,
    profile: profile,
  );

  final p1 = _cleanParagraph(locale, _joinSentences(locale, p1s1, p1s2));
  final p2 = _cleanParagraph(locale, _joinSentences(locale, p2s1, p2s2));

  final shouldDo = _cleanInline(
    locale,
    pack.buildShouldDo(
      period: reading.period,
      category: reading.category,
      mode: reading.mode,
      lean: lean,
      profile: profile,
      variant: variant,
    ),
  );
  final avoid = _cleanInline(
    locale,
    pack.buildAvoid(
      period: reading.period,
      category: reading.category,
      mode: reading.mode,
      lean: lean,
      profile: profile,
      variant: variant,
    ),
  );
  final conclusion = _cleanParagraph(
    locale,
    pack.buildConclusion(
      period: reading.period,
      category: reading.category,
      mode: reading.mode,
      lean: lean,
      profile: profile,
      anchor: anchor,
      variant: variant,
    ),
  );

  return ActionGuidance(
    title: title,
    contextTitle: contextTitle,
    headline: '$p1\n\n$p2',
    shouldDo: shouldDo,
    avoid: avoid,
    shouldDoTag: shouldDoTag,
    avoidTag: avoidTag,
    conclusionTitle: pack.conclusionTitle,
    conclusion: conclusion,
  );
}

String _joinSentences(AppLocale locale, String first, String second) {
  final a = first.trim();
  final b = second.trim();
  if (a.isEmpty) return b;
  if (b.isEmpty) return a;
  if (locale == AppLocale.simplifiedChinese || locale == AppLocale.japanese) {
    return '$a$b';
  }
  return '$a $b';
}

String _cleanParagraph(AppLocale locale, String raw) {
  var s = _cleanInline(locale, raw);
  if (locale == AppLocale.hindi) {
    s = s.replaceAll('.', '।');
    s = s.replaceAll(RegExp(r'।\s*।+'), '।');
    if (!s.endsWith('।')) s = '$s।';
  } else if (locale == AppLocale.simplifiedChinese ||
      locale == AppLocale.japanese) {
    s = s.replaceAll(RegExp(r'。+'), '。');
    if (!s.endsWith('。')) s = '$s。';
  } else if (locale == AppLocale.vietnamese ||
      locale == AppLocale.english ||
      locale == AppLocale.spanish ||
      locale == AppLocale.korean) {
    if (!s.endsWith('.')) s = '$s.';
  }
  return s;
}

String _cleanInline(AppLocale locale, String raw) {
  var s = raw
      .trim()
      .replaceAll(RegExp(r'\s{2,}'), ' ')
      .replaceAll(',,', ',')
      .replaceAll('..', '.')
      .replaceAll(',.', '.')
      .replaceAll(' .', '.')
      .replaceAll('。。', '。')
      .replaceAll('，，', '，');
  if (locale == AppLocale.hindi) {
    s = s.replaceAll('.', '।').replaceAll('।।', '।');
  }
  return s;
}
