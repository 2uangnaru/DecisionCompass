import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted Simplified Chinese VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`).
class MacroCopyZh extends MacroCopyPack {
  const MacroCopyZh();

  @override
  AppLocale get locale => AppLocale.simplifiedChinese;

  String _season(int idx) => switch (idx % 4) {
    0 => '春季生发节气',
    1 => '夏季繁盛节气',
    2 => '秋季收敛节气',
    _ => '冬季蓄养节气',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => '本周节奏中',
      TimePeriod.month => '本月周期里',
      TimePeriod.quarter => '本季格局下',
      TimePeriod.year => '今年流年中',
      _ => '当前周期内',
    };
    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.dayText != null ? '承接${anchor.dayText}之气，' : '',
      TimePeriod.month => anchor.monthText != null ? '值${anchor.monthText}月令，' : '',
      TimePeriod.quarter => anchor.monthText != null
          ? '行至${_season(profile.seasonIndex)}与${anchor.monthText}交替之际，'
          : '行至${_season(profile.seasonIndex)}之际，',
      TimePeriod.year => () {
          final yr = anchor.yearText != null ? '值流年${anchor.yearText}' : '值岁运流转';
          return (profile.decadePillar != null && profile.decadePillar!.isNotEmpty)
              ? '$yr且与大运相承，'
              : '$yr，';
        }(),
      _ => '',
    };
    final cat = switch (anchor.category) {
      ReadingCategory.career => '就事业与职业进路而言',
      ReadingCategory.love => '就情感与心意维系而言',
      ReadingCategory.money => '就资源与预算统筹而言',
      ReadingCategory.study => '就学业与能力精进而言',
      ReadingCategory.friends => '就人际与同道往来而言',
      ReadingCategory.general => '就整体运势格局而言',
      ReadingCategory.other => '就眼前所思所问而言',
    };
    final elem = anchor.elementText;
    final inter = switch (anchor.lean) {
      CosmicLean.first => elem != null
          ? '岁时气象相生助力您的$elem格局，顺势推进更为明朗'
          : '岁时气象相生相助，顺势推进更为明朗',
      CosmicLean.second => elem != null
          ? '时序提醒您的$elem格局宜守沉稳定力，重质而不求急'
          : '时序提醒此时宜守沉稳定力，重质而不求急',
      CosmicLean.balanced => elem != null
          ? '外境气象与您的$elem格局呈均势交汇，适合从容定调'
          : '外境与内韵呈均势交汇，适合从容定调',
    };
    return '$transit$pfx，$cat，$inter。';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    final god = switch (profile.dominantTenGod) {
      'wealth' => '命盘财星气息凸显，重在务实落地与资源效用',
      'authority' => '命盘官杀气象增强，既见格局担当也验抗压定力',
      'output' => '命盘食伤生发顺畅，利于创意表达与方法革新',
      'resource' => '命盘印星温润托底，长于沉淀学习与贵人指点',
      _ => '命盘比劫气息明晰，重在协作分工与守住个人边界',
    };
    final mut = switch (profile.ziWeiMutagen) {
      'lu' => '对应宫位得化禄润泽，机会流动更为舒展',
      'quan' => '对应宫位见化权加持，主动掌舵之力有所增强',
      'ke' => '对应宫位现化科清明，沟通有章法且易获良助',
      _ => '对应宫位带化忌提示，宜先疏通隐微卡点再图扩展',
    };
    final rel = switch (profile.branchRelation) {
      'combination' => '地支相合令整体衔接更显平顺。',
      'clash' => '地支见冲亦意味着转折与调适空间并行。',
      'friction' => '地支微有刑耗，处事宜留柔和回旋余地。',
      _ => '地支平和稳健，便于按部就班掌控节奏。',
    };
    return '$god，$mut，$rel';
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
      'steady_tail' => '整体支撑平顺且外部阻力较低',
      'opportunity_wave' => '良机显现的同时亦伴随明显波动',
      'quiet_build' => '表象趋于沉静而深层条件正在酝酿',
      _ => '外部牵制与变数相对突出',
    };
    final hTone = switch (period) {
      TimePeriod.week => '以周度执行为尺',
      TimePeriod.month => '以月度周期为衡',
      TimePeriod.quarter => '以季度布局为纲',
      _ => '以全年大势为轴',
    };
    final mText = _modeText(mode, lean);
    return '$tension；$hTone，$mText。';
  }

  String _modeText(DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return '两端砝码旗鼓相当，宜保留弹性并分步验证后再作定夺';
    }
    final first = lean == CosmicLean.first;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? '顺势回应并稳步承接这一方向更为契合'
          : '审慎婉拒条件未明之项更能护住核心精力',
      DecisionMode.actWait => first
          ? '宜将构想转为有序行动，借势拉开进度优势'
          : '宜以蓄势打磨为主，待外境明朗后再行发力',
      DecisionMode.advanceRetreat => first
          ? '具备稳步前推之势，可在关键节点主动拓展格局'
          : '适度收敛战线、加固后方更能守住长远优势',
      DecisionMode.stayGo => first
          ? '立足既有平台继续深耕细作更具复利价值'
          : '可有序筹划转向新场域，为成长打开更阔空间',
      DecisionMode.keepLetGo => first
          ? '现有根基依然稳固，悉心守护核心成果正当其时'
          : '轻装减负、放下低效旧缚方能迎来新气象',
      DecisionMode.commitWithdraw => first
          ? '条件趋于清晰，确立透明承诺有助凝聚长期信任'
          : '适当松绑模糊牵绊，保留主动权更为稳妥',
      DecisionMode.leftRight => first
          ? '偏重静观倾听与向内沉淀，先聚洞察后显锋芒'
          : '适合主动发声与向外联动，以清晰主张带动氛围',
      DecisionMode.reasonEmotion => first
          ? '以客观事实与结构推演为先，可避开情绪干扰'
          : '重视内在直觉与真诚共鸣，顺心而行更有底气',
      DecisionMode.confrontAvoid => first
          ? '坦诚直面症结并温和沟通，有助彻底化解积弊'
          : '暂避正面锋芒、以柔化刚更能保住从容局面',
      DecisionMode.forwardBackward => '宜张弛有度地把握推进节拍',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final u = switch (period) {
      TimePeriod.week => '本周',
      TimePeriod.month => '本月',
      TimePeriod.quarter => '本季',
      _ => '今年',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' => '$u前半程顺度更明朗，宜先定主轴、后半程重在稳固收口。',
      'back_loaded' => '$u初段偏于蓄力，中后段气势渐明，可对照下方顺势节点提前铺垫。',
      'mid_peak' => '$u中段最为聚力，适合前段备妥条件、中段集中推进、末段从容复盘。',
      'wave' => '$u能量呈波浪起伏，分阶段推进并善用下方高光窗口最为省力。',
      _ => '$u走势均衡连贯，贵在保持稳定律动与持续投入。',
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
      TimePeriod.week => '本周重点：',
      TimePeriod.month => '本月方向：',
      TimePeriod.quarter => '本季布局：',
      _ => '年度主轴：',
    };
    final catAction = _zhCatAction(period, category, lean);
    final cycle = switch (profile.cycleArchetype) {
      1 => '配合开启周期，先把最关键的首步落稳，',
      2 => '顺应协作周期，多倾听反馈以细水长流取胜，',
      3 => '借力表达周期，用清晰坦诚的沟通放大合力，',
      4 => '依托筑基周期，把流程与节律打磨得更扎实，',
      5 => '把握调适周期，保持灵活应变以捕捉新局，',
      6 => '呼应守护周期，以责任感与温度凝聚信任，',
      7 => '契合深思周期，静心查证细节再稳步定案，',
      8 => '乘势收获周期，聚焦可衡量的务实产出，',
      _ => '顺应收束周期，整理旧项以腾出清朗空间，',
    };
    final mStep = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second ? '对不契合之项果断守界。' : '果断承接最契合的机会。',
      DecisionMode.actWait => lean == CosmicLean.second ? '蓄足底气再择机启动。' : '尽快将思路转为落地行动。',
      DecisionMode.advanceRetreat => lean == CosmicLean.second ? '先稳固根基再图进取。' : '在优势方向稳步前推。',
      DecisionMode.stayGo => lean == CosmicLean.second ? '为转向新阶段铺好路径。' : '在既有阵地深耕增厚。',
      DecisionMode.keepLetGo => lean == CosmicLean.second ? '轻装卸下低效旧负担。' : '悉心守护核心成果。',
      DecisionMode.commitWithdraw => lean == CosmicLean.second ? '保持灵活轻量的约定。' : '以透明承诺凝聚长远信任。',
      DecisionMode.leftRight => lean == CosmicLean.second ? '大方表达清晰主张。' : '先静心观察再作回应。',
      DecisionMode.reasonEmotion => lean == CosmicLean.second ? '珍视内心踏实的直觉。' : '紧扣客观依据与条理。',
      DecisionMode.confrontAvoid => lean == CosmicLean.second ? '以柔化刚避开无谓摩擦。' : '坦诚沟通直解症结。',
      DecisionMode.forwardBackward => '保持松弛有度的节拍。',
    };
    return '$prefix$catAction$cycle$mStep';
  }

  String _zhCatAction(TimePeriod p, ReadingCategory c, CosmicLean l) {
    final hNoun = switch (p) {
      TimePeriod.week => '周内',
      TimePeriod.month => '月内',
      TimePeriod.quarter => '季内',
      _ => '全年',
    };
    final stance = switch (l) {
      CosmicLean.first => '主动推进',
      CosmicLean.second => '稳健打底',
      CosmicLean.balanced => '均衡调配',
    };
    return switch (c) {
      ReadingCategory.career => '在$hNoun职业进程中以$stance为核心，聚焦关键交付与协同标准。',
      ReadingCategory.money => '围绕$hNoun资源规划坚持$stance原则，明确预算边界并留足缓冲。',
      ReadingCategory.love => '在$hNoun情感相处中以$stance为念，用真诚倾听与稳定陪伴滋养信任。',
      ReadingCategory.study => '针对$hNoun学习精进采取$stance节奏，将核心知识转化为实践能力。',
      ReadingCategory.friends => '在$hNoun人际往来中秉持$stance态度，深耕同频挚友并明晰边界。',
      ReadingCategory.general => '统筹$hNoun生活主线时以$stance定调，把主要精力留给最具长远价值之事。',
      ReadingCategory.other => '面对$hNoun所思课题以$stance应对，结合实况分阶段校验方案。',
    };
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
    final hNoun = switch (period) {
      TimePeriod.week => '周内',
      TimePeriod.month => '月内',
      TimePeriod.quarter => '季内',
      _ => '全年',
    };
    final catTrap = switch (category) {
      ReadingCategory.career => '在$hNoun职场中贪多求全或忽视协作细节',
      ReadingCategory.money => '在$hNoun资源安排上松懈纪律或盲目追逐短期表象',
      ReadingCategory.love => '在$hNoun情感互动里压抑心声或因琐事生出隔阂',
      ReadingCategory.study => '在$hNoun学业积累中频繁换轨导致浅尝辄止',
      ReadingCategory.friends => '在$hNoun人际交往中过度透支精力或轻信口头承诺',
      ReadingCategory.general => '在$hNoun节奏里同时铺开过多头绪而冲淡核心成果',
      ReadingCategory.other => '在$hNoun考量中只凭一时情绪便草率封死退路',
    };
    final friction = profile.ziWeiMutagen == 'ji'
        ? '，尤须留意隐性卡点未清便急于加码'
        : profile.branchRelation == 'clash'
        ? '，切忌受突发变动牵动而仓促应对'
        : '，避免忽略中期校准';
    final mWarn = switch (mode) {
      DecisionMode.yesNo => '，切莫因耳根软而模糊取舍',
      DecisionMode.actWait => '，切莫混淆审慎蓄力与消极拖延',
      DecisionMode.advanceRetreat => '，切莫在不清形势时盲目透支体力',
      DecisionMode.stayGo => '，切莫因一时焦躁打乱长远根基',
      DecisionMode.keepLetGo => '，切莫执着于已无活力的旧惯性',
      DecisionMode.commitWithdraw => '，切莫许下超出承载力的模糊承诺',
      DecisionMode.leftRight => '，切莫在倾听与表态间失衡走偏',
      DecisionMode.reasonEmotion => '，切莫顾此失彼而割裂理性与感受',
      DecisionMode.confrontAvoid => '，切莫任由情绪放大可化解的分歧',
      DecisionMode.forwardBackward => '，切莫打乱既定节拍',
    };
    final cadence = switch (period) {
      TimePeriod.week => '（切忌把关键抉择全部积压至周末）。',
      TimePeriod.month => '（切忌月初操之过急而中旬后继乏力）。',
      TimePeriod.quarter => '（切忌精力过于分散令本季目标失焦）。',
      _ => '（切忌年中频繁改道打断长线积累）。',
    };
    return '$catTrap$friction$mWarn$cadence';
  }

  @override
  String get conclusionTitle => '周期总括';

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
      TimePeriod.week => '本周',
      TimePeriod.month => '本月',
      TimePeriod.quarter => '本季',
      _ => '今年',
    };
    final conv = switch (profile.convergence) {
      'high' => '综合八字、紫微、星象与流年周期的高度共振，$u格局指向十分明晰',
      'moderate' => '多重命理维度在$u汇聚出一条清晰主线，局部微调即可顺势而行',
      _ => '$u各层运势呈现出机遇与考验交织之象，重在审时度势、稳扎稳打',
    };
    final strength = switch (profile.dayMasterStrength) {
      'strong' => '身强能任事',
      'weak' => '宜先养底气',
      _ => '气局中和稳健',
    };
    final cat = switch (category) {
      ReadingCategory.career => '事业布局',
      ReadingCategory.money => '资源统筹',
      ReadingCategory.love => '情感经营',
      ReadingCategory.study => '学业精进',
      ReadingCategory.friends => '人脉同频',
      ReadingCategory.general => '整体生活主轴',
      ReadingCategory.other => '核心考量',
    };
    final mNote = _modeText(mode, lean);
    final cyc = switch (profile.cycleArchetype) {
      1 => '以果敢启程定调$u的$cat。',
      2 => '以耐心协同滋养$u的$cat。',
      3 => '以清晰表达点亮$u的$cat。',
      4 => '以严谨秩序筑牢$u的$cat。',
      5 => '以灵活应变拓宽$u的$cat。',
      6 => '以守信担当稳固$u的$cat。',
      7 => '以静心洞察提纯$u的$cat。',
      8 => '以务实成果兑现$u的$cat。',
      _ => '以断舍清简焕新$u的$cat。',
    };
    return '$conv：$strength，$mNote。$cyc';
  }
}
