import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted Spanish VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`).
class MacroCopyEs extends MacroCopyPack {
  const MacroCopyEs();

  @override
  AppLocale get locale => AppLocale.spanish;

  String _season(int idx) => switch (idx % 4) {
    0 => 'el impulso estacional de la primavera',
    1 => 'la plenitud estacional del verano',
    2 => 'la cosecha y depuración del otoño',
    _ => 'la calma estructurada del invierno',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => 'A lo largo de esta semana',
      TimePeriod.month => 'Durante este mes',
      TimePeriod.quarter => 'A lo largo de este trimestre',
      TimePeriod.year => 'En el horizonte de este año',
      _ => 'En este ciclo',
    };
    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.moonPhaseText != null
          ? 'bajo el ritmo semanal de ${anchor.moonPhaseText}'
          : 'bajo el pulso planetario de la semana',
      TimePeriod.month => 'bajo el tránsito solar mensual',
      TimePeriod.quarter => 'a través de ${_season(profile.seasonIndex)}',
      TimePeriod.year => 'bajo el ciclo anual de Júpiter y Saturno',
      _ => 'bajo el tránsito planetario vigente',
    };
    final cat = switch (anchor.category) {
      ReadingCategory.career => 'en tu trayectoria profesional',
      ReadingCategory.love => 'en la hondura afectiva',
      ReadingCategory.money => 'en la administración de recursos',
      ReadingCategory.study => 'en tu formación y aprendizaje',
      ReadingCategory.friends => 'en tus alianzas y amistades',
      ReadingCategory.general => 'para tu rumbo general',
      ReadingCategory.other => 'ante la cuestión que contemplas',
    };
    final sign = anchor.zodiacText;
    final inter = switch (anchor.lean) {
      CosmicLean.first => sign != null
          ? 'la geometría planetaria respalda con claridad tu temple de $sign'
          : 'la geometría planetaria respalda con claridad tu iniciativa',
      CosmicLean.second => sign != null
          ? 'el tránsito invita a tu temple de $sign a priorizar calma y método'
          : 'el tránsito invita a priorizar calma, método y selección cuidadosa',
      CosmicLean.balanced => sign != null
          ? 'las corrientes celestes y tu temple de $sign descansan en equilibrio sereno'
          : 'las corrientes celestes descansan en equilibrio sereno',
    };
    return '$pfx, $transit, $cat, $inter.';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    final planet = switch (profile.planetArchetype) {
      'jupiter_flow' => 'Júpiter amplía la perspectiva con aperturas fértiles y mayor confianza',
      'saturn_structure' => 'Saturno acentúa la disciplina, el orden y las bases duraderas',
      'mars_drive' => 'Marte despierta empuje decidido mientras pone a prueba tu temple bajo presión',
      'venus_harmony' => 'Venus suaviza asperezas y favorece acuerdos cordiales y reciprocidad',
      'mercury_review' => 'Mercurio pide revisar con lupa plazos, mensajes y compromisos escritos',
      _ => 'El pulso solar ilumina con nitidez tus prioridades esenciales',
    };
    final cycle = switch (profile.cycleArchetype) {
      1 => 'en sintonía con un ciclo personal de inicios firmes.',
      2 => 'en sintonía con un ciclo de cooperación y escucha paciente.',
      3 => 'en sintonía con un ciclo expresivo favorable al diálogo creativo.',
      4 => 'en sintonía con un ciclo constructor centrado en el método.',
      5 => 'en sintonía con un ciclo dinámico que premia la adaptabilidad.',
      6 => 'en sintonía con un ciclo de cuidado y confianza sostenida.',
      7 => 'en sintonía con un ciclo reflexivo ideal para verificar con calma.',
      8 => 'en sintonía con un ciclo de cosecha orientado a resultados tangibles.',
      _ => 'en sintonía con un ciclo de cierre que invita a simplificar.',
    };
    return '$planet, $cycle';
  }

  @override
  String buildStrategySentence({
    required TimePeriod period,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  }) {
    final tension = switch (profile.tensionState) {
      'steady_tail' => 'Las corrientes de apoyo fluyen con serenidad y escasa fricción',
      'opportunity_wave' => 'Las aperturas prometedoras llegan junto a olas de cambio vivo',
      'quiet_build' => 'La superficie avanza despacio mientras maduran condiciones más hondas',
      _ => 'Las tensiones externas y demandas cruzadas exigen mayor pulso',
    };
    final scope = switch (period) {
      TimePeriod.week => 'a escala semanal',
      TimePeriod.month => 'a escala mensual',
      TimePeriod.quarter => 'a escala trimestral',
      _ => 'en perspectiva anual',
    };
    return '$tension; $scope, ${_modeText(mode, lean)}.';
  }

  String _modeText(DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return 'ambas rutas pesan por igual, por lo que conviene mantener flexibilidad y validar por etapas';
    }
    final first = lean == CosmicLean.first;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? 'el mapa favorece responder con apertura y activar los primeros hitos'
          : 'conviene declinar propuestas apresuradas para proteger tu foco central',
      DecisionMode.actWait => first
          ? 'pasar del borrador a una ejecución ordenada multiplicará tu impulso'
          : 'esperar con preparación activa evitará desgastes innecesarios',
      DecisionMode.advanceRetreat => first
          ? 'avanzar con paso firme ampliará tu margen de logro'
          : 'replegar el alcance a tiempo fortalecerá tu retaguardia',
      DecisionMode.stayGo => first
          ? 'profundizar en tu terreno actual aún ofrece frutos valiosos'
          : 'preparar una transición ordenada abrirá un horizonte más acorde contigo',
      DecisionMode.keepLetGo => first
          ? 'resguardar lo construido con constancia confirmará su solidez'
          : 'soltar cargas agotadas devolverá aire y claridad a tu agenda',
      DecisionMode.commitWithdraw => first
          ? 'establecer acuerdos claros afianzará alianzas duraderas'
          : 'aligerar ataduras difusas conservará tu libertad de maniobra',
      DecisionMode.leftRight => first
          ? 'la observación serena y la escucha atenta aportarán mayor lucidez'
          : 'expresar tu postura con claridad abrirá conversaciones fecundas',
      DecisionMode.reasonEmotion => first
          ? 'apoyarte en criterios objetivos brindará la brújula más fiable'
          : 'atender tu intuición serena revelará el camino más armónico',
      DecisionMode.confrontAvoid => first
          ? 'abordar el asunto de frente y con respeto disolverá trabas antiguas'
          : 'tomar distancia diplomática evitará roces estériles',
      DecisionMode.forwardBackward => 'regula el paso con templanza y visión clara',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final u = switch (period) {
      TimePeriod.week => 'la semana',
      TimePeriod.month => 'el mes',
      TimePeriod.quarter => 'el trimestre',
      _ => 'el año',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' => 'La sintonía brilla antes en $u, ideal para encarrilar lo esencial al inicio y sostener el pulso al cierre.',
      'back_loaded' => 'El impulso madura despacio al principio y despunta con claridad en la segunda mitad de $u; aprovecha las ventanas favorables abajo.',
      'mid_peak' => 'El punto más fértil se concentra hacia la mitad de $u, perfecto para preparar primero y ejecutar con precisión en ese tramo.',
      'wave' => 'La energía oscila en oleadas durante $u, por lo que dosificar metas alrededor de los momentos más claros abajo rendirá mejor.',
      _ => 'El pulso se mantiene notablemente estable durante $u, premiando la constancia serena de principio a fin.',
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
      TimePeriod.week => 'Enfoque semanal: ',
      TimePeriod.month => 'Visión del mes: ',
      TimePeriod.quarter => 'Horizonte trimestral: ',
      _ => 'Rumbo anual: ',
    };
    final u = switch (period) {
      TimePeriod.week => 'esta semana',
      TimePeriod.month => 'este mes',
      TimePeriod.quarter => 'este trimestre',
      _ => 'este año',
    };
    final stance = switch (lean) {
      CosmicLean.first => 'con iniciativa decidida',
      CosmicLean.second => 'con cautela constructiva',
      CosmicLean.balanced => 'con pulso equilibrado',
    };
    final domain = switch (category) {
      ReadingCategory.career => 'Avanza $stance $u concentrando esfuerzo en tus hitos profesionales de mayor impacto.',
      ReadingCategory.money => 'Ordena tus recursos $stance $u priorizando presupuestos transparentes y reservas sólidas.',
      ReadingCategory.love => 'Cultiva el afecto $stance $u mediante escucha genuina y acuerdos emocionales claros.',
      ReadingCategory.study => 'Impulsa tu aprendizaje $stance $u combinando bases firmes con práctica constante.',
      ReadingCategory.friends => 'Fortalece tus vínculos $stance $u cuidando amistades afines y límites sanos.',
      ReadingCategory.general => 'Dirige tu agenda $stance $u alrededor de un propósito central bien definido.',
      ReadingCategory.other => 'Aborda esta inquietud $stance $u contrastando hechos reales en cada paso.',
    };
    final cyc = switch (profile.cycleArchetype) {
      1 => 'Tu ciclo de apertura respalda dar el primer paso limpio',
      2 => 'Tu ciclo de armonía premia la escucha paciente',
      3 => 'Tu ciclo creativo favorece comunicar ideas con frescura',
      4 => 'Tu ciclo estructurador pide método y disciplina serena',
      5 => 'Tu ciclo de cambio recompensa la flexibilidad ágil',
      6 => 'Tu ciclo protector valora la constancia y el cuidado',
      7 => 'Tu ciclo analítico invita a comprobar cada detalle',
      8 => 'Tu ciclo de logros apoya metas concretas y medibles',
      _ => 'Tu ciclo de cierre aconseja depurar lo superfluo',
    };
    final mStep = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second ? 'manteniendo límites claros.' : 'aceptando las puertas mejor alineadas.',
      DecisionMode.actWait => lean == CosmicLean.second ? 'madurando bien cada base.' : 'pasando a la acción ordenada.',
      DecisionMode.advanceRetreat => lean == CosmicLean.second ? 'consolidando primero lo logrado.' : 'ganando terreno con paso firme.',
      DecisionMode.stayGo => lean == CosmicLean.second ? 'trazando una transición serena.' : 'profundizando tu raíz actual.',
      DecisionMode.keepLetGo => lean == CosmicLean.second ? 'soltando tareas sin vigencia.' : 'cuidando tus pilares probados.',
      DecisionMode.commitWithdraw => lean == CosmicLean.second ? 'conservando compromisos ligeros.' : 'honrando acuerdos transparentes.',
      DecisionMode.leftRight => lean == CosmicLean.second ? 'compartiendo tu voz con temple.' : 'observando antes de intervenir.',
      DecisionMode.reasonEmotion => lean == CosmicLean.second ? 'escuchando tu resonancia serena.' : 'apoyándote en hechos verificables.',
      DecisionMode.confrontAvoid => lean == CosmicLean.second ? 'disolviendo roces con tacto.' : 'hablando claro para destrabar el fondo.',
      DecisionMode.forwardBackward => 'sosteniendo un ritmo constante.',
    };
    return '$prefix$domain $cyc, $mStep';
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
    final u = switch (period) {
      TimePeriod.week => 'esta semana',
      TimePeriod.month => 'este mes',
      TimePeriod.quarter => 'este trimestre',
      _ => 'este año',
    };
    final trap = switch (category) {
      ReadingCategory.career => 'Saturar $u con tareas secundarias que resten calidad a lo prioritario.',
      ReadingCategory.money => 'Relajar el control de tus recursos $u por impulsos pasajeros.',
      ReadingCategory.love => 'Guardar silencios tensos o suposiciones sin dialogar durante $u.',
      ReadingCategory.study => 'Saltar entre demasiados temas $u sin consolidar lo aprendido.',
      ReadingCategory.friends => 'Comprometerte socialmente por encima de tu energía real $u.',
      ReadingCategory.general => 'Abrir demasiados frentes a la vez $u sin un eje claro.',
      ReadingCategory.other => 'Tomar decisiones definitivas $u con información incompleta.',
    };
    final fric = profile.mercuryRetrograde &&
            (period == TimePeriod.week || period == TimePeriod.month)
        ? 'Revisa con cuidado fechas y mensajes para evitar malentendidos.'
        : profile.planetArchetype == 'saturn_structure'
        ? 'Cuida que la exigencia excesiva no bloquee el avance constante.'
        : 'No descuides las revisiones intermedias del proceso.';
    final mWarn = switch (mode) {
      DecisionMode.yesNo => 'No dejes que la prisa ajena nuble tu criterio de aceptación',
      DecisionMode.actWait => 'No confundas la espera serena con la postergación pasiva',
      DecisionMode.advanceRetreat => 'No fuerces el paso más allá de tu resistencia real',
      DecisionMode.stayGo => 'No alteres bases firmes por una inquietud pasajera',
      DecisionMode.keepLetGo => 'No te aferres a inercias que ya perdieron vigencia',
      DecisionMode.commitWithdraw => 'No asumas promesas difusas que desgasten tu calma',
      DecisionMode.leftRight => 'No pierdas el equilibrio entre observar y expresar tu postura',
      DecisionMode.reasonEmotion => 'No separes por completo el análisis objetivo de tu sentir',
      DecisionMode.confrontAvoid => 'No dejes que el impulso agrande roces manejables',
      DecisionMode.forwardBackward => 'No pierdas el pulso de tu propio plan',
    };
    final cadence = switch (period) {
      TimePeriod.week => '(evita acumular decisiones clave al cierre de la semana).',
      TimePeriod.month => '(evita apresurarte al inicio y perder ritmo a mitad de mes).',
      TimePeriod.quarter => '(evita dispersar tus recursos en demasiados frentes).',
      _ => '(evita cambios bruscos de rumbo que corten el impulso anual).',
    };
    return '$trap $fric $mWarn $cadence';
  }

  @override
  String get conclusionTitle => 'SÍNTESIS DEL CICLO';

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
    final u = switch (period) {
      TimePeriod.week => 'esta semana',
      TimePeriod.month => 'este mes',
      TimePeriod.quarter => 'este trimestre',
      _ => 'este año',
    };
    final conv = switch (profile.convergence) {
      'high' => 'La alta convergencia entre tus ciclos planetarios, pilares temporales y ritmo personal traza un rumbo muy claro para $u',
      'moderate' => 'La mayoría de las capas de tu carta en $u apuntan hacia un mismo eje central con ajustes puntuales',
      _ => 'En $u confluyen impulsos de apertura y pruebas de temple, por lo que dosificar el esfuerzo será decisivo',
    };
    final cat = switch (category) {
      ReadingCategory.career => 'tu proyección profesional',
      ReadingCategory.money => 'la salud de tus recursos',
      ReadingCategory.love => 'tu armonía afectiva',
      ReadingCategory.study => 'tu crecimiento intelectual',
      ReadingCategory.friends => 'tus alianzas personales',
      ReadingCategory.general => 'tu dirección vital',
      ReadingCategory.other => 'la decisión que hoy maduras',
    };
    final mNote = _modeText(mode, lean);
    final cyc = switch (profile.cycleArchetype) {
      1 => 'Tu brújula para $cat en $u es iniciar con foco limpio y sin dispersión.',
      2 => 'Tu brújula para $cat en $u es escuchar con templanza y construir consenso.',
      3 => 'Tu brújula para $cat en $u es convertir tu creatividad en avances concretos.',
      4 => 'Tu brújula para $cat en $u es sostener orden, método y bases firmes.',
      5 => 'Tu brújula para $cat en $u es adaptarte con agilidad sin perder el centro.',
      6 => 'Tu brújula para $cat en $u es cuidar los acuerdos con lealtad constante.',
      7 => 'Tu brújula para $cat en $u es verificar con serenidad antes de cerrar tratos.',
      8 => 'Tu brújula para $cat en $u es concentrarte en resultados medibles y duraderos.',
      _ => 'Tu brújula para $cat en $u es simplificar lo cumplido para abrir paso a lo nuevo.',
    };
    return '$conv: $mNote. $cyc';
  }
}
