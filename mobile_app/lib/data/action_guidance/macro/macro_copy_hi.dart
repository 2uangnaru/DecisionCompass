import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted Hindi VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`).
///
/// Strictly uses Hindi danda `।` and NEVER emits Western `.` anywhere.
class MacroCopyHi extends MacroCopyPack {
  const MacroCopyHi();

  @override
  AppLocale get locale => AppLocale.hindi;

  String _season(int idx) => switch (idx % 4) {
    0 => 'वसंत ऋतु के नवीन प्रवाह',
    1 => 'ग्रीष्म ऋतु के विस्तार काल',
    2 => 'शरद ऋतु के संयम और परिपक्वता काल',
    _ => 'शीत ऋतु के गहन संचय काल',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => 'इस सप्ताह के दौरान',
      TimePeriod.month => 'इस माह के दौरान',
      TimePeriod.quarter => 'इस तिमाही के दौरान',
      TimePeriod.year => 'इस वर्ष के विस्तृत क्रम में',
      _ => 'इस कालखंड में',
    };
    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.pakshaText != null
          ? '${anchor.pakshaText} की साप्ताहिक गति के बीच'
          : 'साप्ताहिक ग्रह गति के बीच',
      TimePeriod.month => 'मासिक सूर्य संक्रांति और गोचर के प्रभाव में',
      TimePeriod.quarter => '${_season(profile.seasonIndex)} और गुरु-शनि संयोग के बीच',
      TimePeriod.year => 'वार्षिक गुरु और शनि गोचर के गहन प्रभाव में',
      _ => 'वर्तमान गोचर प्रभाव में',
    };
    final cat = switch (anchor.category) {
      ReadingCategory.career => 'कार्य और प्रगति के संदर्भ में',
      ReadingCategory.love => 'भावनाओं और आत्मीय जुड़ाव के संदर्भ में',
      ReadingCategory.money => 'संसाधनों के सुनियोजित प्रबंधन में',
      ReadingCategory.study => 'ज्ञानार्जन और कौशल विकास के संदर्भ में',
      ReadingCategory.friends => 'सामाजिक सहयोग और मैत्री के संदर्भ में',
      ReadingCategory.general => 'समग्र जीवन दिशा के संदर्भ में',
      ReadingCategory.other => 'आपके वर्तमान विचारणीय विषय के संदर्भ में',
    };
    final sign = anchor.zodiacText;
    final inter = switch (anchor.lean) {
      CosmicLean.first => sign != null
          ? 'यह गोचर आपकी $sign प्रकृति को स्पष्ट और सकारात्मक संबल दे रहा है'
          : 'यह गोचर आपके प्रयासों को स्पष्ट और सकारात्मक संबल दे रहा है',
      CosmicLean.second => sign != null
          ? 'यह गोचर आपकी $sign प्रकृति को धैर्य, संयम और ठोस आधार चुनने की प्रेरणा देता है'
          : 'यह गोचर धैर्य, संयम और ठोस आधार चुनने की प्रेरणा देता है',
      CosmicLean.balanced => sign != null
          ? 'ग्रहों की गति और आपकी $sign प्रकृति शांत संतुलन में विद्यमान हैं'
          : 'ग्रहों की गति इस समय शांत संतुलन में विद्यमान है',
    };
    return '$pfx $transit, $cat, $inter।';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    final planet = switch (profile.planetArchetype) {
      'jupiter_flow' => 'गुरु का शुभ प्रभाव व्यापक दृष्टिकोण और रचनात्मक अवसरों को खोल रहा है',
      'saturn_structure' => 'शनि का प्रभाव अनुशासन, दीर्घकालिक व्यवस्था और धैर्यपूर्ण निर्माण को प्रमुख बना रहा है',
      'mars_drive' => 'मंगल का तेज निर्णायक पहल को जगाता है और दबाव में संतुलन की परीक्षा लेता है',
      'venus_harmony' => 'शुक्र का सौम्य योग आपसी सामंजस्य और मधुर संवाद को प्रोत्साहन देता है',
      'mercury_review' => 'बुध का संकेत संवाद, समय-सारणी और शर्तों की बारीक जांच की याद दिलाता है',
      _ => 'सूर्य की स्पष्टता आपके प्रमुख लक्ष्यों को निखार रही है',
    };
    final cycle = switch (profile.cycleArchetype) {
      1 => 'तथा आपका व्यक्तिगत चक्र नई शुरुआत के लिए अनुकूल आधार बना रहा है।',
      2 => 'तथा आपका व्यक्तिगत चक्र सहयोग और धैर्यपूर्ण संवाद को बल दे रहा है।',
      3 => 'तथा आपका व्यक्तिगत चक्र रचनात्मक अभिव्यक्ति को सहज बना रहा है।',
      4 => 'तथा आपका व्यक्तिगत चक्र सुदृढ़ व्यवस्था और नियमितता को महत्व देता है।',
      5 => 'तथा आपका व्यक्तिगत चक्र लचीलेपन और नए अनुभवों का संकेत देता है।',
      6 => 'तथा आपका व्यक्तिगत चक्र उत्तरदायित्व और आत्मीय विश्वास को गहरा करता है।',
      7 => 'तथा आपका व्यक्तिगत चक्र शांत चिंतन और गहन समीक्षा के पक्ष में है।',
      8 => 'तथा आपका व्यक्तिगत चक्र ठोस परिणाम और व्यावहारिक उपलब्धि की ओर ले जाता है।',
      _ => 'तथा आपका व्यक्तिगत चक्र पुराने बोझ को समेटकर सरलता लाने के लिए श्रेष्ठ है।',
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
      'steady_tail' => 'सहायक प्रवाह सहज है और बाहरी अवरोध अपेक्षाकृत कम हैं',
      'opportunity_wave' => 'उत्साहजनक अवसरों के साथ तीव्र परिवर्तन की लहरें भी सक्रिय हैं',
      'quiet_build' => 'बाहरी गति शांत है जबकि भीतर से परिस्थितियां परिपक्व हो रही हैं',
      _ => 'बाहरी व्यस्तता और दबाव स्पष्ट रूप से बढ़ सकते हैं',
    };
    final scope = switch (period) {
      TimePeriod.week => 'साप्ताहिक दृष्टि से',
      TimePeriod.month => 'मासिक दृष्टि से',
      TimePeriod.quarter => 'तिमाही दृष्टि से',
      _ => 'वार्षिक दृष्टि से',
    };
    return '$tension। $scope ${_modeText(mode, lean)}।';
  }

  String _modeText(DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return 'दोनों पक्ष समान भार रखते हैं, अतः लचीला रुख रखकर चरणबद्ध निर्णय लेना उत्तम है';
    }
    final first = lean == CosmicLean.first;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? 'स्पष्ट तैयारी के साथ सकारात्मक स्वीकृति और प्रथम चरण प्रारंभ करना उपयुक्त है'
          : 'अस्पष्ट प्रस्तावों से विनम्र दूरी बनाकर मुख्य लक्ष्य सुरक्षित रखना श्रेयस्कर है',
      DecisionMode.actWait => first
          ? 'विचारों को अनुशासित कर्म में बदलने से ठोस गति प्राप्त होगी'
          : 'संयम के साथ आधार सुदृढ़ करना और उपयुक्त समय की प्रतीक्षा करना लाभदायक रहेगा',
      DecisionMode.advanceRetreat => first
          ? 'आत्मविश्वास के साथ आगे बढ़कर अपनी भूमिका का विस्तार करना उचित है'
          : 'अनावश्यक विस्तार समेटकर मुख्य आधार मजबूत करना अधिक समझदारी है',
      DecisionMode.stayGo => first
          ? 'वर्तमान स्थिति में गहराई और दक्षता बढ़ाना दीर्घकालिक लाभ देगा'
          : 'नए परिवेश की ओर सुव्यवस्थित बदलाव की योजना बनाना उपयोगी सिद्ध होगा',
      DecisionMode.keepLetGo => first
          ? 'अर्जित मूल्यों और विश्वसनीय व्यवस्था को निरंतर संभालना उचित है'
          : 'पुराने अनुपयोगी भार को सहजता से छोड़ना नई ऊर्जा का मार्ग खोलेगा',
      DecisionMode.commitWithdraw => first
          ? 'पारदर्शी संकल्प और निष्ठा से दीर्घकालिक विश्वास सुदृढ़ होगा'
          : 'अस्पष्ट बंधनों को हल्का रखकर अपनी स्वायत्तता बचाना बेहतर है',
      DecisionMode.leftRight => first
          ? 'शांत अवलोकन और गहन श्रवण से सटीक सूझबूझ प्राप्त होगी'
          : 'अपना दृष्टिकोण स्पष्ट रूप से रखकर सकारात्मक पहल करना प्रभावी रहेगा',
      DecisionMode.reasonEmotion => first
          ? 'तथ्यों और व्यवस्थित विवेक को प्राथमिकता देने से निर्णय सधे रहेंगे'
          : 'हृदय की शांत अनुभूति और अंतर्ज्ञान का सम्मान करना संतुलन लाएगा',
      DecisionMode.confrontAvoid => first
          ? 'स्पष्ट और सौम्य संवाद द्वारा पुरानी उलझन सुलझाना हितकर है'
          : 'व्यर्थ के विवाद से दूरी बनाकर मन की शांति सुरक्षित रखना उत्तम है',
      DecisionMode.forwardBackward => 'संतुलित गति और स्पष्ट लक्ष्य के साथ आगे बढ़ें',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final u = switch (period) {
      TimePeriod.week => 'सप्ताह',
      TimePeriod.month => 'माह',
      TimePeriod.quarter => 'तिमाही',
      _ => 'वर्ष',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' => 'इस $u के पूर्वार्ध में अनुकूलता अधिक प्रबल है, इसलिए मुख्य कार्य पहले साधकर उत्तरार्ध में स्थिरता बनाए रखें।',
      'back_loaded' => 'इस $u का आरंभिक भाग तैयारी के लिए है और उत्तरार्ध में गति स्पष्ट रूप से निखरेगी, अतः नीचे दिए शुभ अंतरालों के लिए आधार तैयार रखें।',
      'mid_peak' => 'इस $u का मध्य चरण सर्वाधिक प्रभावी है, जहां पूर्व तैयारी को ठोस परिणाम में बदला जा सकता है।',
      'wave' => 'इस $u में ऊर्जा लहरों की भांति घटती-बढ़ती रहेगी, इसलिए लक्ष्य को छोटे चरणों में बांटकर नीचे के अनुकूल समय का लाभ उठाएं।',
      _ => 'पूरे $u में ऊर्जा का प्रवाह संतुलित और निरंतर बना रहेगा, जो अनुशासित प्रगति के लिए उत्तम है।',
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
      TimePeriod.week => 'सप्ताह की दिशा: ',
      TimePeriod.month => 'माह का केंद्र: ',
      TimePeriod.quarter => 'तिमाही दृष्टिकोण: ',
      _ => 'वार्षिक दिशा: ',
    };
    final u = switch (period) {
      TimePeriod.week => 'इस सप्ताह',
      TimePeriod.month => 'इस माह',
      TimePeriod.quarter => 'इस तिमाही में',
      _ => 'इस वर्ष',
    };
    final stance = switch (lean) {
      CosmicLean.first => 'सक्रिय पहल के साथ',
      CosmicLean.second => 'सुदृढ़ संयम के साथ',
      CosmicLean.balanced => 'संतुलित लय के साथ',
    };
    final domain = switch (category) {
      ReadingCategory.career => '$u कार्यक्षेत्र में $stance प्रमुख उत्तरदायित्वों और स्पष्ट समन्वय पर ध्यान केंद्रित करें।',
      ReadingCategory.money => '$u संसाधन नियोजन में $stance पारदर्शी बजट और सुरक्षित संचय को प्राथमिकता दें।',
      ReadingCategory.love => '$u आत्मीय जुड़ाव में $stance संवेदनशील संवाद और आपसी विश्वास को पोषित करें।',
      ReadingCategory.study => '$u अध्ययन में $stance मूल सिद्धांतों को सुदृढ़ कर नियमित अभ्यास से जोड़ें।',
      ReadingCategory.friends => '$u सामाजिक मेलजोल में $stance विश्वसनीय मित्रों और स्वस्थ सीमाओं का सम्मान करें।',
      ReadingCategory.general => '$u समग्र दिनचर्या में $stance सबसे सार्थक दीर्घकालिक लक्ष्य को केंद्र में रखें।',
      ReadingCategory.other => '$u इस विषय पर $stance ठोस तथ्यों की क्रमबद्ध समीक्षा करके आगे बढ़ें।',
    };
    final mStep = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second ? 'अपनी सीमाओं को स्पष्ट रखकर चयन करें।' : 'सुसंगत अवसर को आत्मविश्वास से अपनाएं।',
      DecisionMode.actWait => lean == CosmicLean.second ? 'पूरी तैयारी के बाद ही निर्णायक कदम उठाएं।' : 'योजना को शीघ्र व्यवस्थित क्रियान्वयन में लाएं।',
      DecisionMode.advanceRetreat => lean == CosmicLean.second ? 'अतिरिक्त भार कम कर आधार को मजबूत बनाएं।' : 'तैयार मोर्चे पर निश्चयपूर्वक आगे बढ़ें।',
      DecisionMode.stayGo => lean == CosmicLean.second ? 'नए चरण के लिए व्यवस्थित सेतु तैयार करें।' : 'वर्तमान आधार में दक्षता को और गहरा करें।',
      DecisionMode.keepLetGo => lean == CosmicLean.second ? 'अनुपयोगी कार्यों को सहजता से विदा करें।' : 'सिद्ध मूल्यों की निष्ठापूर्वक रक्षा करें।',
      DecisionMode.commitWithdraw => lean == CosmicLean.second ? 'हल्के और स्पष्ट दायित्व ही स्वीकारें।' : 'दिए गए वचन को पारदर्शिता से निभाएं।',
      DecisionMode.leftRight => lean == CosmicLean.second ? 'अपने विचार संयम और स्पष्टता से प्रस्तुत करें।' : 'पहले शांत मन से पूर्ण परिदृश्य समझें।',
      DecisionMode.reasonEmotion => lean == CosmicLean.second ? 'आंतरिक शांति देने वाले संकेत को महत्व दें।' : 'तर्कसंगत मानदंडों पर निर्णय टिकाएं।',
      DecisionMode.confrontAvoid => lean == CosmicLean.second ? 'सौम्य कूटनीति से तनाव को शांत होने दें।' : 'सीधे और सम्मानजनक संवाद से विषय स्पष्ट करें।',
      DecisionMode.forwardBackward => 'स्थिर और सजग गति बनाए रखें।',
    };
    return '$prefix$domain $mStep';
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
      TimePeriod.week => 'इस सप्ताह',
      TimePeriod.month => 'इस माह',
      TimePeriod.quarter => 'इस तिमाही में',
      _ => 'इस वर्ष',
    };
    final trap = switch (category) {
      ReadingCategory.career => '$u गौण कार्यों का बोझ बढ़ाकर मुख्य गुणवत्ता को कमजोर करना',
      ReadingCategory.money => '$u तात्कालिक उत्साह में संसाधन अनुशासन को ढीला छोड़ देना',
      ReadingCategory.love => '$u अनकही अपेक्षाओं को मन में दबाकर दूरी बढ़ने देना',
      ReadingCategory.study => '$u बिना गहराई के बार-बार अध्ययन विषय बदलते रहना',
      ReadingCategory.friends => '$u अपनी ऊर्जा सीमा से अधिक सामाजिक वादे कर लेना',
      ReadingCategory.general => '$u स्पष्ट प्राथमिकता के बिना अनेक दिशाओं में शक्ति बांट देना',
      ReadingCategory.other => '$u अधूरे तथ्यों के आधार पर शीघ्र अंतिम निष्कर्ष निकाल लेना',
    };
    final fric = profile.mercuryRetrograde &&
            (period == TimePeriod.week || period == TimePeriod.month)
        ? '। संवाद और समय-सारणी की जांच में लापरवाही से बचें'
        : profile.planetArchetype == 'saturn_structure'
        ? '। अत्यधिक कठोरता से स्वयं को थकाने की प्रवृत्ति से बचें'
        : '। मध्य समीक्षा की अनदेखी करने से बचें';
    final mWarn = switch (mode) {
      DecisionMode.yesNo => 'तथा बाहरी दबाव में अस्पष्ट स्वीकृति न दें',
      DecisionMode.actWait => 'तथा धैर्यपूर्ण तैयारी को आलस्य न बनने दें',
      DecisionMode.advanceRetreat => 'तथा क्षमता से अधिक विस्तार कर थकान न बढ़ाएं',
      DecisionMode.stayGo => 'तथा क्षणिक बेचैनी में स्थिर आधार न हिलाएं',
      DecisionMode.keepLetGo => 'तथा समय बीत चुकी आदतों से न चिपके रहें',
      DecisionMode.commitWithdraw => 'तथा अस्पष्ट दायित्वों से स्वयं को न बांधें',
      DecisionMode.leftRight => 'तथा सुनने और बोलने का संतुलन न खोएं',
      DecisionMode.reasonEmotion => 'तथा विवेक और संवेदनशीलता में से किसी एक की अनदेखी न करें',
      DecisionMode.confrontAvoid => 'तथा क्षणिक आवेश में छोटे मतभेद को बड़ा न बनने दें',
      DecisionMode.forwardBackward => 'तथा अपनी लय को भटकने न दें',
    };
    final cadence = switch (period) {
      TimePeriod.week => ' (सप्ताह के अंत में सभी बड़े निर्णय एक साथ टालने से बचें)।',
      TimePeriod.month => ' (माह के आरंभ में जल्दबाजी कर मध्य में गति खोने से बचें)।',
      TimePeriod.quarter => ' (अत्यधिक प्राथमिकताओं में ऊर्जा बिखेरने से बचें)।',
      _ => ' (वर्ष के मध्य में अचानक दिशा बदलकर संचित गति तोड़ने से बचें)।',
    };
    return '$trap$fric $mWarn$cadence';
  }

  @override
  String get conclusionTitle => 'कालखंड का सार';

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
      TimePeriod.week => 'इस सप्ताह',
      TimePeriod.month => 'इस माह',
      TimePeriod.quarter => 'इस तिमाही',
      _ => 'इस वर्ष',
    };
    final conv = switch (profile.convergence) {
      'high' => 'दशा, गोचर और व्यक्तिगत चक्र के प्रबल सामंजस्य से $u की दिशा अत्यंत स्पष्ट दिख रही है',
      'moderate' => 'आपकी कुंडली के प्रमुख संकेत $u में एक मुख्य धारा की ओर झुकते हैं, बस बीच-बीच में संतुलन बनाए रखें',
      _ => '$u में अवसर और परीक्षा दोनों साथ चल रहे हैं, इसलिए संयमित गति सबसे प्रभावी रहेगी',
    };
    final cat = switch (category) {
      ReadingCategory.career => 'कार्य दिशा',
      ReadingCategory.money => 'संसाधन व्यवस्था',
      ReadingCategory.love => 'भावनात्मक सामंजस्य',
      ReadingCategory.study => 'ज्ञान साधना',
      ReadingCategory.friends => 'विश्वसनीय सहयोग',
      ReadingCategory.general => 'समग्र जीवन क्रम',
      ReadingCategory.other => 'इस मुख्य विषय',
    };
    final mNote = _modeText(mode, lean);
    final cyc = switch (profile.cycleArchetype) {
      1 => '$u में $cat का मूल सूत्र स्पष्ट और सधी हुई शुरुआत है।',
      2 => '$u में $cat का मूल सूत्र धैर्यपूर्ण संवाद और सहयोग है।',
      3 => '$u में $cat का मूल सूत्र रचनात्मक अभिव्यक्ति को ठोस रूप देना है।',
      4 => '$u में $cat का मूल सूत्र सुदृढ़ अनुशासन और मजबूत आधार बनाना है।',
      5 => '$u में $cat का मूल सूत्र संतुलित लचीलेपन के साथ बदलाव अपनाना है।',
      6 => '$u में $cat का मूल सूत्र निष्ठा, उत्तरदायित्व और आपसी विश्वास है।',
      7 => '$u में $cat का मूल सूत्र शांत समीक्षा और गहरी परख है।',
      8 => '$u में $cat का मूल सूत्र ठोस परिणामों पर केंद्रित कर्म है।',
      _ => '$u में $cat का मूल सूत्र पुराने बोझ को सरल कर नया मार्ग खोलना है।',
    };
    return '$conv। निष्कर्षतः $mNote। $cyc';
  }
}
