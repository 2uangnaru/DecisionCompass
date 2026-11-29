import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted Korean VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`).
class MacroCopyKo extends MacroCopyPack {
  const MacroCopyKo();

  @override
  AppLocale get locale => AppLocale.korean;

  String _season(int idx) => switch (idx % 4) {
    0 => '봄의 발아 절기',
    1 => '여름의 확장 절기',
    2 => '가을의 결실 절기',
    _ => '겨울의 내실 절기',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => '이번 주 흐름',
      TimePeriod.month => '이번 달 흐름',
      TimePeriod.quarter => '이번 분기 흐름',
      TimePeriod.year => '올해의 큰 흐름',
      _ => '현재 주기',
    };
    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.dayText != null ? '${anchor.dayText}에서 열리는 ' : '',
      TimePeriod.month => anchor.monthText != null ? '${anchor.monthText} ' : '',
      TimePeriod.quarter => anchor.monthText != null
          ? '${_season(profile.seasonIndex)}와 ${anchor.monthText}이 맞물리는 '
          : '${_season(profile.seasonIndex)}의 ',
      TimePeriod.year => () {
          final yr = anchor.yearText != null ? '${anchor.yearText} ' : '';
          return (profile.decadePillar != null && profile.decadePillar!.isNotEmpty)
              ? '$yr대운과 호응하는 '
              : yr;
        }(),
      _ => '',
    };
    final cat = switch (anchor.category) {
      ReadingCategory.career => '일과 진로의 영역에서',
      ReadingCategory.love => '마음과 정서적 교감에서',
      ReadingCategory.money => '자원과 예산 운용에서',
      ReadingCategory.study => '배움과 역량 강화에서',
      ReadingCategory.friends => '대인 신뢰와 교류에서',
      ReadingCategory.general => '전반적인 방향성에서',
      ReadingCategory.other => '현재 마주한 고민에서',
    };
    final elem = anchor.elementText;
    final inter = switch (anchor.lean) {
      CosmicLean.first => elem != null
          ? '시운이 상생하며 당신의 $elem을 든든히 뒷받침합니다'
          : '시운이 조화롭게 당신의 전진을 뒷받침합니다',
      CosmicLean.second => elem != null
          ? '시운은 당신의 $elem에 차분한 내실과 신중한 선별을 권합니다'
          : '시운은 차분한 내실과 신중한 선별을 권합니다',
      CosmicLean.balanced => elem != null
          ? '시운과 당신의 $elem이 균형점에 놓여 고른 판단을 돕습니다'
          : '주변 기운이 균형점에 놓여 고른 판단을 돕습니다',
    };
    return '$transit$pfx, $cat $inter.';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    final god = switch (profile.dominantTenGod) {
      'wealth' => '명식에서 실속과 자원 관리의 기운이 두드러져 실질적 성과에 초점이 맞춰집니다',
      'authority' => '명식에서 책임과 위상의 기운이 강해져 체계적인 리더십과 인내가 시험대에 오릅니다',
      'output' => '명식에서 창의와 표현의 기운이 살아나 새로운 시도가 자연스럽게 힘을 얻습니다',
      'resource' => '명식에서 학문과 조력의 기운이 깊어져 내실을 다지고 귀한 조언을 얻기 좋습니다',
      _ => '명식에서 주체성과 협업의 기운이 선명해져 건강한 경계와 역할 분담이 핵심이 됩니다',
    };
    final mut = switch (profile.ziWeiMutagen) {
      'lu' => '핵심 궁에 순풍 같은 기운이 열려',
      'quan' => '핵심 궁에 주도력을 높이는 힘이 실려',
      'ke' => '핵심 궁에 명쾌함과 투명한 소통의 빛이 더해져',
      _ => '핵심 궁에 세밀한 점검이 필요한 매듭이 비쳐',
    };
    final rel = switch (profile.branchRelation) {
      'combination' => '지지의 합이 전체 전개를 부드럽게 이어줍니다.',
      'clash' => '변화의 기운이 움직이므로 유연한 대응이 빛을 발합니다.',
      'friction' => '작은 마찰을 미리 다독일수록 흐름이 매끄러워집니다.',
      _ => '안정된 지반 위에서 차분히 속도를 조절할 수 있습니다.',
    };
    return '$god. $mut $rel';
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
      'steady_tail' => '지지 기반이 안정적이고 외부 저항이 크지 않습니다',
      'opportunity_wave' => '열린 기회와 함께 빠른 변화의 파도가 동반됩니다',
      'quiet_build' => '겉으로는 고요하지만 아래에서 기반이 천천히 여물고 있습니다',
      _ => '외부 변수와 피로도가 다소 높아지기 쉬운 구간입니다',
    };
    final scope = switch (period) {
      TimePeriod.week => '이번 주 전략으로는',
      TimePeriod.month => '이번 달 운영으로는',
      TimePeriod.quarter => '이번 분기 설계로는',
      _ => '올해 큰 방향으로는',
    };
    return '$tension. $scope ${_modeText(mode, lean)}.';
  }

  String _modeText(DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return '양측 무게가 비슷하므로 유연한 여지를 남기고 단계적으로 검증하는 편이 현명합니다';
    }
    final first = lean == CosmicLean.first;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? '긍정적으로 수용하고 첫 실행 단계를 열어가는 흐름이 유리합니다'
          : '조건이 불명확한 제안은 정중히 거절해 핵심 에너지를 지키는 편이 좋습니다',
      DecisionMode.actWait => first
          ? '계획을 구체적 행동으로 옮겨 선점 효과를 만드는 쪽이 맞습니다'
          : '속도를 늦추고 기반을 다지며 더 선명한 시점을 기다리는 선택이 유리합니다',
      DecisionMode.advanceRetreat => first
          ? '축적된 준비를 발판 삼아 한 단계 전진하기 좋은 흐름입니다'
          : '보폭을 잠시 줄여 과부하를 덜고 핵심 전선을 재정비하는 것이 현명합니다',
      DecisionMode.stayGo => first
          ? '현재 자리를 깊이 다지며 기존 자산의 완성도를 높이는 편이 이롭습니다'
          : '새로운 무대로 옮겨갈 전환 계획을 차분히 준비할 시점이 다가옵니다',
      DecisionMode.keepLetGo => first
          ? '검증된 원칙과 성과를 꾸준히 지켜내는 태도가 신뢰를 키웁니다'
          : '역할이 끝난 부담을 가볍게 내려놓아야 새 활력이 들어옵니다',
      DecisionMode.commitWithdraw => first
          ? '투명한 약속과 책임 있는 동행이 장기적 도약의 밑거름이 됩니다'
          : '모호한 구속을 미리 정리해 주도권을 확보해 두는 편이 안전합니다',
      DecisionMode.leftRight => first
          ? '조용히 경청하고 관찰하며 내실을 채우는 수렴의 자세가 힘을 발휘합니다'
          : '자신의 관점을 당당히 드러내고 대화를 이끄는 발산의 자세가 잘 맞습니다',
      DecisionMode.reasonEmotion => first
          ? '객관적 근거와 체계적 기준을 우선할수록 흔들림이 줄어듭니다'
          : '진심 어린 직관과 내면의 평온에 귀 기울일 때 답이 또렷해집니다',
      DecisionMode.confrontAvoid => first
          ? '솔직하고 건설적인 대화로 묵은 매듭을 직접 풀어내는 것이 좋습니다'
          : '불필요한 정면 충돌을 피하고 차분한 거리를 유지하는 편이 지혜롭습니다',
      DecisionMode.forwardBackward => '균형 잡힌 속도로 흐름을 조율해 나가세요',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final u = switch (period) {
      TimePeriod.week => '이번 주',
      TimePeriod.month => '이번 달',
      TimePeriod.quarter => '이번 분기',
      _ => '올해',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' => '$u는 초반에 기운이 밝게 모이므로 핵심 과제를 일찍 잡고 후반에는 안정적으로 다듬으세요.',
      'back_loaded' => '$u는 초반에 기반을 다진 뒤 후반으로 갈수록 흐름이 트이므로 아래 최적 시기에 맞춰 준비해 두세요.',
      'mid_peak' => '$u는 중반에 가장 강한 추진력이 형성되니 초반 준비와 중반 집중 실행으로 호흡을 맞추면 좋습니다.',
      'wave' => '$u는 에너지가 파도처럼 오르내리므로 목표를 잘게 나누어 아래 밝은 구간을 적극 활용하세요.',
      _ => '$u 내내 기운이 고르게 이어지므로 꾸준하고 일관된 리듬이 가장 큰 결실로 돌아옵니다.',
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
      TimePeriod.week => '이번 주 초점: ',
      TimePeriod.month => '이번 달 방향: ',
      TimePeriod.quarter => '분기별 시야: ',
      _ => '연간 나침반: ',
    };
    final u = switch (period) {
      TimePeriod.week => '주간',
      TimePeriod.month => '월간',
      TimePeriod.quarter => '분기',
      _ => '연간',
    };
    final stance = switch (lean) {
      CosmicLean.first => '적극적 실행을 중심으로',
      CosmicLean.second => '안정적 기반 다지기를 중심으로',
      CosmicLean.balanced => '유연한 균형을 중심으로',
    };
    final domain = switch (category) {
      ReadingCategory.career => '$u 업무에서는 $stance 핵심 산출물과 협업 기준을 선명히 세우세요.',
      ReadingCategory.money => '$u 자원 계획에서는 $stance 투명한 예산 배분과 여유 안전망을 확보하세요.',
      ReadingCategory.love => '$u 정서적 유대에서는 $stance 진심 어린 경청과 따뜻한 신뢰를 쌓아가세요.',
      ReadingCategory.study => '$u 학습에서는 $stance 기초 원리를 다지고 실제 적용으로 연결하세요.',
      ReadingCategory.friends => '$u 인간관계에서는 $stance 신뢰 깊은 동료와 건강한 교류를 넓히세요.',
      ReadingCategory.general => '$u 전체 리듬에서는 $stance 가장 오래 남을 핵심 가치에 집중하세요.',
      ReadingCategory.other => '$u 고민에서는 $stance 현실적인 근거를 단계별로 확인하며 정리하세요.',
    };
    final cyc = switch (profile.cycleArchetype) {
      1 => '시작 주기에 맞춰 첫 발걸음을 명쾌하게 정하고',
      2 => '협력 주기에 맞춰 세심한 조율로 신뢰를 넓히며',
      3 => '표현 주기에 맞춰 솔직한 소통으로 활력을 더하고',
      4 => '구축 주기에 맞춰 탄탄한 루틴과 기준을 세우며',
      5 => '변화 주기에 맞춰 유연한 전환 여지를 열어두고',
      6 => '조화 주기에 맞춰 성실한 배려로 기반을 다지며',
      7 => '성찰 주기에 맞춰 차분한 검증으로 깊이를 더하고',
      8 => '결실 주기에 맞춰 뚜렷한 실행 결과를 챙기며',
      _ => '정리 주기에 맞춰 묵은 부담을 깔끔히 마무리하고',
    };
    final mStep = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second ? '기준에 맞지 않는 일은 분명히 선을 그으세요.' : '잘 맞는 기회를 자신 있게 받아들이세요.',
      DecisionMode.actWait => lean == CosmicLean.second ? '충분히 다듬은 뒤 움직이세요.' : '핵심 실행을 미루지 말고 시작하세요.',
      DecisionMode.advanceRetreat => lean == CosmicLean.second ? '무리한 확장보다 재정비를 택하세요.' : '준비된 영역에서 과감히 전진하세요.',
      DecisionMode.stayGo => lean == CosmicLean.second ? '새 환경으로의 이동을 차근히 설계하세요.' : '현재 기반의 전문성을 한층 깊게 파고드세요.',
      DecisionMode.keepLetGo => lean == CosmicLean.second ? '효율이 떨어진 관성은 과감히 비우세요.' : '소중한 핵심 원칙을 끝까지 지켜내세요.',
      DecisionMode.commitWithdraw => lean == CosmicLean.second ? '과도한 구속에서 한 발 물러서세요.' : '약속한 목표에 책임감 있게 집중하세요.',
      DecisionMode.leftRight => lean == CosmicLean.second ? '당신의 관점을 명료하게 제안하세요.' : '먼저 충분히 관찰하고 맥락을 읽으세요.',
      DecisionMode.reasonEmotion => lean == CosmicLean.second ? '마음이 편안해지는 직관을 존중하세요.' : '데이터와 사실에 근거해 판단하세요.',
      DecisionMode.confrontAvoid => lean == CosmicLean.second ? '갈등은 부드럽게 우회해 평온을 지키세요.' : '필요한 대화를 정면으로 열어 풀어내세요.',
      DecisionMode.forwardBackward => '안정된 리듬을 유지하세요.',
    };
    return '$prefix$domain $cyc $mStep';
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
      TimePeriod.week => '이번 주',
      TimePeriod.month => '이번 달',
      TimePeriod.quarter => '이번 분기',
      _ => '올해',
    };
    final trap = switch (category) {
      ReadingCategory.career => '$u 부수적인 요청을 과도하게 떠안아 핵심 완성도가 흐려지는 일',
      ReadingCategory.money => '$u 계획된 예산 범위를 넘어 충동적으로 자원을 분산하는 일',
      ReadingCategory.love => '$u 서운함을 쌓아두고 솔직한 표현을 미루는 일',
      ReadingCategory.study => '$u 여러 주제를 동시에 훑다가 깊이를 놓치는 일',
      ReadingCategory.friends => '$u 무리한 약속으로 개인 에너지가 소진되는 일',
      ReadingCategory.general => '$u 우선순위 없이 여러 방향을 동시에 벌여놓는 일',
      ReadingCategory.other => '$u 한쪽 시각만 보고 성급히 결론을 굳히는 일',
    };
    final fric = profile.ziWeiMutagen == 'ji'
        ? '과 작은 점검 누락이 큰 부담으로 번지는 상황을 경계하고,'
        : profile.branchRelation == 'clash'
        ? '과 갑작스러운 변수에 감정적으로 반응하는 태도를 피하며,'
        : '과 중간 점검을 생략하는 관성을 경계하며,';
    final mWarn = switch (mode) {
      DecisionMode.yesNo => '모호한 수락으로 기준이 흐려지지 않도록 하세요',
      DecisionMode.actWait => '신중한 준비와 수동적 미루기를 혼동하지 마세요',
      DecisionMode.advanceRetreat => '무리한 속도전으로 체력을 소진하지 마세요',
      DecisionMode.stayGo => '잠시의 답답함으로 탄탄한 기반을 흔들지 마세요',
      DecisionMode.keepLetGo => '효력이 다한 습관에 매달리지 마세요',
      DecisionMode.commitWithdraw => '감당 범위를 넘는 모호한 약속을 피하세요',
      DecisionMode.leftRight => '경청과 표현의 균형을 잃지 마세요',
      DecisionMode.reasonEmotion => '이성과 감정 중 한쪽으로 과도하게 치우치지 마세요',
      DecisionMode.confrontAvoid => '감정적 대응으로 풀 수 있는 갈등을 키우지 마세요',
      DecisionMode.forwardBackward => '안정된 리듬을 놓치지 마세요',
    };
    final cadence = switch (period) {
      TimePeriod.week => ' (중요한 결정을 주말 직전으로 몰아두지 마세요).',
      TimePeriod.month => ' (월초에 서두르다 중반에 리듬을 잃지 마세요).',
      TimePeriod.quarter => ' (너무 많은 우선순위로 에너지를 분산하지 마세요).',
      _ => ' (연중에 방향을 급선회해 누적된 흐름을 끊지 마세요).',
    };
    return '$trap$fric $mWarn$cadence';
  }

  @override
  String get conclusionTitle => '주기 총평';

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
      TimePeriod.week => '이번 주',
      TimePeriod.month => '이번 달',
      TimePeriod.quarter => '이번 분기',
      _ => '올해',
    };
    final conv = switch (profile.convergence) {
      'high' => '명리·자미·점성·개인 주기가 높은 일치도를 보이며 $u의 핵심 방향이 또렷하게 드러납니다',
      'moderate' => '$u의 주요 운세 층위가 하나의 큰 축으로 모이고 있어 완급을 지키면 순조롭습니다',
      _ => '$u는 기회와 시험의 기운이 교차하므로 맥락을 읽으며 균형 있게 대응하는 것이 중요합니다',
    };
    final cat = switch (category) {
      ReadingCategory.career => '직업적 도약',
      ReadingCategory.money => '자원 설계',
      ReadingCategory.love => '감정의 깊이',
      ReadingCategory.study => '학업 성취',
      ReadingCategory.friends => '신뢰 관계',
      ReadingCategory.general => '삶의 중심축',
      ReadingCategory.other => '핵심 현안',
    };
    final mNote = _modeText(mode, lean);
    final cyc = switch (profile.cycleArchetype) {
      1 => '$u $cat의 핵심 열쇠는 군더더기 없는 첫 시작에 있습니다.',
      2 => '$u $cat의 핵심 열쇠는 차분한 경청과 신뢰의 조율에 있습니다.',
      3 => '$u $cat의 핵심 열쇠는 명쾌한 소통과 창의적 실행에 있습니다.',
      4 => '$u $cat의 핵심 열쇠는 흔들리지 않는 기본기와 루틴에 있습니다.',
      5 => '$u $cat의 핵심 열쇠는 유연한 적응과 과감한 시야 전환에 있습니다.',
      6 => '$u $cat의 핵심 열쇠는 성실한 책임감과 따뜻한 배려에 있습니다.',
      7 => '$u $cat의 핵심 열쇠는 서두르지 않는 검증과 내면의 통찰에 있습니다.',
      8 => '$u $cat의 핵심 열쇠는 실질적 성과와 단단한 완결성에 있습니다.',
      _ => '$u $cat의 핵심 열쇠는 낡은 짐을 비워 새 흐름을 맞이하는 데 있습니다.',
    };
    return '$conv. 종합하면 $mNote. $cyc';
  }
}
