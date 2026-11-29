import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted Japanese VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`).
class MacroCopyJa extends MacroCopyPack {
  const MacroCopyJa();

  @override
  AppLocale get locale => AppLocale.japanese;

  String _season(int idx) => switch (idx % 4) {
    0 => '春の芽吹きの節気',
    1 => '夏の充実の節気',
    2 => '秋の実りと整理の節気',
    _ => '冬の静養と蓄えの節気',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => '今週の流れ',
      TimePeriod.month => '今月の巡り',
      TimePeriod.quarter => '今四半期の流れ',
      TimePeriod.year => '今年の巡り',
      _ => '現在の巡り',
    };
    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.dayText != null ? '${anchor.dayText}を起点とする' : '',
      TimePeriod.month => anchor.monthText != null ? '${anchor.monthText}の' : '',
      TimePeriod.quarter => anchor.monthText != null
          ? '${_season(profile.seasonIndex)}と${anchor.monthText}が重なる'
          : '${_season(profile.seasonIndex)}を通じた',
      TimePeriod.year => () {
          final yr = anchor.yearText != null ? '${anchor.yearText}の' : '';
          return (profile.decadePillar != null && profile.decadePillar!.isNotEmpty)
              ? '$yr大運と響き合う'
              : yr;
        }(),
      _ => '',
    };
    final cat = switch (anchor.category) {
      ReadingCategory.career => '仕事や役割の歩みにおいて',
      ReadingCategory.love => '心のご縁と調和において',
      ReadingCategory.money => '計画と資源の整えにおいて',
      ReadingCategory.study => '学びと研鑽において',
      ReadingCategory.friends => '周囲との信頼関係において',
      ReadingCategory.general => '全体の展望において',
      ReadingCategory.other => '目の前の問いかけにおいて',
    };
    final elem = anchor.elementText;
    final inter = switch (anchor.lean) {
      CosmicLean.first => elem != null
          ? '時運が相生しあなたの$elemを心地よく後押ししています'
          : '時運が心地よくあなたの前進を後押ししています',
      CosmicLean.second => elem != null
          ? '時節はあなたの$elemに落ち着きと丁寧な見極めを促しています'
          : '時節は落ち着きと丁寧な見極めを促しています',
      CosmicLean.balanced => elem != null
          ? '時運とあなたの$elemは穏やかな均衡に保たれています'
          : '巡る気配は穏やかな均衡に保たれています',
    };
    return '$transit$pfx、$cat、$inter。';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    final god = switch (profile.dominantTenGod) {
      'wealth' => '命式では実利と資源管理の気が強まり、確かな手応えを育む局面です',
      'authority' => '命式では責任と立場の気が際立ち、落ち着いた統率力が試されます',
      'output' => '命式では表現と工夫の気が伸び、新しい発想を形にしやすい気配です',
      'resource' => '命式では学びと支えの気が深まり、内面と土台を整える好機です',
      _ => '命式では協調と自立の気が鮮明になり、対等な連携と線引きが鍵となります',
    };
    final mut = switch (profile.ziWeiMutagen) {
      'lu' => '関連する宮に豊かな追い風が差し込み',
      'quan' => '関連する宮に主導権を高める力が宿り',
      'ke' => '関連する宮に明晰さと良き助言が巡り',
      _ => '関連する宮に細部を見直す合図が表れ',
    };
    final rel = switch (profile.branchRelation) {
      'combination' => '地支の調和が歩みを穏やかに支えています。',
      'clash' => '転換の気が動くため柔軟な舵取りが活きてきます。',
      'friction' => 'わずかな摩擦に気を配るほど物事が滑らかに整います。',
      _ => '安定した地盤の上で着実にリズムを刻めます。',
    };
    return '$god。$mut、$rel';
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
      'steady_tail' => '追い風が穏やかに整い無理なく進める土壌です',
      'opportunity_wave' => '開かれた好機と変化のうねりが同時に訪れています',
      'quiet_build' => '表面は静かでも内側で次の芽が着実に育っています',
      _ => '周囲の揺らぎや負荷がやや高まりやすい局面です',
    };
    final scope = switch (period) {
      TimePeriod.week => '今週の組み立てとしては',
      TimePeriod.month => '今月の運び方としては',
      TimePeriod.quarter => '今四半期の構想としては',
      _ => '一年を見渡す軸としては',
    };
    return '$tension。$scope、${_modeText(mode, lean)}。';
  }

  String _modeText(DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return '双方の重みが釣り合っているため柔軟な余白を保ち段階的に判断するのが賢明です';
    }
    final first = lean == CosmicLean.first;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? '前向きに受け止めて具体的な一歩へ移す流れに適しています'
          : '曖昧な提案は丁寧に辞退し大切な優先事項を守る姿勢が活きます',
      DecisionMode.actWait => first
          ? '計画を確かな行動へ移すことで流れを味方にできます'
          : '焦らず土台を整え条件が熟す時を待つ判断が実を結びます',
      DecisionMode.advanceRetreat => first
          ? '手堅い準備を背に一歩前へ踏み出す好機です'
          : '一度間合いを取り負荷を絞ることで持続力を守れます',
      DecisionMode.stayGo => first
          ? '今の足場をさらに深め磨くことで確かな実りが育ちます'
          : '新しい環境へ向けて計画的に舵を切る転機が近づいています',
      DecisionMode.keepLetGo => first
          ? '築いてきた価値を丁寧に守り続ける姿勢が信頼を深めます'
          : '役目を終えた負担を静かに手放すほど次の余白が広がります',
      DecisionMode.commitWithdraw => first
          ? '透明な約束を交わし誠実に向き合うことで絆が深まります'
          : '過度な拘束をほどき軽やかな立場を保つ選択が安心につながります',
      DecisionMode.leftRight => first
          ? '静かに耳を傾け観察を深める内向きの姿勢が知恵をもたらします'
          : '自らの考えを率直に発信し場を開く能動的な姿勢が活きます',
      DecisionMode.reasonEmotion => first
          ? '客観的な事実と筋道を重んじるほど迷いが晴れます'
          : '心の納得感と穏やかな直感に寄り添う選択が調和を生みます',
      DecisionMode.confrontAvoid => first
          ? '誠実に対話の席を設けることで長引く停滞を解けます'
          : '無用な衝突を避け穏やかな距離感を保つことが最善です',
      DecisionMode.forwardBackward => '無理のない歩幅で流れを整えてください',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final u = switch (period) {
      TimePeriod.week => '今週',
      TimePeriod.month => '今月',
      TimePeriod.quarter => '今四半期',
      _ => '今年',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' => '$uは前半に追い風が集まりやすく、早めに要所を固めて後半は安定維持に充てると整います。',
      'back_loaded' => '$uは序盤に土台を養い、後半にかけて視界が開ける流れのため、下の好機に向けて備えておきましょう。',
      'mid_peak' => '$uは中盤に最も調和が高まるため、序盤の準備から中盤の集中実行へと繋げるリズムが理想です。',
      'wave' => '$uは波のように強弱が移ろうため、小刻みに区切りながら下の明るい節目を活かすのが効果的です。',
      _ => '$uを通して安定した巡りが続くため、丁寧な積み重ねがそのまま信頼と成果に結びつきます。',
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
      TimePeriod.week => '今週の指針: ',
      TimePeriod.month => '今月の軸: ',
      TimePeriod.quarter => '四半期の展望: ',
      _ => '今年の羅針盤: ',
    };
    final u = switch (period) {
      TimePeriod.week => '今週の',
      TimePeriod.month => '今月の',
      TimePeriod.quarter => '今四半期の',
      _ => '一年の',
    };
    final tone = switch (lean) {
      CosmicLean.first => '前向きな推進を軸に',
      CosmicLean.second => '着実な土台づくりを軸に',
      CosmicLean.balanced => '無理のない均衡を軸に',
    };
    final domain = switch (category) {
      ReadingCategory.career => '$u仕事では$tone、優先度の高い成果と丁寧な連携を形にしましょう。',
      ReadingCategory.money => '$u資源計画では$tone、見通しの良い配分と余裕ある備えを整えましょう。',
      ReadingCategory.love => '$u心のつながりでは$tone、誠実な対話と温かな思いやりを大切にしましょう。',
      ReadingCategory.study => '$u学びでは$tone、基礎の定着と実践への応用をコツコツ重ねましょう。',
      ReadingCategory.friends => '$u人とのご縁では$tone、信頼できる仲間との実りある交流を育みましょう。',
      ReadingCategory.general => '$u全体の歩みでは$tone、最も意義深いテーマへ意識を集めましょう。',
      ReadingCategory.other => '$u問いかけに対しては$tone、現実的な手応えを確かめながら進めましょう。',
    };
    final cyc = switch (profile.cycleArchetype) {
      1 => '始まりの周期に合わせ要点を簡潔に定め、',
      2 => '協調の周期に合わせ相手の歩幅を尊重し、',
      3 => '表現の周期に合わせ素直な言葉で共有し、',
      4 => '基盤づくりの周期に合わせ再現性ある習慣を育て、',
      5 => '変化の周期に合わせ軽やかな見直しを取り入れ、',
      6 => '調和の周期に合わせ誠実な気配りで安心感を深め、',
      7 => '内省の周期に合わせ静かな検証を重ね、',
      8 => '実りの周期に合わせ確かな達成基準を磨き、',
      _ => '整理の周期に合わせ不要な負担を区切り、',
    };
    final mStep = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second ? '基準外の依頼は丁寧に線引きしましょう。' : '適した機会を迷わず受け止めましょう。',
      DecisionMode.actWait => lean == CosmicLean.second ? '十分な準備を整えてから動きましょう。' : '計画を早めの実行へ移しましょう。',
      DecisionMode.advanceRetreat => lean == CosmicLean.second ? '一度守りを固めて余力を蓄えましょう。' : '主軸の目標へ力強く踏み出しましょう。',
      DecisionMode.stayGo => lean == CosmicLean.second ? '新しい舞台への橋渡しを設計しましょう。' : '今の足場をさらに深く耕しましょう。',
      DecisionMode.keepLetGo => lean == CosmicLean.second ? '役目を終えた負荷を静かに手放しましょう。' : '培った価値を揺るがず守りましょう。',
      DecisionMode.commitWithdraw => lean == CosmicLean.second ? '無理のない軽やかな約束にとどめましょう。' : '透明な合意を誠実に果たしましょう。',
      DecisionMode.leftRight => lean == CosmicLean.second ? '自分の視点を晴れやかに発信しましょう。' : '静かに観察して文脈を汲み取りましょう。',
      DecisionMode.reasonEmotion => lean == CosmicLean.second ? '心が落ち着く直感を大切にしましょう。' : '客観的な事実と筋道を優先しましょう。',
      DecisionMode.confrontAvoid => lean == CosmicLean.second ? '穏やかな配慮で衝突を和らげましょう。' : '誠実な対話でわだかまりを解きましょう。',
      DecisionMode.forwardBackward => '落ち着いた歩幅を保ちましょう。',
    };
    return '$prefix$domain$cyc$mStep';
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
      TimePeriod.week => '今週は',
      TimePeriod.month => '今月は',
      TimePeriod.quarter => '今四半期は',
      _ => '今年は',
    };
    final trap = switch (category) {
      ReadingCategory.career => '$u抱え込み過ぎて肝心の品質や連携が疎かになること',
      ReadingCategory.money => '$u計画の枠を曖昧にしたまま衝動的な支出を重ねること',
      ReadingCategory.love => '$u小さな違和感を溜め込み素直な気持ちを閉ざしてしまうこと',
      ReadingCategory.study => '$u学びの対象を広げ過ぎて定着が浅くなること',
      ReadingCategory.friends => '$u周囲に合わせ過ぎて自分の心地よい境界を見失うこと',
      ReadingCategory.general => '$u複数の目標を同時に追い過ぎて軸がぶれること',
      ReadingCategory.other => '$u一時的な焦りだけで十分な確認を省いて決めること',
    };
    final fric = profile.ziWeiMutagen == 'ji'
        ? '。見落としやすい細部の引っかかりを放置せず、'
        : profile.branchRelation == 'clash'
        ? '。急な環境変化に反射的に反応せず、'
        : '。途中の見直しを怠らず、';
    final mWarn = switch (mode) {
      DecisionMode.yesNo => '曖昧な承諾で優先順位を曇らせないこと',
      DecisionMode.actWait => '慎重な準備と先送りを混同しないこと',
      DecisionMode.advanceRetreat => '勢い任せの過負荷に陥らないこと',
      DecisionMode.stayGo => '一時の迷いで大切な土台を揺らさないこと',
      DecisionMode.keepLetGo => '役割を終えた習慣にしがみつかないこと',
      DecisionMode.commitWithdraw => '背伸びした約束で余白を失わないこと',
      DecisionMode.leftRight => '傾聴と発信の釣り合いを崩さないこと',
      DecisionMode.reasonEmotion => '理屈と感情のどちらか一方へ偏り過ぎないこと',
      DecisionMode.confrontAvoid => '感情的な応酬で対話の芽を摘まないこと',
      DecisionMode.forwardBackward => '本来の歩幅を見失わないこと',
    };
    final cadence = switch (period) {
      TimePeriod.week => '（重要な判断を週末へ一斉に先送りしないこと）。',
      TimePeriod.month => '（月初に急ぎ過ぎて月半ばに失速しないこと）。',
      TimePeriod.quarter => '（優先順位を広げ過ぎて力を分散させないこと）。',
      _ => '（年の途中で頻繁に方針を変えて積み上げを断たないこと）。',
    };
    return '$trap$fric$mWarn$cadence';
  }

  @override
  String get conclusionTitle => '周期の総括';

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
      TimePeriod.week => '今週',
      TimePeriod.month => '今月',
      TimePeriod.quarter => '今四半期',
      _ => '今年',
    };
    final conv = switch (profile.convergence) {
      'high' => '四柱・紫微・星回り・周期の各指標が高い一致を示し、$uの方向性は鮮明です',
      'moderate' => '主要な運気の層が$uの一つの軸へ収束しており、要所を押さえるほど整います',
      _ => '$uは追い風と試練が交差する局面の為、状況を見極めながら歩幅を整えるのが肝要です',
    };
    final cat = switch (category) {
      ReadingCategory.career => '仕事の軸',
      ReadingCategory.money => '資源の設計',
      ReadingCategory.love => '心の調和',
      ReadingCategory.study => '学びの深化',
      ReadingCategory.friends => '信頼の輪',
      ReadingCategory.general => '暮らしの指針',
      ReadingCategory.other => '大切な問い',
    };
    final mNote = _modeText(mode, lean);
    final cyc = switch (profile.cycleArchetype) {
      1 => '$uの$catは、迷いのない最初の一歩が道を開きます。',
      2 => '$uの$catは、丁寧な対話と協調が確かな支えになります。',
      3 => '$uの$catは、素直な発信と工夫が実りを引き寄せます。',
      4 => '$uの$catは、揺るがない習慣と基盤づくりが要となります。',
      5 => '$uの$catは、しなやかな転換力が新しい視界を広げます。',
      6 => '$uの$catは、誠実な気配りと信頼の積み重ねが鍵です。',
      7 => '$uの$catは、静かな見極めと本質への集中が力になります。',
      8 => '$uの$catは、手堅い実行と品質へのこだわりが結果を生みます。',
      _ => '$uの$catは、不要な重荷を整えて澄んだ余白をつくることが最善です。',
    };
    return '$conv。総じて$mNote。$cyc';
  }
}
