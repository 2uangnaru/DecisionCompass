import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted Thai VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`).
class MacroCopyTh extends MacroCopyPack {
  const MacroCopyTh();

  @override
  AppLocale get locale => AppLocale.thai;

  String _season(int idx) => switch (idx % 4) {
    0 => 'จังหวะเปลี่ยนผ่านฤดูเริ่มต้น',
    1 => 'จังหวะพลังขยายตัวกลางปี',
    2 => 'จังหวะเก็บเกี่ยวและกลั่นกรอง',
    _ => 'จังหวะสะสมฐานความมั่นคง',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => 'ในรอบสัปดาห์นี้',
      TimePeriod.month => 'ในรอบเดือนนี้',
      TimePeriod.quarter => 'ตลอดไตรมาสนี้',
      TimePeriod.year => 'ในภาพรวมตลอดปีนี้',
      _ => 'ในรอบเวลานี้',
    };
    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.moonPhaseText != null
          ? 'ท่ามกลางจังหวะรายสัปดาห์ของ${anchor.moonPhaseText}'
          : 'ท่ามกลางกระแสเวลาประจำสัปดาห์',
      TimePeriod.month => 'ภายใต้วงโคจรสุริยะประจำเดือน',
      TimePeriod.quarter => 'ผ่าน${_season(profile.seasonIndex)}',
      TimePeriod.year => 'ภายใต้วงโคจรดาวพฤหัสและดาวเสาร์ประจำปี',
      _ => 'ภายใต้กระแสเวลาปัจจุบัน',
    };
    final cat = switch (anchor.category) {
      ReadingCategory.career => 'ในด้านหน้าที่การงาน',
      ReadingCategory.love => 'ในด้านความผูกพันทางใจ',
      ReadingCategory.money => 'ในด้านการบริหารจัดการทรัพยากร',
      ReadingCategory.study => 'ในด้านการเรียนรู้และพัฒนาทักษะ',
      ReadingCategory.friends => 'ในด้านมิตรภาพและการร่วมมือ',
      ReadingCategory.general => 'ในภาพรวมของทิศทางชีวิต',
      ReadingCategory.other => 'ในประเด็นที่คุณกำลังไตร่ตรอง',
    };
    final elem = anchor.elementText;
    final inter = switch (anchor.lean) {
      CosmicLean.first => elem != null
          ? 'กระแสเวลาช่วยเกื้อหนุน$elemของคุณให้ก้าวหน้าได้อย่างคล่องตัว'
          : 'กระแสเวลาช่วยเกื้อหนุนการก้าวไปข้างหน้าของคุณอย่างราบรื่น',
      CosmicLean.second => elem != null
          ? 'กระแสเวลาชวนให้$elemของคุณเน้นความสุขุมและวางรากฐานอย่างรอบคอบ'
          : 'กระแสเวลาชวนให้เน้นความสุขุมและวางรากฐานอย่างรอบคอบ',
      CosmicLean.balanced => elem != null
          ? 'พลังแห่งกาลเวลาและ$elemของคุณอยู่ในภาวะสมดุลอันสงบนิ่ง'
          : 'พลังแห่งกาลเวลาอยู่ในภาวะสมดุลอันสงบนิ่ง',
    };
    return '$pfx $transit $cat $inter';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    final planet = switch (profile.planetArchetype) {
      'jupiter_flow' => 'อิทธิพลดาวพฤหัสเปิดมุมมองกว้างและโอกาสที่เอื้อต่อการเติบโต',
      'saturn_structure' => 'อิทธิพลดาวเสาร์เน้นวินัย โครงสร้างที่มั่นคง และความอดทนระยะยาว',
      'mars_drive' => 'อิทธิพลดาวอังคารกระตุ้นพลังลงมือทำควบคู่กับการทดสอบความนิ่งใจ',
      'venus_harmony' => 'อิทธิพลดาวศุกร์ช่วยประสานความเข้าใจและสร้างความร่วมมือที่ราบรื่น',
      'mercury_review' => 'อิทธิพลดาวพุธเตือนให้ตรวจทานรายละเอียด นัดหมาย และการสื่อสารให้ถี่ถ้วน',
      _ => 'อิทธิพลสุริยะช่วยส่องให้เห็นเป้าหมายสำคัญได้อย่างชัดเจน',
    };
    final cycle = switch (profile.cycleArchetype) {
      1 => 'สอดรับกับรอบพลังแห่งการเริ่มต้นใหม่ที่ชัดเจน',
      2 => 'สอดรับกับรอบพลังแห่งการประสานงานและการรับฟังอย่างใจเย็น',
      3 => 'สอดรับกับรอบพลังแห่งการสื่อสารและความคิดสร้างสรรค์',
      4 => 'สอดรับกับรอบพลังแห่งการวางระบบและสร้างความมั่นคง',
      5 => 'สอดรับกับรอบพลังแห่งการปรับตัวและความยืดหยุ่น',
      6 => 'สอดรับกับรอบพลังแห่งความรับผิดชอบและความไว้วางใจ',
      7 => 'สอดรับกับรอบพลังแห่งการไตร่ตรองและตรวจสอบเชิงลึก',
      8 => 'สอดรับกับรอบพลังแห่งการเก็บเกี่ยวผลลัพธ์ที่เป็นรูปธรรม',
      _ => 'สอดรับกับรอบพลังแห่งการคลี่คลายและจัดระเบียบสิ่งค้างคา',
    };
    return '$planet $cycle';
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
      'steady_tail' => 'แรงหนุนโดยรวมไหลลื่นและมีแรงต้านน้อย',
      'opportunity_wave' => 'โอกาสที่เปิดกว้างมาพร้อมกระแสความเปลี่ยนแปลงที่เคลื่อนไหวเร็ว',
      'quiet_build' => 'บรรยากาศภายนอกค่อนข้างนิ่งเพื่อให้ปัจจัยเชิงลึกค่อยๆ สุกงอม',
      _ => 'แรงเสียดทานและปัจจัยรอบข้างค่อนข้างซับซ้อนต้องใช้ความนิ่ง',
    };
    final scope = switch (period) {
      TimePeriod.week => 'ในระดับรายสัปดาห์',
      TimePeriod.month => 'ในระดับรายเดือน',
      TimePeriod.quarter => 'ในระดับรายไตรมาส',
      _ => 'ในมุมมองระยะยาวทั้งปี',
    };
    return '$tension $scope ${_modeText(mode, lean)}';
  }

  String _modeText(DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return 'ทั้งสองทางมีน้ำหนักใกล้เคียงกัน ควรคงความยืดหยุ่นและทดลองเป็นขั้นตอนก่อนตัดสินใจใหญ่';
    }
    final first = lean == CosmicLean.first;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? 'จังหวะเอื้อให้ตอบรับอย่างมีแผนและเริ่มวางก้าวแรกอย่างมั่นใจ'
          : 'การปฏิเสธข้อเสนอที่ยังไม่ชัดเจนอย่างสุภาพจะช่วยรักษาพลังไว้กับเรื่องสำคัญ',
      DecisionMode.actWait => first
          ? 'การเปลี่ยนแผนเป็นการลงมือทำอย่างเป็นขั้นเป็นตอนจะสร้างความได้เปรียบ'
          : 'การรอจังหวะควบคู่กับการเตรียมฐานให้แน่นจะช่วยเลี่ยงความสิ้นเปลือง',
      DecisionMode.advanceRetreat => first
          ? 'กระแสเปิดทางให้รุกคืบและยกระดับบทบาทอย่างมั่นคง'
          : 'การถอยปรับรูปขบวนและลดภาระส่วนเกินจะช่วยรักษาความแข็งแรงระยะยาว',
      DecisionMode.stayGo => first
          ? 'พื้นที่เดิมยังมีคุณค่าให้ต่อยอดและพัฒนาความเชี่ยวชาญได้อีกมาก'
          : 'ถึงเวลาวางแผนขยับขยายสู่สภาพแวดล้อมใหม่ที่สอดคล้องกับเป้าหมายมากขึ้น',
      DecisionMode.keepLetGo => first
          ? 'สิ่งที่คุณดูแลอยู่ยังคงมีแก่นสารควรค่าแก่การรักษาอย่างสม่ำเสมอ'
          : 'การปล่อยวางภาระที่หมดความจำเป็นจะเปิดพื้นที่ให้พลังใหม่เข้ามา',
      DecisionMode.commitWithdraw => first
          ? 'การสร้างข้อตกลงที่โปร่งใสจะช่วยต่อยอดความเชื่อมั่นได้ยาวนาน'
          : 'การลดข้อผูกมัดที่คลุมเครือจะช่วยให้คุณคงอิสระในการตัดสินใจ',
      DecisionMode.leftRight => first
          ? 'การรับฟังและสังเกตอย่างสงบจะมอบมุมมองที่ลึกซึ้งยิ่งกว่า'
          : 'การแสดงจุดยืนอย่างสร้างสรรค์และเปิดบทสนทนาจะช่วยขับเคลื่อนสถานการณ์',
      DecisionMode.reasonEmotion => first
          ? 'การยึดข้อมูลจริงและหลักเหตุผลที่ชัดเจนคือเข็มทิศที่แม่นยำที่สุด'
          : 'การรับฟังความรู้สึกแท้จริงและสัญชาตญาณอันสงบจะนำสู่ทางที่ลงตัว',
      DecisionMode.confrontAvoid => first
          ? 'การพูดคุยตรงไปตรงมาอย่างให้เกียรติจะช่วยคลายปมที่ค้างคาได้เร็วขึ้น'
          : 'การรักษาระยะห่างอย่างนุ่มนวลและเลี่ยงการปะทะจะช่วยถนอมพลังใจ',
      DecisionMode.forwardBackward => 'ควรปรับจังหวะการเดินหน้าให้สอดคล้องกับศักยภาพจริง',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final u = switch (period) {
      TimePeriod.week => 'สัปดาห์นี้',
      TimePeriod.month => 'เดือนนี้',
      TimePeriod.quarter => 'ไตรมาสนี้',
      _ => 'ปีนี้',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' => 'พลังใน$uโดดเด่นในช่วงแรก เหมาะกับการเร่งวางแกนหลักก่อนแล้วค่อยประคองจังหวะในช่วงท้าย',
      'back_loaded' => 'ช่วงต้นของ$uเน้นสะสมพลังและจะเปิดสว่างชัดขึ้นในครึ่งหลัง ควรเตรียมพร้อมรับช่วงจังหวะดีด้านล่าง',
      'mid_peak' => 'จุดรวมพลังที่ดีที่สุดอยู่ในช่วงกลางของ$u เหมาะกับการเตรียมตัวช่วงต้นและลงมือเต็มที่ในช่วงกลาง',
      'wave' => 'จังหวะของ$uเคลื่อนตัวขึ้นลงเป็นระลอก จึงควรแบ่งเป้าหมายเป็นช่วงสั้นและอาศัยช่วงเวลาเด่นด้านล่าง',
      _ => 'กระแสพลังตลอด$uมีความสม่ำเสมอสูง เอื้อต่อการลงมือทำอย่างมีวินัยต่อเนื่องจนเกิดผลชัด',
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
      TimePeriod.week => 'ทิศทางสัปดาห์นี้: ',
      TimePeriod.month => 'โฟกัสเดือนนี้: ',
      TimePeriod.quarter => 'มุมมองไตรมาสนี้: ',
      _ => 'เข็มทิศประจำปี: ',
    };
    final u = switch (period) {
      TimePeriod.week => 'สัปดาห์นี้',
      TimePeriod.month => 'เดือนนี้',
      TimePeriod.quarter => 'ไตรมาสนี้',
      _ => 'ปีนี้',
    };
    final stance = switch (lean) {
      CosmicLean.first => 'เดินหน้าอย่างชัดเจน',
      CosmicLean.second => 'วางรากฐานอย่างรอบคอบ',
      CosmicLean.balanced => 'รักษาสมดุลอย่างยืดหยุ่น',
    };
    final domain = switch (category) {
      ReadingCategory.career => 'จัดลำดับงานสำคัญของ$uโดยเน้น$stanceและสื่อสารเป้าหมายร่วมกันให้ชัดเจน',
      ReadingCategory.money => 'วางแผนงบประมาณและทรัพยากรของ$uโดยเน้น$stanceพร้อมสำรองความยืดหยุ่นไว้เสมอ',
      ReadingCategory.love => 'ดูแลความผูกพันใน$uโดยเน้น$stanceผ่านการรับฟังอย่างจริงใจและให้เกียรติกัน',
      ReadingCategory.study => 'วางตารางพัฒนาทักษะใน$uโดยเน้น$stanceและนำความรู้มาฝึกใช้จริงอย่างต่อเนื่อง',
      ReadingCategory.friends => 'สานสัมพันธ์กับคนรอบตัวใน$uโดยเน้น$stanceและเลือกใช้เวลากับกัลยาณมิตร',
      ReadingCategory.general => 'กำหนดแกนหลักของ$uโดยเน้น$stanceเพื่อทุ่มพลังให้เรื่องที่มีคุณค่าระยะยาว',
      ReadingCategory.other => 'จัดการประเด็นที่ค้างใจใน$uโดยเน้น$stanceพร้อมตรวจเช็กข้อมูลจริงในแต่ละขั้น',
    };
    final mStep = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second ? 'และรักษากรอบการเลือกอย่างมั่นคง' : 'และเปิดรับโอกาสที่สอดคล้องที่สุด',
      DecisionMode.actWait => lean == CosmicLean.second ? 'โดยเตรียมความพร้อมให้ครบก่อนเร่งเครื่อง' : 'โดยเปลี่ยนแผนเป็นการลงมือทำจริง',
      DecisionMode.advanceRetreat => lean == CosmicLean.second ? 'โดยปรับลดภาระที่ไม่จำเป็นก่อนขยายตัว' : 'โดยก้าวขึ้นรับบทบาทสำคัญอย่างมั่นใจ',
      DecisionMode.stayGo => lean == CosmicLean.second ? 'โดยวางแผนเปลี่ยนผ่านอย่างเป็นระบบ' : 'โดยต่อยอดความมั่นคงจากฐานเดิมให้ลึกซึ้ง',
      DecisionMode.keepLetGo => lean == CosmicLean.second ? 'โดยปล่อยวางภาระเดิมที่เกินความจำเป็น' : 'โดยดูแลคุณค่าหลักที่มีอยู่ให้มั่นคง',
      DecisionMode.commitWithdraw => lean == CosmicLean.second ? 'โดยคงข้อผูกมัดเท่าที่บริหารได้จริง' : 'โดยยึดมั่นในข้อตกลงอย่างโปร่งใส',
      DecisionMode.leftRight => lean == CosmicLean.second ? 'โดยเสนอความคิดเห็นอย่างชัดเจนสร้างสรรค์' : 'โดยสังเกตและเก็บข้อมูลให้รอบด้านก่อน',
      DecisionMode.reasonEmotion => lean == CosmicLean.second ? 'โดยรับฟังความสงบจากภายในใจควบคู่กัน' : 'โดยยึดหลักเกณฑ์และข้อเท็จจริงที่พิสูจน์ได้',
      DecisionMode.confrontAvoid => lean == CosmicLean.second ? 'โดยคลี่คลายความตึงเครียดด้วยความนุ่มนวล' : 'โดยเปิดใจคุยตรงประเด็นเพื่อแก้ปัญหาที่ต้นเหตุ',
      DecisionMode.forwardBackward => 'โดยประคองจังหวะอย่างมีสติ',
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
      TimePeriod.week => 'ในสัปดาห์นี้',
      TimePeriod.month => 'ในเดือนนี้',
      TimePeriod.quarter => 'ในไตรมาสนี้',
      _ => 'ในปีนี้',
    };
    final trap = switch (category) {
      ReadingCategory.career => 'รับภาระงานรองมากเกินไป$uจนคุณภาพของเป้าหมายหลักลดทอนลง',
      ReadingCategory.money => 'ปล่อยปละละเลยวินัยงบประมาณ$uเพราะความคึกคักชั่วคราว',
      ReadingCategory.love => 'เก็บความไม่สบายใจไว้โดยไม่สื่อสาร$uจนเกิดระยะห่างโดยไม่จำเป็น',
      ReadingCategory.study => 'เปลี่ยนหัวข้อเรียนรู้บ่อยเกินไป$uจนขาดความเชี่ยวชาญเชิงลึก',
      ReadingCategory.friends => 'รับปากนัดหมายเกินกำลัง$uจนกระทบเวลาพักผ่อนของตนเอง',
      ReadingCategory.general => 'กระจายพลังไปยังหลายเรื่องพร้อมกัน$uโดยขาดจุดโฟกัสที่ชัด',
      ReadingCategory.other => 'รีบสรุปผล$uจากข้อมูลเพียงด้านเดียวโดยไม่ทบทวนซ้ำ',
    };
    final fric = profile.mercuryRetrograde &&
            (period == TimePeriod.week || period == TimePeriod.month)
        ? 'ควรตรวจทานรายละเอียดการนัดหมายและข้อความให้รอบคอบ'
        : profile.planetArchetype == 'saturn_structure'
        ? 'ระวังความตึงเครียดจากการกดดันตนเองมากเกินพอดี'
        : 'อย่าละเลยการทบทวนทิศทางระหว่างทาง';
    final mWarn = switch (mode) {
      DecisionMode.yesNo => 'และอย่าตอบรับหรือปฏิเสธเพราะแรงกดดันชั่วครู่',
      DecisionMode.actWait => 'และอย่าสับสนระหว่างการรออย่างมีแผนกับการผัดวันประกันพรุ่ง',
      DecisionMode.advanceRetreat => 'และอย่าเร่งรุกจนเกินกำลังสำรองของตนเอง',
      DecisionMode.stayGo => 'และอย่าด่วนรื้อฐานที่มั่นคงเพราะความเบื่อหน่ายชั่วคราว',
      DecisionMode.keepLetGo => 'และอย่ายึดติดภาระเก่าที่หมดพลังขับเคลื่อนแล้ว',
      DecisionMode.commitWithdraw => 'และอย่ารับปากข้อผูกมัดที่คลุมเครือเกินจริง',
      DecisionMode.leftRight => 'และอย่าเสียสมดุลระหว่างการรับฟังกับการแสดงจุดยืน',
      DecisionMode.reasonEmotion => 'และอย่าแยกเหตุผลออกจากความรู้สึกแท้จริงอย่างสุดโต่ง',
      DecisionMode.confrontAvoid => 'และอย่าปล่อยให้อารมณ์ชั่ววูบขยายความขัดแย้งเล็กน้อย',
      DecisionMode.forwardBackward => 'และอย่าละทิ้งจังหวะการทบทวนตนเอง',
    };
    final cadence = switch (period) {
      TimePeriod.week => '(หลีกเลี่ยงการอัดการตัดสินใจสำคัญทั้งหมดไว้ช่วงท้ายสัปดาห์)',
      TimePeriod.month => '(หลีกเลี่ยงการเร่งรีบช่วงต้นเดือนจนหมดแรงกลางทาง)',
      TimePeriod.quarter => '(หลีกเลี่ยงการกระจายทรัพยากรจนเป้าหมายไตรมาสพร่ามัว)',
      _ => '(หลีกเลี่ยงการเปลี่ยนทิศทางกะทันหันกลางปีจนจังหวะสะสมขาดตอน)',
    };
    return '$trap $fric $mWarn $cadence';
  }

  @override
  String get conclusionTitle => 'บทสรุปประจำรอบเวลา';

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
      TimePeriod.week => 'สัปดาห์นี้',
      TimePeriod.month => 'เดือนนี้',
      TimePeriod.quarter => 'ไตรมาสนี้',
      _ => 'ปีนี้',
    };
    final conv = switch (profile.convergence) {
      'high' => 'สัญญาณจากดวงดาว จังหวะเวลา และรอบพลังเฉพาะตัวสอดประสานไปในทิศทางเดียวกันอย่างชัดเจนสำหรับ$u',
      'moderate' => 'ภาพรวมส่วนใหญ่ของ$uเอนเอียงไปในแกนหลักเดียวกันโดยมีจังหวะให้ปรับสมดุลเป็นระยะ',
      _ => 'ตลอด$uมีทั้งแรงหนุนและบททดสอบสลับกัน การอ่านจังหวะก่อนทุ่มพลังจึงสำคัญที่สุด',
    };
    final cat = switch (category) {
      ReadingCategory.career => 'เส้นทางการงาน',
      ReadingCategory.money => 'การบริหารทรัพยากร',
      ReadingCategory.love => 'ความผูกพันทางใจ',
      ReadingCategory.study => 'การพัฒนาความรู้',
      ReadingCategory.friends => 'สายสัมพันธ์รอบตัว',
      ReadingCategory.general => 'ภาพรวมชีวิต',
      ReadingCategory.other => 'เรื่องสำคัญตรงหน้า',
    };
    final mNote = _modeText(mode, lean);
    final cyc = switch (profile.cycleArchetype) {
      1 => 'หัวใจสำคัญของ$catใน$uคือการเริ่มต้นอย่างเฉียบคมในเป้าหมายหลัก',
      2 => 'หัวใจสำคัญของ$catใน$uคือการรับฟังและประสานความร่วมมืออย่างใจเย็น',
      3 => 'หัวใจสำคัญของ$catใน$uคือการสื่อสารอย่างจริงใจและต่อยอดไอเดียให้เป็นจริง',
      4 => 'หัวใจสำคัญของ$catใน$uคือการสร้างระบบและวินัยที่มั่นคง',
      5 => 'หัวใจสำคัญของ$catใน$uคือความยืดหยุ่นพร้อมปรับตัวรับมุมมองใหม่',
      6 => 'หัวใจสำคัญของ$catใน$uคือความรับผิดชอบและความไว้วางใจที่สม่ำเสมอ',
      7 => 'หัวใจสำคัญของ$catใน$uคือการใคร่ครวญและตรวจสอบให้รอบคอบก่อนสรุป',
      8 => 'หัวใจสำคัญของ$catใน$uคือการโฟกัสผลลัพธ์ที่เป็นรูปธรรมและยั่งยืน',
      _ => 'หัวใจสำคัญของ$catใน$uคือการจัดระเบียบและปล่อยวางภาระเก่าเพื่อเปิดทางใหม่',
    };
    return '$conv โดยสรุปแล้ว$mNote $cyc';
  }
}
