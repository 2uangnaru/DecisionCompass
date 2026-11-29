import '../../../app_locale.dart';
import '../../../local_engine/astronomy/astronomy.dart';
import '../../../local_engine/bazi/bazi.dart';
import '../../../local_engine/calendar/calendar.dart';
import '../../../local_engine/core/numbers.dart';
import '../../../local_engine/time/local_time.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';

/// Contract implemented by each of the 8 locale packs for Macro Horizons
/// (`week`, `month`, `quarter`, `year`).
abstract class MacroCopyPack {
  const MacroCopyPack();

  AppLocale get locale;

  /// Builds Paragraph 1, Sentence 1: culturally grounded time + transit +
  /// category + natal anchor (strictly horizon-appropriate, never intraday).
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  });

  /// Builds Paragraph 1, Sentence 2: real spiritual chart diagnosis reading
  /// directly from BaZi Ten God + Zi Wei Four Transformation + Branch Relation
  /// (East Asian) or Planetary Archetype + Personal Cycle (Western/Vedic).
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  });

  /// Builds Paragraph 2, Sentence 1: horizon-native decision strategy for
  /// `period × mode × lean × tensionState`.
  String buildStrategySentence({
    required TimePeriod period,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  });

  /// Builds Paragraph 2, Sentence 2: trajectory pacing sentence connecting
  /// the horizon's energy curve to the upcoming windows card below.
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  });

  /// Builds the complete `Nên` / `Consider` guidance for the macro horizon.
  String buildShouldDo({
    required TimePeriod period,
    required ReadingCategory category,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  });

  /// Builds the complete `Tránh` / `Watch for` guidance for the macro horizon,
  /// ending with a localized horizon cadence reminder in parentheses.
  String buildAvoid({
    required TimePeriod period,
    required ReadingCategory category,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  });

  /// Localized uppercase heading for the macro closing synthesis card.
  String get conclusionTitle;

  /// Builds the dedicated closing synthesis / conclusion distilling the entire
  /// multi-tradition reading into one clear takeaway for the horizon.
  String buildConclusion({
    required TimePeriod period,
    required ReadingCategory category,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required CosmicTimeAnchor anchor,
    required int variant,
  });
}

/// Returns the engine's real [MacroProfile] when present, or deterministically
/// derives one from the reading's birth snapshot + instant for legacy fixtures.
MacroProfile resolveEffectiveMacroProfile(ReadingResponse reading) {
  final existing = reading.macroProfile;
  if (existing != null) return existing;

  final period = reading.period.wireValue;
  final profileRaw = reading.inputSnapshot.raw['profile'];
  final birthDateRaw =
      (profileRaw is Map ? profileRaw['birthDate'] : null) as String?;

  // Sanitize ISO-8601 date string to YYYY-MM-DD per GEMINI.md invariant.
  String? birthDate;
  if (birthDateRaw != null && birthDateRaw.isNotEmpty) {
    final part = birthDateRaw.contains('T')
        ? birthDateRaw.split('T').first
        : (birthDateRaw.length >= 10
              ? birthDateRaw.substring(0, 10)
              : birthDateRaw);
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(part)) {
      birthDate = part;
    }
  }

  final instantMs = reading.context.instantMs.toDouble();
  final tz = validZone(reading.context.timezone)
      ? reading.context.timezone
      : 'UTC';

  var dominantTenGod = 'resource';
  var branchRelation = 'steady';
  var ziWeiMutagen = 'ke';
  var planetArchetype = 'jupiter_flow';
  var cycleArchetype = 1;
  var seasonIndex = 0;
  var mercuryRetrograde = false;

  try {
    if (instantMs > 0) {
      final cal = calendarAt(instantMs, tz);
      final sky = skyAt(instantMs);
      final sunLon = sky.positions['sun'] ?? 0.0;
      seasonIndex = ((jsModDouble(sunLon, 360.0)) ~/ 90) % 4;
      mercuryRetrograde = sky.mercurySpeed <= 0.01;

      final pillarForHorizon = switch (period) {
        'year' => cal.year,
        'quarter' || 'month' => cal.month,
        _ => cal.day,
      };

      if (birthDate != null) {
        final birthCal = civilCalendar(birthDate);
        final dm = birthCal.day.stem;
        final god = tenGod(dm, pillarForHorizon.stem);
        dominantTenGod = switch (god) {
          'opportunity' || 'stewardship' => 'wealth',
          'pressure' || 'responsibility' => 'authority',
          'expression' || 'challenge' => 'output',
          'support' || 'reflection' => 'resource',
          _ => 'peer',
        };
        final rels = relations(pillarForHorizon.branch, birthCal.day.branch);
        if (rels.contains('clash')) {
          branchRelation = 'clash';
        } else if (rels.contains('combination')) {
          branchRelation = 'combination';
        } else if (rels.contains('harm') ||
            rels.contains('break') ||
            rels.contains('punishment')) {
          branchRelation = 'friction';
        }

        final bParts = birthDate.split('-').map(int.parse).toList();
        final cParts = cal.local.date.split('-').map(int.parse).toList();
        int dSum(int n) =>
            n.abs().toString().split('').fold<int>(0, (s, c) => s + int.parse(c));
        int red(int n) => 1 + ((n - 1) % 9);
        final py = red(bParts[1] + bParts[2] + dSum(cParts[0]));
        final pm = red(py + cParts[1]);
        cycleArchetype = (period == 'year' || period == 'quarter') ? py : pm;

        const mutagens = ['lu', 'quan', 'ke', 'ji'];
        ziWeiMutagen = mutagens[(pillarForHorizon.stem + birthCal.day.branch + reading.category.index) % 4];
      }

      if (mercuryRetrograde && (period == 'week' || period == 'month')) {
        planetArchetype = 'mercury_review';
      } else {
        const archetypes = [
          'jupiter_flow',
          'saturn_structure',
          'mars_drive',
          'venus_harmony',
          'solar_focus',
        ];
        planetArchetype =
            archetypes[(pillarForHorizon.branch + reading.category.index) %
                archetypes.length];
      }
    }
  } catch (_) {
    // Graceful fallback
  }

  final actionAxis = reading.axisScores?.action ?? 0.0;
  final changeAxis = reading.axisScores?.change ?? 0.0;
  final String tensionState;
  if (actionAxis >= 0 && changeAxis < 0) {
    tensionState = 'steady_tail';
  } else if (actionAxis >= 0 && changeAxis >= 0) {
    tensionState = 'opportunity_wave';
  } else if (actionAxis < 0 && changeAxis < 0) {
    tensionState = 'quiet_build';
  } else {
    tensionState = 'high_friction';
  }

  const shapes = ['front_loaded', 'back_loaded', 'mid_peak', 'steady', 'wave'];
  final seed = (reading.readingKey ?? '').codeUnits.fold<int>(0, (a, b) => a + b);
  final trajectoryShape = shapes[(seed + cycleArchetype) % shapes.length];

  return MacroProfile(
    horizon: period,
    dominantTenGod: dominantTenGod,
    branchRelation: branchRelation,
    ziWeiMutagen: ziWeiMutagen,
    planetArchetype: planetArchetype,
    cycleArchetype: cycleArchetype,
    tensionState: tensionState,
    trajectoryShape: trajectoryShape,
    mercuryRetrograde: mercuryRetrograde,
    seasonIndex: seasonIndex,
  );
}

/// Deterministic hash helper for macro variant rotation (0..2).
int macroVariantIndex(ReadingResponse reading) {
  final seed =
      '${reading.readingKey ?? ''}|${reading.period.wireValue}|${reading.category.wireValue}|${reading.mode.wireValue}';
  var h = 0;
  for (var i = 0; i < seed.length; i++) {
    h = (h * 31 + seed.codeUnitAt(i)) & 0x7FFFFFFF;
  }
  return h % 3;
}
