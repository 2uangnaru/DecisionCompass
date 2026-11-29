import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted English VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`)
/// with Smart Cultural Adaptation (Eastern Heritage, Vedic, and Western Classical).
class MacroCopyEn extends MacroCopyPack {
  const MacroCopyEn();

  @override
  AppLocale get locale => AppLocale.english;

  String _seasonArc(int seasonIndex) => switch (seasonIndex % 4) {
    0 => 'the spring seasonal arc',
    1 => 'the summer seasonal arc',
    2 => 'the autumn seasonal arc',
    _ => 'the winter seasonal arc',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => 'Across this week',
      TimePeriod.month => 'Through this month',
      TimePeriod.quarter => 'Across this quarter',
      TimePeriod.year => 'Across the arc of this year',
      _ => 'In this macro cycle',
    };

    final cat = switch (anchor.category) {
      ReadingCategory.career => 'in career trajectory',
      ReadingCategory.love => 'in emotional depth',
      ReadingCategory.money => 'in resource stewardship',
      ReadingCategory.study => 'in focused learning',
      ReadingCategory.friends => 'in social alliances',
      ReadingCategory.general => 'for your wider path',
      ReadingCategory.other => 'around the question before you',
    };

    if (anchor.heritageZone == HeritageZone.eastern) {
      final transit = switch (anchor.period) {
        TimePeriod.week => anchor.dayText != null
            ? 'opening from the ${anchor.dayText}'
            : 'in this weekly cadence',
        TimePeriod.month => anchor.monthText != null
            ? 'under the ${anchor.monthText}'
            : 'within this monthly pillar',
        TimePeriod.quarter => anchor.monthText != null
            ? 'through ${_seasonArc(profile.seasonIndex)} and the ${anchor.monthText}'
            : 'through ${_seasonArc(profile.seasonIndex)}',
        TimePeriod.year => () {
            final yr = anchor.yearText != null
                ? 'under the ${anchor.yearText}'
                : 'under the annual pillar';
            return (profile.decadePillar != null &&
                    profile.decadePillar!.isNotEmpty)
                ? '$yr alongside your active decade cycle'
                : yr;
          }(),
        _ => 'in this seasonal current',
      };
      final elem = anchor.elementText;
      final interaction = switch (anchor.lean) {
        CosmicLean.first => elem != null
            ? 'the prevailing currents harmoniously elevate your $elem element nature'
            : 'the prevailing currents harmoniously support forward momentum',
        CosmicLean.second => elem != null
            ? 'the cycle invites your $elem element nature to favor measured grounding'
            : 'the cycle invites measured grounding and selective composure',
        CosmicLean.balanced => elem != null
            ? 'external currents and your $elem element nature meet in poised equilibrium'
            : 'external currents and inner cadence meet in poised equilibrium',
      };
      return '$pfx $transit, $cat, $interaction.';
    }

    if (anchor.heritageZone == HeritageZone.vedic) {
      final transit = switch (anchor.period) {
        TimePeriod.week => anchor.pakshaText != null
            ? 'under the weekly rhythm of ${anchor.pakshaText}'
            : 'under this weekly lunar rhythm',
        TimePeriod.month => 'across this monthly solar and Gochara transit',
        TimePeriod.quarter =>
          'through ${_seasonArc(profile.seasonIndex)} under Guru and Shani alignment',
        TimePeriod.year =>
          'under the annual Guru and Shani Gochara cycle',
        _ => 'in this Vedic transit cycle',
      };
      final sign = anchor.zodiacText;
      final interaction = switch (anchor.lean) {
        CosmicLean.first => sign != null
            ? 'planetary currents align constructively with your $sign disposition'
            : 'planetary currents align constructively with your natal chart',
        CosmicLean.second => sign != null
            ? 'the transit counsels your $sign disposition toward patient discipline'
            : 'the transit counsels patient discipline and quiet discernment',
        CosmicLean.balanced => sign != null
            ? 'planetary currents and your $sign disposition rest in steady poise'
            : 'planetary currents rest in steady poise',
      };
      return '$pfx $transit, $cat, $interaction.';
    }

    // Western Classical — strictly horizon-appropriate (NO waxing moon on month/quarter/year!).
    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.moonPhaseText != null
          ? 'under the weekly cadence of ${anchor.moonPhaseText}'
          : 'under this weekly planetary rhythm',
      TimePeriod.month => 'across this solar month transit',
      TimePeriod.quarter =>
        'through ${_seasonArc(profile.seasonIndex)} under outer-planet geometry',
      TimePeriod.year => 'under the annual Jupiter and Saturn transit arc',
      _ => 'in this planetary cycle',
    };
    final sign = anchor.zodiacText;
    final interaction = switch (anchor.lean) {
      CosmicLean.first => sign != null
          ? 'the wider planetary geometry lends clear lift to your $sign clarity'
          : 'the wider planetary geometry lends clear lift to your initiative',
      CosmicLean.second => sign != null
          ? 'the wider transit invites your $sign clarity to prioritize patience and structure'
          : 'the wider transit invites prioritizing patience and durable structure',
      CosmicLean.balanced => sign != null
          ? 'cosmic currents and your $sign clarity hold an even, reflective balance'
          : 'cosmic currents hold an even, reflective balance',
    };
    return '$pfx $transit, $cat, $interaction.';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    if (anchor.heritageZone == HeritageZone.eastern) {
      final godPart = switch (profile.dominantTenGod) {
        'wealth' => 'Your chart highlights practical stewardship and tangible output',
        'authority' => 'Your chart activates themes of leadership, accountability, and structured standing',
        'output' => 'Your chart amplifies creative expression and fresh problem-solving energy',
        'resource' => 'Your chart strengthens inner nourishment, wise mentorship, and deep study',
        _ => 'Your chart underscores peer collaboration, autonomy, and clear boundaries',
      };
      final mutagenPart = switch (profile.ziWeiPattern) {
        'triad_auspicious' =>
          'while a rare three-star auspicious convergence illuminates this domain with broad momentum',
        'double_lu' =>
          'while stacked prosperity currents open generous doors across this sector',
        'double_ji' =>
          'while layered friction signals advise resolving core bottlenecks carefully before scaling up',
        'flying_lu' =>
          'while active flow channels fresh opportunity straight into this sphere',
        'flying_ji' =>
          'while a subtle flying tension signal cautions against overlooking hidden details',
        _ => switch (profile.ziWeiMutagen) {
          'lu' => 'while auspicious flow opens welcoming doors in this domain',
          'quan' => 'while executive drive strengthens your hand to set the pace',
          'ke' => 'while clarifying stars illuminate transparent dialogue and reliable allies',
          _ => 'while a cautionary knot asks you to untangle subtle friction before scaling up',
        },
      };
      final relPart = switch (profile.baziSpecialPattern) {
        'heaven_earth_clash' =>
          'amid a decisive structural turning point that rewards agile poise.',
        'decade_year_clash' =>
          'as annual and decade currents cross paths to invite deliberate reinvention.',
        'three_harmony' =>
          'lifted by a complete seasonal harmony frame gathering outside support.',
        'decade_year_sync' =>
          'amplified by synchronized annual and decade momentum.',
        'thai_tue' =>
          'under a pivotal cycle turn calling for steady grounding over haste.',
        'void_branch' =>
          'touching a reflective quiet zone that favors deep review over outward rush.',
        _ => switch (profile.branchRelation) {
          'combination' => 'supported by harmonious seasonal resonance.',
          'clash' => 'amid dynamic turning currents that reward flexible adaptation.',
          'friction' => 'with minor undercurrents calling for diplomatic tact.',
          _ => 'resting on an even seasonal floor.',
        },
      };
      return '$godPart, $mutagenPart, $relPart';
    }

    final dashaNote = switch (profile.dashaHarmony) {
      'supportive' => 'supported by a constructive long-range planetary cycle',
      'testing' => 'tempered by a character-building planetary chapter',
      _ => 'moving through a balanced transitional chapter',
    };
    final planetPart = switch (profile.planetArchetype) {
      'jupiter_flow' => 'Jupiter expands the horizon with constructive openings and broader perspective',
      'saturn_structure' => 'Saturn emphasizes durable foundations, accountability, and long-view craftsmanship',
      'mars_drive' => 'Mars energizes decisive initiative while testing composure under friction',
      'venus_harmony' => 'Venus softens rough edges and favors reciprocity, aesthetics, and warm rapport',
      'mercury_review' => 'Mercury invites careful double-checking of agreements, timing, and shared assumptions',
      _ => 'Solar focus illuminates your core priorities with crisp visibility',
    };
    final cyclePart = switch (profile.cycleArchetype) {
      1 => 'paired with a pioneering personal cycle of fresh beginnings.',
      2 => 'paired with a cooperative cycle that rewards patience and nuance.',
      3 => 'paired with an expressive cycle favoring communication and creativity.',
      4 => 'paired with a building cycle devoted to order and reliable systems.',
      5 => 'paired with an adaptive cycle bringing welcome shifts and agility.',
      6 => 'paired with a nurturing cycle centered on care and steadfast trust.',
      7 => 'paired with a contemplative cycle favoring research and quiet insight.',
      8 => 'paired with a harvest cycle focused on tangible mastery and execution.',
      _ => 'paired with a clearing cycle ideal for completing chapters and simplifying.',
    };
    return '$planetPart, $dashaNote, $cyclePart';
  }

  @override
  String buildStrategySentence({
    required TimePeriod period,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  }) {
    final tensionLead = switch (profile.tensionState) {
      'steady_tail' => 'Supportive currents flow cleanly with minimal crosswind',
      'opportunity_wave' => 'Promising openings arrive alongside brisk currents of change',
      'quiet_build' => 'The surface pace is calm while deeper conditions mature beneath',
      _ => 'External friction and competing demands are visibly elevated',
    };
    final core = _modeHorizonCore(period, mode, lean);
    final bridge = (lean == CosmicLean.first &&
            (profile.tensionState == 'high_friction' ||
                profile.tensionState == 'quiet_build'))
        ? '; even so, '
        : (lean == CosmicLean.second && profile.tensionState == 'steady_tail')
        ? '; still, '
        : '; ';
    return '$tensionLead$bridge$core.';
  }

  String _modeHorizonCore(TimePeriod period, DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return switch (period) {
        TimePeriod.week => 'this week holds an even balance, favoring flexible pacing and small reversible steps',
        TimePeriod.month => 'this month weighs both sides evenly, rewarding pilot tests over rigid all-in choices',
        TimePeriod.quarter => 'this quarter sits at a transitional pivot where preserving optionality beats overcommitting',
        _ => 'this year balances expansion and restraint equally, inviting calibrated pacing over extremes',
      };
    }

    final first = lean == CosmicLean.first;
    final h = period.wireValue;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? switch (h) {
              'week' => 'the weekly alignment favors saying yes and setting early milestones in motion',
              'month' => 'the monthly arc backs a well-prepared affirmation to capture this constructive window',
              'quarter' => 'the quarterly horizon welcomes an affirmative launch built on clear benchmarks',
              _ => 'the annual outlook leans clearly toward embracing this path with steady discipline',
            }
          : switch (h) {
              'week' => 'the weekly alignment favors declining rushed requests so your core focus stays intact',
              'month' => 'the monthly arc advises holding back approval until murky terms become transparent',
              'quarter' => 'the quarterly horizon rewards selective restraint, saying no to diffuse commitments',
              _ => 'the annual outlook prioritizes protective boundaries, guarding energy for what truly endures',
            },
      DecisionMode.actWait => first
          ? switch (h) {
              'week' => 'weekly momentum rewards early execution on your highest-leverage priorities',
              'month' => 'monthly momentum favors turning plans into concrete weekly deliverables',
              'quarter' => 'quarterly currents support launching a deliberate roadmap with measurable checkpoints',
              _ => 'annual currents back purposeful initiative that turns preparation into lasting breakthroughs',
            }
          : switch (h) {
              'week' => 'weekly timing favors observation, refinement, and waiting for cleaner footing before finalizing',
              'month' => 'monthly timing rewards quiet preparation and strengthening fundamentals ahead of brighter windows',
              'quarter' => 'this quarter serves as a strategic staging ground where deliberate patience prevents avoidable drain',
              _ => 'this year acts as a deep foundation cycle where active preparation outperforms premature haste',
            },
      DecisionMode.advanceRetreat => first
          ? switch (h) {
              'week' => 'the week supports advancing your timeline and stepping confidently into visibility',
              'month' => 'the month favors steady upward progression backed by reliable follow-through',
              'quarter' => 'the quarter opens a disciplined expansion lane to broaden your standing',
              _ => 'the year favors ambitious long-range advancement anchored in consistent standards',
            }
          : switch (h) {
              'week' => 'the week recommends narrowing scope and clearing backlogs before pushing further',
              'month' => 'the month favors a strategic step back to reduce overload and fortify core systems',
              'quarter' => 'the quarter rewards pruning low-yield fronts to preserve endurance for what matters most',
              _ => 'the year highlights wise consolidation, protecting hard-won ground over exhausting overreach',
            },
      DecisionMode.stayGo => first
          ? switch (h) {
              'week' => 'your present lane remains steady this week for finishing what is already underway',
              'month' => 'this month rewards deepening your existing footing rather than disrupting stable routines',
              'quarter' => 'this quarter shows meaningful upside still available where you already stand',
              _ => 'this year favors deepening your roots and elevating mastery within your current foundation',
            }
          : switch (h) {
              'week' => 'this week nudges you to step outside stale habits and test a fresher route',
              'month' => 'this month supports an intentional shift toward a better-fitting environment',
              'quarter' => 'this quarter marks a natural threshold to close a capped chapter and transition smoothly',
              _ => 'this year opens a broader chapter of renewal, favoring a well-planned move toward wider horizons',
            },
      DecisionMode.keepLetGo => first
          ? switch (h) {
              'week' => 'what you are upholding still carries solid value across this week',
              'month' => 'this month supports protecting proven commitments and tending them with consistency',
              'quarter' => 'this quarter affirms preserving durable foundations rather than discarding them amid brief noise',
              _ => 'this year honors loyal stewardship of core values that compound quietly over time',
            }
          : switch (h) {
              'week' => 'this week favors releasing cluttered tasks to restore crisp mental bandwidth',
              'month' => 'this month invites gracefully letting go of commitments that have lost vitality',
              'quarter' => 'this quarter rewards deliberate simplification to make room for upcoming growth',
              _ => 'this year carries a clarifying theme of release, closing finished cycles so fresh energy can enter',
            },
      DecisionMode.commitWithdraw => first
          ? switch (h) {
              'week' => 'weekly clarity supports making clean agreements and following through decisively',
              'month' => 'monthly steadiness rewards dependable commitment and transparent shared goals',
              'quarter' => 'quarterly depth favors strategic dedication where clear accountability multiplies trust',
              _ => 'annual alignment supports wholeheartedly anchoring yourself to a worthy long-term mission',
            }
          : switch (h) {
              'week' => 'weekly signals advise keeping obligations light so you stay nimble',
              'month' => 'monthly friction suggests stepping back early from lopsided or vague expectations',
              'quarter' => 'quarterly perspective favors reclaiming bandwidth from lukewarm commitments',
              _ => 'annual wisdom prioritizes sovereign flexibility, stepping clear of draining entanglements',
            },
      DecisionMode.leftRight => first
          ? switch (h) {
              'week' => 'the week favors receptive listening and quiet observation before taking center stage',
              'month' => 'the month rewards inward synthesis and absorbing nuance from multiple perspectives',
              'quarter' => 'the quarter supports behind-the-scenes mastery over flashy outward display',
              _ => 'the year draws strength from calm receptivity, depth, and understated resilience',
            }
          : switch (h) {
              'week' => 'the week favors speaking up clearly and taking visible creative initiative',
              'month' => 'the month backs outward expression, sharing your voice, and catalyzing dialogue',
              'quarter' => 'the quarter rewards stepping into visible leadership and championing bold ideas',
              _ => 'the year amplifies outward agency, inviting you to claim a larger stage with conviction',
            },
      DecisionMode.reasonEmotion => first
          ? switch (h) {
              'week' => 'weekly clarity favors objective criteria and verifiable facts over passing moods',
              'month' => 'monthly discipline rewards structured analysis and calm methodical review',
              'quarter' => 'quarterly decisions benefit most from clear frameworks and sober evaluation',
              _ => 'annual direction rests best on lucid reasoning, evidence, and durable architecture',
            }
          : switch (h) {
              'week' => 'weekly sensitivity sharpens intuition, pointing toward what genuinely resonates',
              'month' => 'monthly warmth rewards empathy, heartfelt honesty, and human understanding',
              'quarter' => 'quarterly alignment favors choices that honor inner peace alongside practical goals',
              _ => 'annual fulfillment flows from trusting authentic resonance over rigid over-calculation',
            },
      DecisionMode.confrontAvoid => first
          ? switch (h) {
              'week' => 'this week favors candid conversation to resolve lingering friction swiftly',
              'month' => 'this month supports constructive directness that clears bottlenecks at the root',
              'quarter' => 'this quarter calls for courageous honesty to settle recurring structural tensions',
              _ => 'this year rewards facing longstanding obstacles squarely so the road ahead opens cleanly',
            }
          : switch (h) {
              'week' => 'this week favors graceful diplomacy and stepping around unnecessary petty friction',
              'month' => 'this month recommends conserving composure by declining unproductive debates',
              'quarter' => 'this quarter rewards calm strategic distance that lets heated tensions cool naturally',
              _ => 'this year favors poise over confrontation, protecting peace while navigating around friction',
            },
      DecisionMode.forwardBackward => 'pace your decisions thoughtfully across the horizon',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final unit = period.wireValue;
    return switch (profile.trajectoryShape) {
      'front_loaded' =>
        'Alignment peaks earlier in the $unit, favoring early traction followed by steady maintenance.',
      'back_loaded' =>
        'Momentum builds quietly at first and brightens notably in the latter stretch of the $unit, so use the opening phase to prepare for the peak windows below.',
      'mid_peak' =>
        'The strongest convergence sits near the midpoint of the $unit, ideal for staged preparation, focused execution, and a clean wrap-up.',
      'wave' =>
        'Energy moves in alternating waves across the $unit rather than a straight line, so pace commitments in phases around the brightest windows below.',
      _ =>
        'Currents remain remarkably consistent across the $unit, rewarding steady, disciplined follow-through from start to finish.',
    };
  }

  @override
  String buildShouldDo({
    required TimePeriod period,
    required ReadingCategory category,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  }) {
    final prefix = switch (period) {
      TimePeriod.week => 'Weekly focus: ',
      TimePeriod.month => 'Monthly focus: ',
      TimePeriod.quarter => 'Quarterly focus: ',
      _ => 'Yearly direction: ',
    };
    final core = _enMacroShouldDo['${period.wireValue}:${category.wireValue}:${lean.name}'] ??
        _enMacroShouldDo['${period.wireValue}:general:${lean.name}']!;
    final nuance = _cycleNuance(profile.cycleArchetype, mode, lean);
    return '$prefix$core $nuance';
  }

  String _cycleNuance(int cycle, DecisionMode mode, CosmicLean lean) {
    final cText = switch (cycle) {
      1 => 'A fresh starting cycle backs clean first steps',
      2 => 'A diplomatic cycle rewards patient listening',
      3 => 'An expressive cycle amplifies clear communication',
      4 => 'A structuring cycle favors repeatable discipline',
      5 => 'An adaptive cycle rewards nimble adjustments',
      6 => 'A harmonizing cycle centers steady stewardship',
      7 => 'A reflective cycle sharpens thorough verification',
      8 => 'A results-oriented cycle rewards focused execution',
      _ => 'A completing cycle favors thoughtful simplification',
    };
    final mText = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second
          ? 'so keep selective boundaries firm.'
          : 'so step openly into well-aligned openings.',
      DecisionMode.actWait => lean == CosmicLean.second
          ? 'so refine your groundwork before launching.'
          : 'so convert intent into concrete deliverables.',
      DecisionMode.advanceRetreat => lean == CosmicLean.second
          ? 'so consolidate strength before expanding.'
          : 'so press forward on your primary objective.',
      DecisionMode.stayGo => lean == CosmicLean.second
          ? 'so map out a smooth transition plan.'
          : 'so deepen mastery where you stand.',
      DecisionMode.keepLetGo => lean == CosmicLean.second
          ? 'so release outdated tasks cleanly.'
          : 'so safeguard proven pillars steadily.',
      DecisionMode.commitWithdraw => lean == CosmicLean.second
          ? 'so keep obligations light and clear.'
          : 'so honor transparent commitments fully.',
      DecisionMode.leftRight => lean == CosmicLean.second
          ? 'so share your perspective with poise.'
          : 'so gather insight quietly before speaking.',
      DecisionMode.reasonEmotion => lean == CosmicLean.second
          ? 'so trust sincere intuitive resonance.'
          : 'so anchor choices in objective criteria.',
      DecisionMode.confrontAvoid => lean == CosmicLean.second
          ? 'so de-escalate tension with calm grace.'
          : 'so address open knots with candid clarity.',
      DecisionMode.forwardBackward => 'so maintain balanced forward pacing.',
    };
    return '$cText, $mText';
  }

  @override
  String buildAvoid({
    required TimePeriod period,
    required ReadingCategory category,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  }) {
    final core = _enMacroAvoid['${period.wireValue}:${category.wireValue}:${lean.name}'] ??
        _enMacroAvoid['${period.wireValue}:general:${lean.name}']!;
    final friction = _frictionNote(profile, mode, lean);
    final modeGuard = switch (mode) {
      DecisionMode.yesNo => 'Do not let external pressure blur your yes-or-no standard',
      DecisionMode.actWait => 'Do not confuse purposeful patience with passive stalling',
      DecisionMode.advanceRetreat => 'Do not push past sustainable bandwidth or retreat from passing noise',
      DecisionMode.stayGo => 'Do not disrupt steady roots over brief restlessness',
      DecisionMode.keepLetGo => 'Do not cling to outgrown routines that drain fresh momentum',
      DecisionMode.commitWithdraw => 'Do not bind yourself to vague expectations lacking clear terms',
      DecisionMode.leftRight => 'Do not let excessive silence or rushed speech skew your poise',
      DecisionMode.reasonEmotion => 'Do not sever objective evidence from grounded intuitive awareness',
      DecisionMode.confrontAvoid => 'Do not let momentary heat escalate manageable friction',
      DecisionMode.forwardBackward => 'Do not skip calm midpoint review',
    };
    final cadence = switch (period) {
      TimePeriod.week => '(avoid crowding key choices into the final stretch of the week).',
      TimePeriod.month => '(avoid rushing early in the month and losing steady pace).',
      TimePeriod.quarter => '(avoid scattering energy across too many competing priorities).',
      _ => '(avoid abrupt mid-year pivots that break steady momentum).',
    };
    return '$core $friction $modeGuard $cadence';
  }

  String _frictionNote(MacroProfile profile, DecisionMode mode, CosmicLean lean) {
    if (profile.mercuryRetrograde &&
        (profile.horizon == 'week' || profile.horizon == 'month')) {
      return 'Double-check schedules and written details carefully to prevent avoidable miscommunication.';
    }
    return switch (profile.planetArchetype) {
      'saturn_structure' =>
        'Watch for rigid perfectionism or over-controlling minor details when steady adaptability serves better.',
      'jupiter_flow' =>
        'Guard against over-promising when optimism makes ambitious timelines feel effortless.',
      'mars_drive' =>
        'Resist reactive impatience when sudden friction tempts you to force an unready move.',
      'venus_harmony' =>
        'Avoid smoothing over important boundaries just to preserve effortless surface harmony.',
      'mercury_review' =>
        'Verify assumptions twice rather than trusting informal verbal understandings.',
      _ => lean == CosmicLean.first
          ? 'Guard against complacency when smooth traction makes details feel effortless.'
          : 'Avoid mistaking wise caution for self-doubt or total withdrawal.',
    };
  }

  @override
  String get conclusionTitle => 'HORIZON SYNTHESIS';

  @override
  String buildConclusion({
    required TimePeriod period,
    required ReadingCategory category,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required CosmicTimeAnchor anchor,
    required int variant,
  }) {
    final unit = switch (period) {
      TimePeriod.week => 'this week',
      TimePeriod.month => 'this month',
      TimePeriod.quarter => 'this quarter',
      _ => 'this year',
    };
    final convLead = switch (profile.convergence) {
      'high' =>
        'High convergence across Eastern pillars, planetary transits, and personal cycles gives $unit an unmistakably clear direction',
      'moderate' =>
        'Most chart layers across $unit align around one primary current with minor checkpoints along the way',
      _ =>
        'Multiple cross-currents meet during $unit, rewarding composed pacing over all-or-nothing swings',
    };
    final catFocus = switch (category) {
      ReadingCategory.career => 'professional standing',
      ReadingCategory.money => 'resource architecture',
      ReadingCategory.love => 'emotional depth',
      ReadingCategory.study => 'lasting mastery',
      ReadingCategory.friends => 'trusted alliances',
      ReadingCategory.general => 'overall trajectory',
      ReadingCategory.other => 'this central question',
    };
    final verdict = _conclusionVerdict(mode, lean, period);
    final compass = switch (profile.cycleArchetype) {
      1 => 'Your compass for $catFocus $unit is clean initiation around one flagship priority.',
      2 => 'Your compass for $catFocus $unit is patient dialogue and steady reciprocity.',
      3 => 'Your compass for $catFocus $unit is turning authentic expression into visible traction.',
      4 => 'Your compass for $catFocus $unit is building repeatable systems that hold under load.',
      5 => 'Your compass for $catFocus $unit is agile adaptation without losing your center.',
      6 => 'Your compass for $catFocus $unit is dependable stewardship that deepens mutual trust.',
      7 => 'Your compass for $catFocus $unit is quiet discernment and thorough verification.',
      8 => 'Your compass for $catFocus $unit is disciplined execution aimed at durable results.',
      _ => 'Your compass for $catFocus $unit is graceful simplification that clears room for renewal.',
    };
    return '$convLead: $verdict. $compass';
  }

  String _conclusionVerdict(
    DecisionMode mode,
    CosmicLean lean,
    TimePeriod period,
  ) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return 'the soundest course is flexible staging with reversible checkpoints';
    }
    final first = lean == CosmicLean.first;
    final pace = switch (period) {
      TimePeriod.week => 'timed around the brightest days ahead',
      TimePeriod.month => 'paced cleanly across each weekly checkpoint',
      TimePeriod.quarter => 'unfolded steadily month by month',
      _ => 'sustained consistently across all four seasons',
    };
    return switch (mode) {
      DecisionMode.yesNo => first
          ? 'saying yes with solid groundwork wins out $pace'
          : 'declining murky offers protects your core bandwidth $pace',
      DecisionMode.actWait => first
          ? 'deliberate action builds lasting leverage $pace'
          : 'active preparation and selective timing outperform haste $pace',
      DecisionMode.advanceRetreat => first
          ? 'measured advancement expands your standing $pace'
          : 'strategic consolidation fortifies long-term resilience $pace',
      DecisionMode.stayGo => first
          ? 'deepening your present foundation yields the richest return $pace'
          : 'charting a well-staged transition opens brighter ground $pace',
      DecisionMode.keepLetGo => first
          ? 'protecting proven pillars compounds steady value $pace'
          : 'releasing spent obligations restores crisp momentum $pace',
      DecisionMode.commitWithdraw => first
          ? 'transparent commitment anchors enduring trust $pace'
          : 'keeping obligations light preserves vital autonomy $pace',
      DecisionMode.leftRight => first
          ? 'calm observation and inner depth provide the sharper edge $pace'
          : 'clear outward voice and visible leadership carry the day $pace',
      DecisionMode.reasonEmotion => first
          ? 'lucid analysis and verifiable standards hold firmest $pace'
          : 'honest intuition and inner alignment guide truest $pace',
      DecisionMode.confrontAvoid => first
          ? 'candid, constructive dialogue untangles old knots cleanly $pace'
          : 'graceful composure and tactical distance preserve peace $pace',
      DecisionMode.forwardBackward => 'steady calibrated pacing serves best $pace',
    };
  }
}

const Map<String, String> _enMacroShouldDo = <String, String>{
  'week:career:first': 'Lock in your top two deliverables early in the week and align expectations swiftly with collaborators.',
  'week:career:second': 'Close lingering tasks cleanly across the week and audit workflows before taking on fresh load.',
  'week:career:balanced': 'Maintain a calm weekly cadence that separates urgent noise from genuinely strategic work.',
  'week:money:first': 'Map out weekly resource allocations clearly and prioritize durable utility over impulse.',
  'week:money:second': 'Keep weekly spending disciplined and hold an extra buffer while details clarify.',
  'week:money:balanced': 'Review recurring weekly commitments calmly and expand outlays only where terms are clear.',
  'week:love:first': 'Carve out unhurried quality time this week for warm, honest conversation.',
  'week:love:second': 'Offer gentle breathing room and listen deeply without forcing immediate resolutions.',
  'week:love:balanced': 'Stay attentive to natural emotional rhythms across the week through small steady gestures.',
  'week:study:first': 'Block focused study intervals across the week and apply new insights immediately.',
  'week:study:second': 'Consolidate core fundamentals this week instead of stacking unfamiliar topics.',
  'week:study:balanced': 'Alternate active reading with concise weekly summaries to sharpen retention.',
  'week:friends:first': 'Reach out proactively to uplifting peers and exchange fresh perspectives this week.',
  'week:friends:second': 'Favor a few meaningful conversations over a packed social calendar.',
  'week:friends:balanced': 'Keep weekly social exchanges warm, attentive, and grounded in mutual respect.',
  'week:general:first': 'Anchor the week around one clear priority and build early completion momentum.',
  'week:general:second': 'Lighten your weekly schedule slightly to clear clutter and restore mental clarity.',
  'week:general:balanced': 'Build generous breathing room into your week so plans adapt smoothly.',
  'week:other:first': 'Take one grounded, verifiable step early in the week to test real feedback.',
  'week:other:second': 'Gather balanced perspectives across the week before locking in a final call.',
  'week:other:balanced': 'Compare both options calmly on paper this week and note which feels steadier.',

  'month:career:first': 'Drive one flagship professional milestone across the month and propose practical improvements.',
  'month:career:second': 'Elevate craft quality, document core standards, and absorb candid feedback throughout the month.',
  'month:career:balanced': 'Structure monthly progress into clear checkpoints so adjustments stay smooth.',
  'month:money:first': 'Organize monthly budgets around lasting goals and favor transparent, well-tested resource plans.',
  'month:money:second': 'Trim recurring leaks across the month and fortify reserves before new outlays.',
  'month:money:balanced': 'Track weekly resource flow across the month to preserve steady flexibility.',
  'month:love:first': 'Plan thoughtful shared moments across the month and voice sincere appreciation openly.',
  'month:love:second': 'Rebuild quiet trust through consistent care and gently untangle unspoken assumptions.',
  'month:love:balanced': 'Balance personal space with dependable emotional presence throughout the month.',
  'month:study:first': 'Target one concrete skill milestone this month and sustain weekly practice sessions.',
  'month:study:second': 'Go deep on a single foundational topic this month until understanding feels effortless.',
  'month:study:balanced': 'Pair structured theory with practical weekly exercises to track real mastery.',
  'month:friends:first': 'Engage with communities that share your values this month and lead with generosity.',
  'month:friends:second': 'Nurture your most trusted inner circle while maintaining polite boundaries elsewhere.',
  'month:friends:balanced': 'Keep steady warmth in social ties while staying objective amid group dynamics.',
  'month:general:first': 'Dedicate the month to one defining theme and channel prime energy toward visible progress.',
  'month:general:second': 'Use this month to declutter routines, simplify obligations, and recharge stamina.',
  'month:general:balanced': 'Balance purposeful output with restorative pauses and recalibrate at mid-month.',
  'month:other:first': 'Run a structured month-long test to gather reliable real-world clarity on this matter.',
  'month:other:second': 'Observe unfolding conditions patiently across the month and prepare a solid fallback plan.',
  'month:other:balanced': 'View this question across the full monthly horizon rather than isolated moments.',

  'quarter:career:first': 'Launch a defining quarterly initiative and cultivate strong cross-team alignment to scale impact.',
  'quarter:career:second': 'Use this quarter to sharpen core skills, streamline operations, and stage your next leap.',
  'quarter:career:balanced': 'Run a two-track quarter that safeguards core output while exploring one vetted frontier.',
  'quarter:money:first': 'Build a disciplined quarterly resource framework centered on steady, verifiable growth.',
  'quarter:money:second': 'Tighten risk safeguards across the quarter and audit long-running resource commitments.',
  'quarter:money:balanced': 'Separate core stability reserves from flexible seasonal budgets across the quarter.',
  'quarter:love:first': 'Deepen emotional security through consistent follow-through and shared future vision.',
  'quarter:love:second': 'Hold patient space for healing conversations so warmth matures at an unhurried pace.',
  'quarter:love:balanced': 'Honor individual rhythms while cultivating steady mutual care across the season.',
  'quarter:study:first': 'Complete a structured course or research project this quarter to raise your benchmark.',
  'quarter:study:second': 'Establish steady study discipline, revisit classic foundations, and seek seasoned guidance.',
  'quarter:study:balanced': 'Blend deep inquiry with hands-on synthesis across the quarter for durable skill.',
  'quarter:friends:first': 'Cultivate high-trust alliances this quarter grounded in candor and shared purpose.',
  'quarter:friends:second': 'Simplify draining social obligations so energy flows toward genuine companions.',
  'quarter:friends:balanced': 'Build collaborative bridges with warmth while respecting clear personal limits.',
  'quarter:general:first': 'Shape a clear seasonal transition around three high-value quarterly milestones.',
  'quarter:general:second': 'Treat this quarter as a restorative staging season that clears space for future lift.',
  'quarter:general:balanced': 'Align effort with the seasonal pace to sustain both vitality and clarity.',
  'quarter:other:first': 'Map a phased quarterly resolution that moves this question steadily toward closure.',
  'quarter:other:second': 'Break this situation into manageable layers across the quarter instead of forcing speed.',
  'quarter:other:balanced': 'Test each assumption calmly across the quarter before committing to major shifts.',

  'year:career:first': 'Anchor the year to a clear signature direction and concentrate effort on reputation-building work.',
  'year:career:second': 'Treat this year as a mastery cycle that deepens capability and fortifies long-term standing.',
  'year:career:balanced': 'Build a resilient dual-pillar strategy across the year pairing steady craft with selective growth.',
  'year:money:first': 'Design a transparent annual resource architecture favoring compounding stability and clear buffers.',
  'year:money:second': 'Place structural resilience first across the year through steady saving and strict selectivity.',
  'year:money:balanced': 'Balance prudent long-range stewardship with thoughtful capability building throughout the year.',
  'year:love:first': 'Cultivate enduring affection through steady reliability and shared values across every season.',
  'year:love:second': 'Use this year to clarify heartfelt needs, heal older patterns, and nurture inner steadiness.',
  'year:love:balanced': 'Sustain patient kindness and open dialogue across the year so bonds deepen naturally.',
  'year:study:first': 'Commit the year to mastering one transformative capability with consistent depth.',
  'year:study:second': 'Strengthen foundational thinking through patient reading and disciplined long-term practice.',
  'year:study:balanced': 'Unite systematic study with real-world application across the year to widen perspective.',
  'year:friends:first': 'Build an energizing circle of principled peers who elevate mutual growth all year.',
  'year:friends:second': 'Choose depth over breadth in social ties while protecting calm personal boundaries.',
  'year:friends:balanced': 'Tend enduring friendships with integrity while welcoming aligned new connections.',
  'year:general:first': 'Organize the year around one unifying theme that channels effort into lasting value.',
  'year:general:second': 'Frame this year as a season of deep roots, purposeful simplification, and renewed vigor.',
  'year:general:balanced': 'Pace ambition evenly across all four quarters, adjusting gently as real clarity emerges.',
  'year:other:first': 'Turn this open question into a deliberate multi-stage journey across the coming year.',
  'year:other:second': 'Grant this matter room to ripen naturally across the seasons instead of forcing haste.',
  'year:other:balanced': 'Hold the long annual view so your choice protects lasting serenity.',
};

const Map<String, String> _enMacroAvoid = <String, String>{
  'week:career:first': 'Overloading the week with side requests that dilute focus on priority milestones.',
  'week:career:second': 'Promising tight weekly turnarounds before dependencies are truly aligned.',
  'week:career:balanced': 'Reshuffling weekly priorities midstream until several tracks stall unfinished.',
  'week:money:first': 'Letting brief optimism push weekly outlays past your planned boundary.',
  'week:money:second': 'Committing substantial resources mid-week without verifying key details first.',
  'week:money:balanced': 'Ignoring small recurring leaks that quietly skew your weekly balance.',
  'week:love:first': 'Pushing emotional pacing too fast when warmth needs space to unfold naturally.',
  'week:love:second': 'Withdrawing into tense silence or over-reading minor remarks this week.',
  'week:love:balanced': 'Letting busy schedules crowd out attentive presence for loved ones.',
  'week:study:first': 'Spreading weekly attention across too many sources until retention blurs.',
  'week:study:second': 'Postponing practice until late in the week and exhausting your focus.',
  'week:study:balanced': 'Skimming material passively without synthesizing core takeaways.',
  'week:friends:first': 'Overbooking social plans this week beyond your true energy reserve.',
  'week:friends:second': 'Getting pulled into idle gossip or draining comparisons.',
  'week:friends:balanced': 'Hesitating to voice gentle boundaries in group plans this week.',
  'week:general:first': 'Forcing rapid outcomes before early groundwork settles.',
  'week:general:second': 'Imposing harsh perfectionism during a week meant for steady recalibration.',
  'week:general:balanced': 'Allowing minor distractions to fragment your weekly rhythm.',
  'week:other:first': 'Locking in a verdict this week after hearing only one angle.',
  'week:other:second': 'Circling in private worry instead of mapping clear criteria.',
  'week:other:balanced': 'Letting noisy outside opinions override your own calm judgment.',

  'month:career:first': 'Growing casual about quality checks just because monthly traction feels smooth.',
  'month:career:second': 'Forcing unready leaps this month out of impatience with others’ speed.',
  'month:career:balanced': 'Letting reactive tasks consume the month without concrete milestones.',
  'month:money:first': 'Relaxing budget discipline this month in pursuit of short-lived shine.',
  'month:money:second': 'Chasing flashy proposals before vetting long-term durability.',
  'month:money:balanced': 'Waiting until month-end to inspect budget drift.',
  'month:love:first': 'Assuming closeness runs on autopilot while busyness fills the month.',
  'month:love:second': 'Carrying external work stress straight into tender personal moments.',
  'month:love:balanced': 'Sending mixed signals that leave expectations foggy across the month.',
  'month:study:first': 'Setting an oversized monthly syllabus that triggers mid-month burnout.',
  'month:study:second': 'Abandoning tough sections early instead of breaking them into steady steps.',
  'month:study:balanced': 'Studying only on sporadic inspiration and losing monthly continuity.',
  'month:friends:first': 'Placing rapid trust in casual promises before seeing consistent actions.',
  'month:friends:second': 'Shutting out genuine goodwill because of outdated assumptions.',
  'month:friends:balanced': 'Stretching yourself thin trying to please every social circle.',
  'month:general:first': 'Launching too many parallel goals this month and thinning impact.',
  'month:general:second': 'Judging a quiet rebuilding month as stagnation rather than preparation.',
  'month:general:balanced': 'Skipping a mid-month check-in while subtle imbalances accumulate.',
  'month:other:first': 'Acting on fleeting excitement without preparing practical support.',
  'month:other:second': 'Stalling indefinitely until momentum slips away passively.',
  'month:other:balanced': 'Demanding complete certainty from outside before setting personal standards.',

  'quarter:career:first': 'Opening too many ambitious fronts in one quarter while core bandwidth thins.',
  'quarter:career:second': 'Triggering sweeping workplace shifts without a grounded transition bridge.',
  'quarter:career:balanced': 'Keeping clunky workflows all quarter simply to avoid short-term adjustment.',
  'quarter:money:first': 'Trading structural safety for rapid quarterly gains with thin backing.',
  'quarter:money:second': 'Binding resources to vague arrangements that strain quarterly resilience.',
  'quarter:money:balanced': 'Neglecting seasonal buffers that keep quarterly plans flexible.',
  'quarter:love:first': 'Brushing aside small emotional cues until quiet distance widens over the quarter.',
  'quarter:love:second': 'Reacting defensively when warmth calls for patient understanding.',
  'quarter:love:balanced': 'Letting comfortable routine dull attentive appreciation across the season.',
  'quarter:study:first': 'Chasing credentials in bulk this quarter while practical mastery lags.',
  'quarter:study:second': 'Struggling in isolation instead of welcoming experienced mentorship.',
  'quarter:study:balanced': 'Switching study tracks mid-quarter before depth can compound.',
  'quarter:friends:first': 'Over-expecting from brand-new alliances before reliability is proven.',
  'quarter:friends:second': 'Keeping draining social ties active all quarter out of habit.',
  'quarter:friends:balanced': 'Letting prized friendships fade through prolonged neglect.',
  'quarter:general:first': 'Sprinting nonstop across the quarter without scheduled recovery.',
  'quarter:general:second': 'Growing discouraged by gradual progress while solid foundations form.',
  'quarter:general:balanced': 'Drifting through busy months without one unifying quarterly anchor.',
  'quarter:other:first': 'Dismissing early warning signs because initial optimism felt strong.',
  'quarter:other:second': 'Carrying diffuse worry all quarter instead of separating what is actionable.',
  'quarter:other:balanced': 'Waiting passively for circumstances to shift without adjusting approach.',

  'year:career:first': 'Resting on early-year wins while neglecting long-term capability upgrades.',
  'year:career:second': 'Making abrupt career turns in brief frustration without solid staging.',
  'year:career:balanced': 'Wearing too many scattered hats all year until your core edge blurs.',
  'year:money:first': 'Overextending resource plans in haste beyond sustainable stewardship.',
  'year:money:second': 'Concentrating resources into unverified bets or dropping steady saving habits.',
  'year:money:balanced': 'Skipping quarterly reviews until annual resource goals drift off course.',
  'year:love:first': 'Taking lasting warmth for granted instead of tending connection thoughtfully.',
  'year:love:second': 'Letting old guardedness block fresh sincerity throughout the year.',
  'year:love:balanced': 'Postponing honest talks about shared values until small gaps linger all year.',
  'year:study:first': 'Overstuffing your annual learning agenda until depth gives way to fatigue.',
  'year:study:second': 'Underestimating quiet consistent practice while waiting for sudden breakthroughs.',
  'year:study:balanced': 'Collecting theory all year without testing insights in real projects.',
  'year:friends:first': 'Expanding social reach indiscriminately without honoring shared integrity.',
  'year:friends:second': 'Clinging to outgrown social dynamics that weigh on peace of mind.',
  'year:friends:balanced': 'Allowing hectic seasons to interrupt care for lifelong allies.',
  'year:general:first': 'Chasing short-term intensity at the expense of lasting health and calm.',
  'year:general:second': 'Comparing a deep root-building year against others’ visible sprint.',
  'year:general:balanced': 'Coasting on stale habits without periodic strategic reflection.',
  'year:other:first': 'Forcing life-shaping choices under external pressure before inner readiness.',
  'year:other:second': 'Letting fear of missteps freeze worthwhile growth across the year.',
  'year:other:balanced': 'Letting unresolved questions drain energy all year without clear review dates.',
};
