import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Crisp, punchy, chart-grounded Vietnamese VIP Macro Copy Pack
/// (`week`, `month`, `quarter`, `year`).
///
/// Designed for mobile scannability (~3–4 lines per card): cuts filler prose,
/// names the exact BaZi / Zi Wei / Cycle leverage & trap directly, and connects
/// cleanly into the upcoming peak windows below.
class MacroCopyVi extends MacroCopyPack {
  const MacroCopyVi();

  @override
  AppLocale get locale => AppLocale.vietnamese;

  String _seasonShort(int idx) => switch (idx % 4) {
    0 => 'tiết Xuân',
    1 => 'tiết Hạ',
    2 => 'tiết Thu',
    _ => 'tiết Đông',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final head = switch (anchor.period) {
      TimePeriod.week => anchor.dayText != null
          ? 'Tuần này khởi từ ngày ${anchor.dayText}'
          : 'Tuần này',
      TimePeriod.month => anchor.monthText != null
          ? 'Tháng ${anchor.monthText} này'
          : 'Tháng này',
      TimePeriod.quarter => anchor.monthText != null
          ? 'Quý này vào ${_seasonShort(profile.seasonIndex)} tháng ${anchor.monthText}'
          : 'Quý này vào ${_seasonShort(profile.seasonIndex)}',
      TimePeriod.year => () {
          final yr = anchor.yearText != null
              ? 'Lưu niên ${anchor.yearText}'
              : 'Năm nay';
          final hasDec = profile.decadePillar != null &&
              profile.decadePillar!.isNotEmpty;
          return hasDec ? '$yr nối nhịp đại vận' : yr;
        }(),
      _ => 'Chu kỳ này',
    };

    final cat = switch (anchor.category) {
      ReadingCategory.career => 'về công việc',
      ReadingCategory.love => 'về tình cảm',
      ReadingCategory.money => 'về nguồn lực',
      ReadingCategory.study => 'về học tập',
      ReadingCategory.friends => 'về quan hệ',
      ReadingCategory.general => 'xét tổng cục',
      ReadingCategory.other => 'với câu hỏi này',
    };

    final elem = anchor.elementText;
    final tone = switch (anchor.lean) {
      CosmicLean.first => elem != null
          ? 'bản mệnh $elem gặp thế vận mở cửa khá rõ'
          : 'thế vận đang mở cửa khá rõ',
      CosmicLean.second => elem != null
          ? 'khí vận nhắc bản mệnh $elem nên giữ thế thủ chắc'
          : 'khí vận nhắc bạn ưu tiên thế thủ chắc',
      CosmicLean.balanced => elem != null
          ? 'bản mệnh $elem đứng ngay điểm cân bằng nhạy cảm'
          : 'cục diện đứng ngay điểm cân bằng nhạy cảm',
    };

    return '$head, $cat, $tone.';
  }

  @override
  String buildSpiritualSignatureSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
    required ReadingCategory category,
    required int variant,
  }) {
    final god = switch (profile.dominantTenGod) {
      'wealth' => 'Mạch Tài Tinh đẩy mọi thứ về hiệu quả thực tế',
      'authority' => 'Khí Quan Sát đặt bạn vào thế gánh vác và định vị vai trò',
      'output' => 'Khí Thực Thương bật mạnh sức sáng tạo và nhu cầu bứt lối cũ',
      'resource' => 'Mạch Ấn Tinh thiên về tích lũy sâu và dễ gặp người chỉ đường',
      _ => 'Khí Tỷ Kiếp nhấn mạnh chuyện hợp lực đi kèm giữ ranh giới rõ',
    };

    final mut = switch (profile.ziWeiPattern) {
      'triad_auspicious' => 'cung chủ quản đón Tam Kỳ Gia Hội cực sáng',
      'double_lu' => 'cung chủ quản gặp Song Lộc kéo cơ hội thật về gần',
      'double_ji' => 'nhưng dấu Song Kỵ nhắc bạn coi chừng đúng chi tiết nhỏ dễ vấp',
      'flying_lu' => 'kèm Phi Hóa Lộc khơi thông cửa mở chủ động',
      'flying_ji' => 'nhưng tia Phi Hóa Kỵ cảnh báo điểm nghẽn ngầm cần gỡ sớm',
      _ => switch (profile.ziWeiMutagen) {
        'lu' => 'cung liên quan có Hóa Lộc giúp việc trôi tay hơn',
        'quan' => 'cộng thêm Hóa Quyền trao thế chủ động cầm lái',
        'ke' => 'đi kèm Hóa Khoa giúp chuyện trao đổi sáng rõ, dễ chốt',
        _ => 'nhưng có Hóa Kỵ nhắc phải tháo nút thắt nhỏ trước khi mở lớn',
      },
    };

    final rel = switch (profile.baziSpecialPattern) {
      'heaven_earth_clash' => '— thêm Thiên Khắc Địa Xung nên bắt buộc phải linh hoạt.',
      'decade_year_clash' => '— thế Tuế Vận tương xung buộc bạn đổi cách làm cũ.',
      'three_harmony' => '— được Tam Hợp nâng nên dễ gom lực bên ngoài.',
      'decade_year_sync' => '— nhịp Tuế Vận tương hợp khuếch đại rõ đà bạn chọn.',
      'thai_tue' => '— gặp nhịp Thái Tuế nên càng điềm tĩnh càng thắng.',
      'void_branch' => '— chạm Tuần Không nên kết quả chín chậm mà chắc.',
      _ => switch (profile.branchRelation) {
        'combination' => '— địa chi tương hợp giữ nhịp chạy êm.',
        'clash' => '— địa chi xung động báo hiệu bước ngoặt cần xoay nhanh.',
        'friction' => '— còn chút ma sát ngầm cần mềm mỏng xử lý.',
        _ => '— nền khí ổn định để bạn tự cầm nhịp.',
      },
    };

    return '$god, $mut $rel';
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
      'steady_tail' => 'Đà thuận khá sạch, ít lực cản',
      'opportunity_wave' => 'Cơ hội lớn nhưng sóng cũng mạnh',
      'quiet_build' => 'Bên ngoài còn trầm để chờ độ chín',
      _ => 'Ngoại cảnh đang nhiều nhiễu và áp lực',
    };

    final core = _modeHorizonCore(period, mode, lean);
    final bridge = (lean == CosmicLean.first &&
            (profile.tensionState == 'high_friction' ||
                profile.tensionState == 'quiet_build'))
        ? '; tuy vậy, '
        : (lean == CosmicLean.second && profile.tensionState == 'steady_tail')
        ? '; dù vậy, '
        : ' — ';
    return '$tension$bridge$core.';
  }

  String _modeHorizonCore(TimePeriod period, DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return switch (period) {
        TimePeriod.week => 'tuần này ngang kèo, chỉ nên chốt phần chắc tay',
        TimePeriod.month => 'tháng này chưa lệch hẳn, nên chạy thử nhỏ trước khi quyết lớn',
        TimePeriod.quarter => 'quý này ở thế bản lề, giữ đường lui vẫn hơn tất tay',
        _ => 'năm nay cân hai chiều, đi đều sức sẽ bền hơn chạy cực đoan',
      };
    }

    final first = lean == CosmicLean.first;
    final h = period.wireValue;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? switch (h) {
              'week' => 'tuần này nên gật đầu và mở ngay bước đầu tiên',
              'month' => 'tháng này đủ điều kiện để đồng thuận và triển khai gọn',
              'quarter' => 'quý này cửa mở rõ để đón nhận và dựng lộ trình mới',
              _ => 'cả năm nghiêng hẳn về sự đón nhận chủ động nếu bạn giữ kỷ luật',
            }
          : switch (h) {
              'week' => 'tuần này nên từ chối các kèo vội để giữ sức cho việc lõi',
              'month' => 'tháng này chưa nên gật đầu sớm khi điều khoản còn mờ',
              'quarter' => 'quý này nên nói không với việc dàn trải để bảo toàn lực',
              _ => 'năm nay giữ ranh giới chặt mới bảo vệ được thành quả dài hạn',
            },
      DecisionMode.actWait => first
          ? switch (h) {
              'week' => 'ra tay sớm trong tuần sẽ giành thế chủ động ngay',
              'month' => 'biến kế hoạch thành hành động từng tuần sẽ tạo đà rất nhanh',
              'quarter' => 'đây là quý đẹp để khởi động mạnh thay vì bàn tính mãi',
              _ => 'năm nay thưởng lớn cho người dám bước trước có lộ trình',
            }
          : switch (h) {
              'week' => 'tuần này nên rà kỹ và đợi nhịp đẹp hơn hãy chốt',
              'month' => 'tháng này hợp chuẩn bị hậu phương hơn là bung sức vội',
              'quarter' => 'quý này là chặng dưỡng lực — chậm một nhịp để tránh hao tổn',
              _ => 'năm nay ưu tiên xây nền sâu, chỉ tung đòn vào đúng điểm chín',
            },
      DecisionMode.advanceRetreat => first
          ? switch (h) {
              'week' => 'đà tuần thuận để đẩy tiến độ lên thêm một nấc',
              'month' => 'tháng này hợp tiến thẳng và khẳng định dấu ấn cụ thể',
              'quarter' => 'quý này mở đường để tăng tốc có kiểm soát và mở rộng vị thế',
              _ => 'năm nay ủng hộ bước tiến dài hơi để nâng hẳn tầm vóc',
            }
          : switch (h) {
              'week' => 'tuần này nên thu gọn đầu việc, dọn sạch tồn đọng trước',
              'month' => 'tháng này lùi một bước để giảm tải sẽ giữ chắc thế cờ',
              'quarter' => 'quý này hợp cắt bỏ mũi nhọn yếu để giữ sức đường dài',
              _ => 'năm nay thu quân củng cố gốc rễ mới giữ trọn thành quả',
            },
      DecisionMode.stayGo => first
          ? switch (h) {
              'week' => 'giữ nguyên vị trí hiện tại tuần này sẽ xử lý gọn việc dở',
              'month' => 'tháng này đào sâu chỗ đứng sẵn có lợi hơn xáo trộn vội',
              'quarter' => 'quý này nền cũ vẫn còn dư địa tốt để bạn khai thác sâu',
              _ => 'năm nay bám rễ chắc và nâng chuẩn tại chỗ sẽ sinh lực mạnh hơn',
            }
          : switch (h) {
              'week' => 'tuần này nên đổi ngay lối mòn cũ đang làm bạn ì',
              'month' => 'tháng này hợp dịch chuyển sang không gian thoáng và hợp nhịp hơn',
              'quarter' => 'quý này đã chín để khép chặng cũ và mở bước chuyển mới',
              _ => 'năm nay là chu kỳ đổi sân chơi có kế hoạch để bứt giới hạn cũ',
            },
      DecisionMode.keepLetGo => first
          ? switch (h) {
              'week' => 'điều bạn đang giữ vẫn phát huy giá trị tốt suốt tuần này',
              'month' => 'tháng này nên giữ chặt nền tảng cốt lõi thay vì đổi ý giữa chừng',
              'quarter' => 'quý này giá trị cũ vẫn rất đáng bảo vệ trước dao động ngắn hạn',
              _ => 'năm nay kiên định giữ thứ cốt lõi sẽ gặt quả ngọt bền lâu',
            }
          : switch (h) {
              'week' => 'tuần này cắt bớt việc rườm rà sẽ nhẹ đầu ngay lập tức',
              'month' => 'tháng này nên buông dứt những ràng buộc đã hết sinh khí',
              'quarter' => 'quý này tinh giản mạnh tay mới có chỗ cho bước bật mới',
              _ => 'năm nay là năm thanh lọc — bỏ gánh cũ mới đón được vận mới',
            },
      DecisionMode.commitWithdraw => first
          ? switch (h) {
              'week' => 'tuần này đủ rõ để chốt cam kết sòng phẳng và chạy ngay',
              'month' => 'tháng này thuận để gắn bó dài hơi và giữ trọn chữ tín',
              'quarter' => 'quý này hợp lập liên kết sâu, càng rõ trách nhiệm càng mạnh',
              _ => 'năm nay dấn thân trọn vẹn vào một trục xứng tầm sẽ tạo bệ phóng lớn',
            }
          : switch (h) {
              'week' => 'tuần này đừng vội buộc mình vào lời hứa quá sức',
              'month' => 'tháng này nên rút sớm khỏi những thỏa thuận lệch nhịp',
              'quarter' => 'quý này thu hồi nguồn lực khỏi cam kết mờ nhạt sẽ rất sáng suốt',
              _ => 'năm nay giữ quyền tự chủ linh hoạt quan trọng hơn ôm ràng buộc',
            },
      DecisionMode.leftRight => first
          ? switch (h) {
              'week' => 'tuần này lắng nghe và quan sát sâu lợi hơn lên tiếng vội',
              'month' => 'tháng này thu nạp thông tin đa chiều sẽ cho bạn nước cờ sắc',
              'quarter' => 'quý này ẩn mình tích lực sâu sẽ mạnh hơn phô trương sớm',
              _ => 'năm nay đi bằng sự tĩnh tại và bền bỉ âm thầm là thượng sách',
            }
          : switch (h) {
              'week' => 'tuần này nên chủ động lên tiếng và dẫn nhịp trao đổi',
              'month' => 'tháng này bước ra ánh sáng sẽ kéo cơ hội tốt về phía bạn',
              'quarter' => 'quý này mạnh dạn thể hiện bản lĩnh sẽ tạo tiếng nói rõ rệt',
              _ => 'năm nay là lúc bước ra sân khấu lớn và khẳng định dấu ấn riêng',
            },
      DecisionMode.reasonEmotion => first
          ? switch (h) {
              'week' => 'tuần này cứ bám số liệu và thực tế, đừng quyết theo cảm hứng',
              'month' => 'tháng này giữ cái đầu lạnh và tiêu chí rõ sẽ tránh sai lầm',
              'quarter' => 'quý này lấy logic và cấu trúc làm trục mới đi đường dài được',
              _ => 'năm nay lý trí sắc bén là la bàn giữ bạn khỏi các bẫy cảm tính',
            }
          : switch (h) {
              'week' => 'tuần này trực giác của bạn rất nhạy — hãy tin cảm nhận thật',
              'month' => 'tháng này sự thấu hiểu và đồng cảm mở được cánh cửa lý trí không mở nổi',
              'quarter' => 'quý này chọn hướng khiến lòng bạn thực sự thông suốt sẽ bền hơn',
              _ => 'năm nay ưu tiên sự hòa hợp nội tâm sẽ nuôi cảm hứng đi rất xa',
            },
      DecisionMode.confrontAvoid => first
          ? switch (h) {
              'week' => 'tuần này nên nói thẳng một lần cho gọn thay vì để treo',
              'month' => 'tháng này đối diện trực tiếp sẽ tháo được điểm nghẽn kéo dài',
              'quarter' => 'quý này phải xử lý tận gốc khúc mắc cũ mới mở được chặng mới',
              _ => 'năm nay dứt khoát đối diện vấn đề lõi sẽ giải phóng toàn bộ sức bật',
            }
          : switch (h) {
              'week' => 'tuần này né va chạm vụn vặt sẽ giữ nguyên năng lượng cho việc chính',
              'month' => 'tháng này đứng ngoài tranh cãi vô bổ là nước đi khôn ngoan',
              'quarter' => 'quý này dùng sự mềm mỏng hóa giải sẽ thắng hơn đối đầu cứng',
              _ => 'năm nay lấy nhu thắng cương, giữ ranh giới êm mà cực kỳ vững',
            },
      DecisionMode.forwardBackward => 'giữ nhịp chắc tay và bám sát điểm rơi thuận',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final u = switch (period) {
      TimePeriod.week => 'tuần',
      TimePeriod.month => 'tháng',
      TimePeriod.quarter => 'quý',
      _ => 'năm',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' =>
        'Đà sáng rơi vào nửa đầu $u — chốt sớm phần lõi rồi giữ nhịp ở nửa sau.',
      'back_loaded' =>
        'Nửa đầu $u hơi chậm để gom lực, nửa sau mới bật rõ — cứ canh đúng mốc vượng bên dưới.',
      'mid_peak' =>
        'Điểm rơi đẹp nhất nằm giữa $u — chuẩn bị sớm để tung lực gọn đúng đỉnh.',
      'wave' =>
        'Khí $u lên xuống theo từng đợt, nên chia nhỏ mục tiêu và đánh mạnh vào mốc sáng bên dưới.',
      _ =>
        'Nhịp $u chạy khá đều từ đầu tới cuối, càng giữ kỷ luật đều tay càng dễ thắng.',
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
      TimePeriod.week => 'Tuần này: ',
      TimePeriod.month => 'Tháng này: ',
      TimePeriod.quarter => 'Quý này: ',
      _ => 'Năm nay: ',
    };
    final core = _viShortDo['${period.wireValue}:${category.wireValue}:${lean.name}'] ??
        _viShortDo['${period.wireValue}:general:${lean.name}']!;
    final punch = _cycleModePunch(profile.cycleArchetype, mode, lean);
    return '$prefix$core $punch';
  }

  String _cycleModePunch(int cycle, DecisionMode mode, CosmicLean lean) {
    final cyc = switch (cycle) {
      1 => 'Chu kỳ mở màn hợp đặt bước đầu gọn gàng',
      2 => 'Chu kỳ kết nối thắng nhờ lắng nghe kỹ',
      3 => 'Chu kỳ biểu đạt hợp nói rõ ý tưởng',
      4 => 'Chu kỳ xây nền cần quy trình thật chắc',
      5 => 'Chu kỳ xoay chuyển thưởng cho sự linh hoạt',
      6 => 'Chu kỳ chăm chút đề cao chữ tín',
      7 => 'Chu kỳ đào sâu cần kiểm chứng thực chất',
      8 => 'Chu kỳ thu hoạch đòi kết quả đo được',
      _ => 'Chu kỳ thanh lọc hợp dọn gọn việc cũ',
    };
    final act = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second
          ? '— giữ ranh giới chọn lọc thật rõ.'
          : '— mạnh dạn nhận đúng kèo sáng nhất.',
      DecisionMode.actWait => lean == CosmicLean.second
          ? '— chuẩn bị kỹ trước khi bung lực.'
          : '— bắt tay làm ngay khâu tạo đột phá.',
      DecisionMode.advanceRetreat => lean == CosmicLean.second
          ? '— lùi nhẹ để gia cố phần gốc.'
          : '— đẩy thẳng mũi nhọn quan trọng nhất.',
      DecisionMode.stayGo => lean == CosmicLean.second
          ? '— vẽ rõ đường chuyển sang sân mới.'
          : '— đào sâu thêm ngay tại vị trí hiện tại.',
      DecisionMode.keepLetGo => lean == CosmicLean.second
          ? '— cắt dứt phần việc không còn hiệu quả.'
          : '— giữ chặt điều đã chứng minh giá trị.',
      DecisionMode.commitWithdraw => lean == CosmicLean.second
          ? '— thu gọn cam kết để nhẹ gánh.'
          : '— chốt thỏa thuận minh bạch và đi tới cùng.',
      DecisionMode.leftRight => lean == CosmicLean.second
          ? '— tự tin lên tiếng dẫn nhịp.'
          : '— quan sát sâu trước khi phát biểu.',
      DecisionMode.reasonEmotion => lean == CosmicLean.second
          ? '— tin cảm giác an tâm thật trong lòng.'
          : '— bám chặt dữ kiện thực tế.',
      DecisionMode.confrontAvoid => lean == CosmicLean.second
          ? '— giữ hòa khí, hóa giải từ xa.'
          : '— mở lời thẳng thắn gỡ dứt điểm.',
      DecisionMode.forwardBackward => '— giữ đều nhịp độ.',
    };
    return '$cyc $act';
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
    final core = _viShortAvoid['${period.wireValue}:${category.wireValue}:${lean.name}'] ??
        _viShortAvoid['${period.wireValue}:general:${lean.name}']!;
    final sharpGuard = _shortFrictionModeGuard(profile, mode);
    final cadence = switch (period) {
      TimePeriod.week => '(tránh dồn việc quan trọng sang sát cuối tuần).',
      TimePeriod.month => '(tránh vội tuần đầu rồi đuối giữa tháng).',
      TimePeriod.quarter => '(tránh dàn trải làm loãng mục tiêu quý).',
      _ => '(tránh đổi hướng liên tục giữa năm).',
    };
    return '$core; $sharpGuard $cadence';
  }

  String _shortFrictionModeGuard(MacroProfile profile, DecisionMode mode) {
    final chartCue = (profile.mercuryRetrograde &&
            (profile.horizon == 'week' || profile.horizon == 'month'))
        ? 'rà kỹ lịch và câu chữ kẻo lệch nhịp'
        : switch (profile.ziWeiPattern) {
            'double_ji' || 'flying_ji' => 'coi chừng vấp đúng khâu tưởng đã quen tay',
            _ => switch (profile.ziWeiMutagen) {
              'ji' => 'đừng bỏ qua nút thắt nhỏ ngay trước mắt',
              'quan' => 'tránh áp đặt một chiều mà bỏ quên phản biện',
              'lu' => 'chớ chủ quan nới lỏng khâu kiểm soát',
              _ => 'đừng sa đà tính toán quá lâu mà trễ nhịp',
            },
          };

    final modeWord = switch (mode) {
      DecisionMode.yesNo => 'và đừng gật hay lắc theo áp lực ngoài',
      DecisionMode.actWait => 'và chớ nhầm kiên nhẫn với trì hoãn',
      DecisionMode.advanceRetreat => 'và đừng cố quá ngưỡng sức bền',
      DecisionMode.stayGo => 'và đừng xáo trộn chỉ vì bồn chồn nhất thời',
      DecisionMode.keepLetGo => 'và đừng níu thói quen đã hết tác dụng',
      DecisionMode.commitWithdraw => 'và đừng nhận lời hứa quá mập mờ',
      DecisionMode.leftRight => 'và đừng để im lặng hay vội nói làm lệch thế',
      DecisionMode.reasonEmotion => 'và đừng cực đoan tách rời lý với tình',
      DecisionMode.confrontAvoid => 'và đừng để nóng giận làm to chuyện nhỏ',
      DecisionMode.forwardBackward => 'và đừng bỏ quên nhịp rà soát',
    };
    return '$chartCue $modeWord';
  }

  @override
  String get conclusionTitle => 'ĐÚC KẾT CHU KỲ';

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
      TimePeriod.week => 'tuần này',
      TimePeriod.month => 'tháng này',
      TimePeriod.quarter => 'quý này',
      _ => 'năm nay',
    };

    final conv = switch (profile.convergence) {
      'high' => 'Các tín hiệu lá số $u đồng quy rất rõ',
      'moderate' => 'Mạch chính $u đã lộ rõ hướng nghiêng',
      _ => 'Vận $u đan xen cả cửa mở lẫn phép thử',
    };

    final strength = switch (profile.dayMasterStrength) {
      'strong' => 'bản mệnh đủ lực để chủ động cầm nhịp',
      'weak' => 'bản mệnh cần đánh chắc, giữ sức bền',
      _ => 'thế mệnh cân bằng dễ xoay chuyển linh hoạt',
    };

    final cat = switch (category) {
      ReadingCategory.career => 'công việc',
      ReadingCategory.money => 'nguồn lực',
      ReadingCategory.love => 'tình cảm',
      ReadingCategory.study => 'học tập',
      ReadingCategory.friends => 'quan hệ',
      ReadingCategory.general => 'trục ưu tiên',
      ReadingCategory.other => 'bài toán này',
    };

    final verdict = _shortVerdict(mode, lean);

    final compass = switch (profile.cycleArchetype) {
      1 => 'Với $cat $u: chọn đúng một mũi nhọn mở đầu rồi bám sát các mốc vượng bên dưới.',
      2 => 'Với $cat $u: mềm mỏng lắng nghe để gom đồng thuận vào đúng mốc vượng bên dưới.',
      3 => 'Với $cat $u: biến ý tưởng thành sản phẩm thật thay vì nói suông, bung lực ở mốc sáng dưới.',
      4 => 'Với $cat $u: làm chắc từng viên gạch nền và chốt việc lớn vào đúng nhịp vượng bên dưới.',
      5 => 'Với $cat $u: giữ tay lái linh hoạt để đón bước chuyển tốt nhất vào các mốc sáng dưới.',
      6 => 'Với $cat $u: giữ vững chữ tín và tập trung lực vào những mốc vượng ngay bên dưới.',
      7 => 'Với $cat $u: đi chậm một nhịp để kiểm chứng kỹ rồi mới chốt ở mốc vượng bên dưới.',
      8 => 'Với $cat $u: bám sát hiệu quả đo được và dứt khoát thu quả ở các mốc vượng bên dưới.',
      _ => 'Với $cat $u: dọn gọn thứ cũ kỹ để đón trọn sinh khí mới vào các mốc sáng bên dưới.',
    };

    return 'Chốt lại: $conv — $strength, nên $verdict. $compass';
  }

  String _shortVerdict(DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return 'đi từng bước thăm dò chắc tay thay vì tất tay một phía';
    }
    final first = lean == CosmicLean.first;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? 'mạnh dạn đồng thuận có chuẩn bị'
          : 'dứt khoát từ chối các kèo thiếu chắc chắn',
      DecisionMode.actWait => first
          ? 'chủ động hành động sớm để giành thế trước'
          : 'tích lực kỹ và chỉ mở van đúng thời điểm chín',
      DecisionMode.advanceRetreat => first
          ? 'tiến lên mở rộng vị thế có kỷ luật'
          : 'chủ động thu gọn để củng cố nền tảng',
      DecisionMode.stayGo => first
          ? 'ở lại đào sâu và nâng tầm ngay trên nền sẵn có'
          : 'chuẩn bị gọn lộ trình chuyển sang môi trường xứng tầm hơn',
      DecisionMode.keepLetGo => first
          ? 'kiên định giữ chặt những giá trị cốt lõi'
          : 'buông gọn gánh cũ để giải phóng đà tăng mới',
      DecisionMode.commitWithdraw => first
          ? 'chốt cam kết minh bạch và đi tới cùng'
          : 'thu hẹp ràng buộc mờ để giữ quyền chủ động',
      DecisionMode.leftRight => first
          ? 'giữ thế tĩnh quan sát sâu trước khi ra tay'
          : 'chủ động lên tiếng và cầm nhịp cuộc chơi',
      DecisionMode.reasonEmotion => first
          ? 'đặt lý trí và dữ kiện thực tế làm chuẩn chốt'
          : 'tin vào trực giác sáng và sự thông suốt trong lòng',
      DecisionMode.confrontAvoid => first
          ? 'đối thoại thẳng thắn để tháo gỡ tận gốc'
          : 'lùi một bước mềm mỏng để bảo toàn hòa khí',
      DecisionMode.forwardBackward => 'giữ nhịp đều tay và bám mục tiêu lõi',
    };
  }
}

/// Crisp, direct, mobile-friendly Vietnamese macro actions (4×7×3 = 84 distinct).
const Map<String, String> _viShortDo = <String, String>{
  'week:career:first': 'Chốt hai đầu việc ăn điểm nhất ngay đầu tuần và đồng bộ sớm với cộng sự.',
  'week:career:second': 'Dọn sạch việc tồn trong tuần và kiểm tra lại quy trình trước khi nhận thêm.',
  'week:career:balanced': 'Tách rõ việc gấp và việc lõi để giữ nhịp tuần gọn, không bị cuốn theo phát sinh.',
  'week:money:first': 'Chia rõ ngân sách tuần theo mục tiêu ưu tiên và chọn hạng mục bền giá trị.',
  'week:money:second': 'Khóa chặt hạn mức chi tuần này, gác lại khoản chưa thật cần.',
  'week:money:balanced': 'Rà nhanh các khoản cố định trong tuần và chỉ mở rộng khi điều khoản rõ.',
  'week:love:first': 'Dành một buổi trò chuyện trọn vẹn, nói thẳng điều bạn trân trọng.',
  'week:love:second': 'Cho nhau khoảng thở êm ái và lắng nghe nhiều hơn phán xét.',
  'week:love:balanced': 'Giữ sự quan tâm đều đặn qua những cử chỉ giản dị suốt tuần.',
  'week:study:first': 'Khóa khung giờ học cố định trong tuần và áp dụng ngay phần vừa học.',
  'week:study:second': 'Vá chắc lỗ hổng kiến thức nền thay vì nhồi thêm chủ đề lạ.',
  'week:study:balanced': 'Học tới đâu tóm ý tới đó để đầu óc sắc và nhớ lâu suốt tuần.',
  'week:friends:first': 'Chủ động hẹn gặp những người bạn tích cực để trao đổi ý tưởng mới.',
  'week:friends:second': 'Chọn lọc vài cuộc trò chuyện chất lượng thay vì chạy lịch dày đặc.',
  'week:friends:balanced': 'Giữ thái độ cởi mở, lắng nghe và rõ ranh giới trong mọi cuộc gặp.',
  'week:general:first': 'Đặt một đích rõ nhất cho tuần và đánh gọn từng bước từ sớm.',
  'week:general:second': 'Giảm tải lịch tuần, dọn gọn việc vụn để lấy lại sự tỉnh táo.',
  'week:general:balanced': 'Chừa khoảng đệm trong lịch tuần để xoay chuyển êm khi có việc đột xuất.',
  'week:other:first': 'Thử một bước nhỏ có thể kiểm chứng ngay nửa đầu tuần để lấy phản hồi thật.',
  'week:other:second': 'Gom đủ góc nhìn đa chiều suốt tuần rồi hãy chốt đáp án cuối.',
  'week:other:balanced': 'Đặt hai phương án lên giấy và chọn hướng giúp bạn nhẹ lòng hơn.',

  'month:career:first': 'Chốt đúng một cột mốc công việc mũi nhọn và chạy tới nơi tới chốn.',
  'month:career:second': 'Nâng chuẩn chất lượng việc đang làm và gom phản hồi thật để tối ưu.',
  'month:career:balanced': 'Chia tháng thành từng chặng kiểm tra để điều chỉnh chiến thuật kịp lúc.',
  'month:money:first': 'Xếp lại cấu trúc nguồn lực tháng xoay quanh mục tiêu bền và minh bạch.',
  'month:money:second': 'Cắt gọn các khoản rò rỉ lặp lại và bồi dày quỹ dự phòng.',
  'month:money:balanced': 'Theo sát dòng ngân sách mỗi tuần để luôn nắm quyền chủ động.',
  'month:love:first': 'Tạo vài kế hoạch gắn kết ấm áp và nói rõ sự trân quý dành cho nhau.',
  'month:love:second': 'Vun lại sự tin cậy từ việc nhỏ và gỡ sớm những kỳ vọng chưa nói.',
  'month:love:balanced': 'Giữ cân bằng giữa không gian riêng và sự hiện diện ấm áp suốt tháng.',
  'month:study:first': 'Nhắm trọn một kỹ năng cụ thể trong tháng và luyện đều tay mỗi tuần.',
  'month:study:second': 'Đào sâu một mảng lõi duy nhất cho đến khi nắm chắc bản chất.',
  'month:study:balanced': 'Ghép lý thuyết với bài tập thực tế hàng tuần để thấy rõ tiến bộ.',
  'month:friends:first': 'Kết nối thêm cộng đồng cùng chí hướng và chủ động trao giá trị trước.',
  'month:friends:second': 'Tập trung chăm vòng tròn thân tín và giữ khoảng cách lịch sự với chỗ tiêu hao.',
  'month:friends:balanced': 'Duy trì liên lạc ấm áp mà vẫn giữ góc nhìn khách quan.',
  'month:general:first': 'Chọn một chủ đề lớn cho cả tháng và dồn lực tạo kết quả nhìn thấy được.',
  'month:general:second': 'Sắp lại trật tự sống, cắt thói quen gây xao nhãng để hồi phục sức bền.',
  'month:general:balanced': 'Cân bằng giữa tăng tốc và nghỉ ngơi, rà lại hướng đi vào giữa tháng.',
  'month:other:first': 'Chạy một phép thử thực tế suốt tháng để có dữ kiện đáng tin.',
  'month:other:second': 'Theo dõi sát diễn biến thực tế và chuẩn bị sẵn phương án dự phòng.',
  'month:other:balanced': 'Nhìn vấn đề trên trục cả tháng thay vì phản ứng theo từng khoảnh khắc lẻ.',

  'quarter:career:first': 'Mở một mũi nhọn sự nghiệp rõ nét cho quý và kéo đúng đồng đội cùng chạy.',
  'quarter:career:second': 'Dùng quý này chuẩn hóa năng lực lõi và dọn gọn quy trình chờ mùa bật.',
  'quarter:career:balanced': 'Chạy song song hai chân: giữ chắc việc chính và thử nhỏ một hướng mới.',
  'quarter:money:first': 'Dựng khung phân bổ nguồn lực kỷ luật cho cả quý, ưu tiên độ bền.',
  'quarter:money:second': 'Siết chặt quản trị rủi ro và rà lại toàn bộ các cam kết nguồn lực.',
  'quarter:money:balanced': 'Tách bạch phần an toàn cốt lõi và phần linh hoạt theo nhịp mùa.',
  'quarter:love:first': 'Củng cố gắn kết bằng hành động nhất quán và chia sẻ kế hoạch chung.',
  'quarter:love:second': 'Mở không gian trò chuyện êm để chữa lành hiểu lầm cũ một cách chín chắn.',
  'quarter:love:balanced': 'Tôn trọng nhịp riêng của nhau trong sự đồng hành bền bỉ suốt mùa.',
  'quarter:study:first': 'Hoàn tất trọn một chặng học hoặc dự án thực hành để nâng hẳn bậc trình độ.',
  'quarter:study:second': 'Giữ kỷ luật tự học sâu và tìm người đi trước góp ý trực diện.',
  'quarter:study:balanced': 'Phối hợp nạp kiến thức mới với tổng hợp thực hành để ngấm sâu.',
  'quarter:friends:first': 'Xây những mối đồng hành chất lượng cao dựa trên chữ tín và mục tiêu chung.',
  'quarter:friends:second': 'Lọc bớt quan hệ xã giao bề nổi để dồn tâm cho người thật sự đáng quý.',
  'quarter:friends:balanced': 'Mở cầu hợp tác ấm áp nhưng giữ rõ ranh giới đôi bên.',
  'quarter:general:first': 'Gói gọn cả quý vào ba cột mốc giá trị nhất thay vì ôm dàn trải.',
  'quarter:general:second': 'Coi quý này là mùa dưỡng lực và dọn sạch vướng bận cũ trước khi bật.',
  'quarter:general:balanced': 'Điều phối sức theo đúng nhịp chuyển mùa để giữ dẻo dai đường dài.',
  'quarter:other:first': 'Chia bài toán này thành ba chặng tháng để giải quyết dứt điểm.',
  'quarter:other:second': 'Bóc tách từng lớp vấn đề một cách bình tĩnh thay vì ép chín sớm.',
  'quarter:other:balanced': 'Kiểm chứng từng giả định qua quý này trước khi đưa ra quyết định lớn.',

  'year:career:first': 'Khóa một trục sự nghiệp mũi nhọn cho cả năm và dồn lực vào dự án tạo uy tín.',
  'year:career:second': 'Lấy năm nay rèn sâu năng lực lõi và tích đủ đòn bẩy cho cú bật dài hạn.',
  'year:career:balanced': 'Giữ chắc nghề lõi đồng thời mở cửa có chọn lọc cho cơ hội nâng tầm.',
  'year:money:first': 'Dựng kiến trúc nguồn lực dài hạn minh bạch, tăng trưởng đều và có lớp đệm an toàn.',
  'year:money:second': 'Đặt độ bền cấu trúc lên số một, tích lũy đều và lọc thật kỹ mọi cam kết.',
  'year:money:balanced': 'Cân đối giữa tích lũy dài hơi và bồi đắp năng lực tạo giá trị mới.',
  'year:love:first': 'Nuôi tình cảm bằng sự chân thành đều đặn và cùng xây nền đồng hành vững chắc.',
  'year:love:second': 'Hiểu rõ điều trái tim thật cần, gỡ bỏ khuôn mẫu cũ và giữ bình an nội tâm.',
  'year:love:balanced': 'Duy trì đối thoại cởi mở và bao dung để gắn kết sâu dần theo năm tháng.',
  'year:study:first': 'Chọn đúng một năng lực thay đổi cuộc chơi cho cả năm và theo tới độ tinh thông.',
  'year:study:second': 'Xây kho tư duy nền tảng bằng sự kiên trì đọc sâu và luyện đều tay.',
  'year:study:balanced': 'Kết hợp học bài bản với trải nghiệm thực tế để mở rộng cả tầm lẫn chiều sâu.',
  'year:friends:first': 'Xây vòng tròn đồng hành cùng hệ giá trị để nâng nhau tiến xa suốt năm.',
  'year:friends:second': 'Chọn chiều sâu thay vì số lượng, giữ ranh giới lành mạnh để lòng nhẹ.',
  'year:friends:balanced': 'Giữ chữ tín với bạn cũ và mở lòng đón thêm những người đồng điệu mới.',
  'year:general:first': 'Đặt một chủ đề lớn xuyên suốt năm và xoay mọi ưu tiên quanh giá trị thật.',
  'year:general:second': 'Dành năm nay cắm rễ sâu, tinh giản lối sống và lọc kỹ thứ đáng mang theo.',
  'year:general:balanced': 'Giữ nhịp tiến đều qua từng quý và tinh chỉnh mềm theo phản hồi thực tế.',
  'year:other:first': 'Biến trăn trở này thành lộ trình chuyển hóa rõ ràng qua từng quý.',
  'year:other:second': 'Cho vấn đề đủ thời gian chín muồi qua các mùa thay vì chốt non.',
  'year:other:balanced': 'Đặt câu chuyện lên tầm nhìn cả năm để chọn phương án thanh thản nhất.',
};

/// Crisp, direct, mobile-friendly Vietnamese macro pitfalls (4×7×3 = 84 distinct).
const Map<String, String> _viShortAvoid = <String, String>{
  'week:career:first': 'Ôm thêm việc phụ ngoài kế hoạch làm loãng mục tiêu chính',
  'week:career:second': 'Hứa tiến độ quá gắt khi khâu phối hợp tuần chưa trôi',
  'week:career:balanced': 'Đổi thứ tự ưu tiên giữa tuần khiến việc nào cũng dở dang',
  'week:money:first': 'Chi quá tay vì hưng phấn nhất thời mà phá khung dự trù',
  'week:money:second': 'Xuất ngân sách lớn vội vã khi chưa kiểm chứng kỹ',
  'week:money:balanced': 'Bỏ sót khoản chi lặt vặt làm lệch cân đối cuối tuần',
  'week:love:first': 'Đẩy nhịp cảm xúc quá nhanh khiến đối phương thấy áp lực',
  'week:love:second': 'Im lặng căng thẳng hoặc suy diễn quá đà chuyện nhỏ',
  'week:love:balanced': 'Để bận rộn cuốn mất sự hiện diện ấm áp bên người thân',
  'week:study:first': 'Học dàn trải quá nhiều nguồn cùng lúc làm rối trí',
  'week:study:second': 'Đẩy hết bài vở sang cuối tuần rồi học trong mệt mỏi',
  'week:study:balanced': 'Đọc lướt qua loa mà không tự tóm lại ý cốt lõi',
  'week:friends:first': 'Nhận quá nhiều lịch hẹn vượt quá quỹ năng lượng tuần',
  'week:friends:second': 'Cuốn vào chuyện thị phi hay so sánh vô ích',
  'week:friends:balanced': 'Ngại nói rõ giới hạn khiến bản thân bị động',
  'week:general:first': 'Đốt giai đoạn vì nóng lòng muốn thấy kết quả ngay',
  'week:general:second': 'Tự ép mình cầu toàn quá mức khi tuần cần nhịp nhẹ',
  'week:general:balanced': 'Để xao nhãng nhỏ cắt vụn lịch trình cả tuần',
  'week:other:first': 'Chốt vội khi mới nghe thông tin từ một phía',
  'week:other:second': 'Loay hoay lo âu mà không viết rõ phương án',
  'week:other:balanced': 'Để ý kiến ồn ào bên ngoài làm lệch chuẩn của mình',

  'month:career:first': 'Chủ quan trước đà thuận mà lơ là khâu kiểm tra chất lượng',
  'month:career:second': 'Nhảy bước vội vàng vì sốt ruột trước tốc độ người khác',
  'month:career:balanced': 'Để việc vụn phát sinh nuốt trọn tháng mà không có mốc hoàn thành',
  'month:money:first': 'Nới lỏng kỷ luật ngân sách để chạy theo thứ hào nhoáng ngắn hạn',
  'month:money:second': 'Mềm lòng trước lời mời hấp dẫn bề ngoài mà thiếu kiểm chứng',
  'month:money:balanced': 'Đợi sát cuối tháng mới rà lại các khoản lệch',
  'month:love:first': 'Mải bận rộn mà quên dành thời gian lắng nghe chân thành',
  'month:love:second': 'Đem áp lực bên ngoài trút lên sự gắn kết gần gũi nhất',
  'month:love:balanced': 'Nửa vời trong cách bày tỏ khiến đối phương khó hiểu ý thật',
  'month:study:first': 'Đặt giáo trình tháng quá ôm đồm rồi bỏ dở giữa chừng',
  'month:study:second': 'Nản sớm khi chạm phần khó thay vì chia nhỏ gỡ dần',
  'month:study:balanced': 'Học thất thường theo cảm hứng làm đứt mạch tích lũy',
  'month:friends:first': 'Tin quá nhanh vào lời hứa xã giao chưa qua thực tế',
  'month:friends:second': 'Giữ thành kiến cũ mà bỏ lỡ kết nối thiện lành',
  'month:friends:balanced': 'Cố chiều lòng tất cả mọi người rồi tự thấy kiệt sức',
  'month:general:first': 'Mở quá nhiều dự định mới cùng lúc làm loãng kết quả chính',
  'month:general:second': 'Coi tháng lắng nhịp là thụt lùi thay vì lúc nạp lực',
  'month:general:balanced': 'Bỏ qua bước tự soi lại giữa tháng khi nhịp bắt đầu lệch',
  'month:other:first': 'Hành động theo hứng khởi thoáng qua mà thiếu khâu chuẩn bị',
  'month:other:second': 'Chần chừ quá lâu đến mức đánh mất quyền chủ động',
  'month:other:balanced': 'Đòi bảo chứng tuyệt đối từ bên ngoài trước khi tự định chuẩn',

  'quarter:career:first': 'Mở quá nhiều mặt trận trong một quý khi sức lõi chưa kịp theo',
  'quarter:career:second': 'Đổi cấu trúc công việc đột ngột khi chưa có cầu chuyển tiếp',
  'quarter:career:balanced': 'Giữ mãi quy trình cồng kềnh chỉ vì ngại sửa sớm',
  'quarter:money:first': 'Đánh đổi độ an toàn dài hạn lấy nhịp tăng mỏng nền',
  'quarter:money:second': 'Trói nguồn lực vào thỏa thuận mập mờ vượt sức chịu quý',
  'quarter:money:balanced': 'Thiếu khoản đệm mùa khiến kế hoạch quý dễ bị động',
  'quarter:love:first': 'Bỏ qua tín hiệu cảm xúc nhỏ để khoảng cách lớn dần theo tháng',
  'quarter:love:second': 'Phòng vệ cứng nhắc khi cả hai đang cần sự bao dung',
  'quarter:love:balanced': 'Để sự quen thuộc làm nhạt đi sự chăm chút tinh thần',
  'quarter:study:first': 'Chạy theo số lượng đầu sách mà thiếu độ ngấm thực hành',
  'quarter:study:second': 'Tự xoay xở một mình khi vướng thay vì hỏi người có kinh nghiệm',
  'quarter:study:balanced': 'Đổi hướng học giữa quý trước khi kịp tạo chiều sâu',
  'quarter:friends:first': 'Kỳ vọng quá cao ở mối hợp tác mới chưa thử lửa chữ tín',
  'quarter:friends:second': 'Giữ các vòng kết nối tiêu hao suốt quý vì nể nang',
  'quarter:friends:balanced': 'Lơ là liên lạc khiến tình bạn quý nguội dần',
  'quarter:general:first': 'Chạy căng liên tục suốt quý mà không chừa nhịp hồi sức',
  'quarter:general:second': 'Nản vì tiến độ chậm mà bỏ dở nền tảng đang thành hình',
  'quarter:general:balanced': 'Bận rộn cả quý nhưng không đọng lại cột mốc rõ rệt',
  'quarter:other:first': 'Phớt lờ dấu hiệu cảnh báo sớm vì quá tin kịch bản đẹp',
  'quarter:other:second': 'Ôm nỗi lo mơ hồ cả quý mà không tách việc kiểm soát được',
  'quarter:other:balanced': 'Ngồi đợi hoàn cảnh tự đổi mà không chỉnh cách tiếp cận',

  'year:career:first': 'Tự mãn với thắng lợi đầu năm mà quên nâng cấp năng lực dài hạn',
  'year:career:second': 'Rẽ hướng sự nghiệp trong lúc bức bối khi chưa đủ bệ phóng',
  'year:career:balanced': 'Ôm quá nhiều vai trò rời rạc làm mờ thế mạnh sắc nhất',
  'year:money:first': 'Mở rộng nguồn lực quá nóng vượt ngưỡng kiểm soát bền vững',
  'year:money:second': 'Dồn hết vào một cửa thiếu kiểm chứng hoặc bỏ thói quen tích lũy',
  'year:money:balanced': 'Quên rà lại mỗi quý khiến kế hoạch năm trượt quỹ đạo',
  'year:love:first': 'Đinh ninh gắn bó sẽ tự bền mà ít chăm chút qua từng chặng',
  'year:love:second': 'Mang vết xước cũ làm rào chắn cho sự cởi mở chân thành',
  'year:love:balanced': 'Né cuộc trò chuyện sâu về giá trị chung để khác biệt kéo dài',
  'year:study:first': 'Lên danh sách học quá dàn trải khiến công sức bị chia mỏng',
  'year:study:second': 'Coi nhẹ sức mạnh tích lũy đều tay mà chỉ đợi cảm hứng bất chợt',
  'year:study:balanced': 'Học nhiều lý thuyết nhưng ngại va chạm thực tế',
  'year:friends:first': 'Mở rộng quan hệ ồ ạt thiếu chọn lọc dẫn tới hiểu nhầm',
  'year:friends:second': 'Níu giữ những kết nối đã lệch hẳn nhịp sống khiến lòng nặng',
  'year:friends:balanced': 'Để bận rộn dài ngày làm đứt mạch chăm sóc bạn tri kỷ',
  'year:general:first': 'Chạy theo cường độ ngắn hạn mà hao hụt sức khỏe và bình an',
  'year:general:second': 'So sánh năm cắm rễ của mình với cú chạy nước rút của người khác',
  'year:general:balanced': 'Trôi theo quán tính cũ mà không định kỳ chỉnh lại hướng lớn',
  'year:other:first': 'Chốt bước ngoặt lớn theo áp lực ngoài khi bên trong chưa chín',
  'year:other:second': 'Để nỗi sợ sai làm đóng băng cơ hội chuyển hóa đáng giá',
  'year:other:balanced': 'Để chuyện dang dở rút cạn tâm trí suốt năm mà không đặt mốc chốt',
};
