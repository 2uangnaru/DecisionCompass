import 'json_types.dart';

/// Real, deterministic spiritual signature extracted by the separated Macro
/// Horizon calculation engine (`week`, `month`, `quarter`, `year`).
///
/// Synthesizes master-level long-term metaphysical algorithms:
/// - BaZi: Day Master strength (Thân Vượng/Nhược), Tiao Hou climate, Ten Gods,
///   Five Stem Combinations, Three Harmonies, Decade×Year interaction, Void branch.
/// - Zi Wei: Tam Phương Tứ Chính synthesis, stacked Four Transformations
///   (Song Lộc / Song Kỵ / Tam Kỳ Gia Hội), and Flying Star Mutagens (Phi Hóa).
/// - Western: Hellenistic Annual Profections & Time Lord, Applying vs Separating
///   slow-planet aspects, 5-planet retrograde velocities.
/// - Vedic: Vimshottari Mahadasha & Antardasha, Guru/Shani Gochara with Vedha.
/// - Numerology: 4 Life Pinnacles & Challenge resonance with Personal Cycle.
class MacroProfile {
  const MacroProfile({
    required this.horizon,
    required this.dominantTenGod,
    required this.branchRelation,
    required this.ziWeiMutagen,
    required this.planetArchetype,
    required this.cycleArchetype,
    required this.tensionState,
    required this.trajectoryShape,
    required this.mercuryRetrograde,
    required this.seasonIndex,
    this.decadePillar,
    this.dayMasterStrength = 'balanced',
    this.baziSpecialPattern = 'none',
    this.ziWeiPattern = 'none',
    this.dashaHarmony = 'neutral',
    this.convergence = 'moderate',
    this.retrogradePlanets = const <String>[],
  });

  /// `week`, `month`, `quarter`, `year`.
  final String horizon;

  /// BaZi macro dominant Ten God family:
  /// `wealth`, `authority`, `output`, `resource`, `peer`.
  final String dominantTenGod;

  /// BaZi macro transit-to-natal branch interaction:
  /// `combination`, `clash`, `friction`, `steady`.
  final String branchRelation;

  /// Zi Wei macro Four Transformation reaching the category target palace:
  /// `lu` (禄), `quan` (权), `ke` (科), `ji` (忌).
  final String ziWeiMutagen;

  /// Western/Vedic dominant macro planetary archetype:
  /// `jupiter_flow`, `saturn_structure`, `mars_drive`,
  /// `venus_harmony`, `mercury_review`, `solar_focus`.
  final String planetArchetype;

  /// Numerology personal cycle (1..9): personalYear for quarter/year,
  /// personalMonth for week/month. Never printed as a raw digit in headlines.
  final int cycleArchetype;

  /// P × C energy quadrant:
  /// `steady_tail`, `opportunity_wave`, `quiet_build`, `high_friction`.
  final String tensionState;

  /// Sub-window energy curve across the horizon:
  /// `front_loaded`, `back_loaded`, `mid_peak`, `steady`, `wave`.
  final String trajectoryShape;

  /// True if Mercury is retrograde or stationary during the horizon.
  final bool mercuryRetrograde;

  /// Astronomical season index derived from solar ecliptic longitude:
  /// 0 = Spring (0..90°), 1 = Summer (90..180°),
  /// 2 = Autumn (180..270°), 3 = Winter (270..360°).
  final int seasonIndex;

  /// Active 10-year BaZi Đại Vận pillar text (e.g. `丙寅`), or null when
  /// birth hour or traditional convention is unspecified.
  final String? decadePillar;

  /// BaZi Day Master seasonal + root strength:
  /// `strong` (Thân Vượng), `weak` (Thân Nhược), `balanced` (Cân Bằng).
  final String dayMasterStrength;

  /// Classical macro BaZi structural pattern:
  /// `none`, `three_harmony` (Tam Hợp/Tam Hội), `decade_year_sync` (Tuế Vận Tịnh Lâm/Tương Hợp),
  /// `decade_year_clash` (Tuế Vận Tương Xung), `heaven_earth_clash` (Thiên Khắc Địa Xung),
  /// `thai_tue` (Phạm/Trực Thái Tuế), `void_branch` (Không Vong).
  final String baziSpecialPattern;

  /// Classical macro Zi Wei multi-layer pattern:
  /// `none`, `double_lu` (Song Lộc), `double_ji` (Song Kỵ),
  /// `triad_auspicious` (Tam Kỳ Gia Hội), `flying_lu` (Phi Hóa Lộc), `flying_ji` (Phi Hóa Kỵ).
  final String ziWeiPattern;

  /// Vimshottari Mahadasha×Antardasha + Annual Profection Time Lord harmony:
  /// `supportive`, `testing`, `neutral`.
  final String dashaHarmony;

  /// Cross-tradition agreement across Eastern, Western, Vedic, and Numerology:
  /// `high`, `moderate`, `mixed`.
  final String convergence;

  /// List of planets currently retrograde during the horizon (e.g. `mercury`, `venus`, `mars`, `saturn`).
  final List<String> retrogradePlanets;

  factory MacroProfile.fromJson(JsonMap json, {String context = 'MacroProfile'}) {
    final rawRetro = json['retrogradePlanets'];
    final retroList = rawRetro is List
        ? rawRetro.whereType<String>().toList(growable: false)
        : const <String>[];
    return MacroProfile(
      horizon: requireField<String>(json, 'horizon', context),
      dominantTenGod: requireField<String>(json, 'dominantTenGod', context),
      branchRelation: requireField<String>(json, 'branchRelation', context),
      ziWeiMutagen: requireField<String>(json, 'ziWeiMutagen', context),
      planetArchetype: requireField<String>(json, 'planetArchetype', context),
      cycleArchetype: requireField<int>(json, 'cycleArchetype', context),
      tensionState: requireField<String>(json, 'tensionState', context),
      trajectoryShape: requireField<String>(json, 'trajectoryShape', context),
      mercuryRetrograde: requireField<bool>(json, 'mercuryRetrograde', context),
      seasonIndex: requireField<int>(json, 'seasonIndex', context),
      decadePillar: optionalField<String>(json, 'decadePillar', context),
      dayMasterStrength:
          optionalField<String>(json, 'dayMasterStrength', context) ?? 'balanced',
      baziSpecialPattern:
          optionalField<String>(json, 'baziSpecialPattern', context) ?? 'none',
      ziWeiPattern:
          optionalField<String>(json, 'ziWeiPattern', context) ?? 'none',
      dashaHarmony:
          optionalField<String>(json, 'dashaHarmony', context) ?? 'neutral',
      convergence:
          optionalField<String>(json, 'convergence', context) ?? 'moderate',
      retrogradePlanets: retroList,
    );
  }

  JsonMap toJson() => <String, Object?>{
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
