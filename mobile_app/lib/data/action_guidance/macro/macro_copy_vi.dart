import '../../../app_locale.dart';
import '../../models/models.dart';
import '../cosmic_headline_composer.dart';
import '../cosmic_time_anchor.dart';
import 'macro_copy_types.dart';

/// Handcrafted Vietnamese VIP Macro Copy Pack (`week`, `month`, `quarter`, `year`).
///
/// Synthesizes real BaZi (Thập Thần, Địa Chi, Lưu Niên/Lưu Nguyệt/Đại Vận),
/// Zi Wei (Tứ Hóa tại cung mục tiêu), Numerology personal cycles, and
/// sub-window trajectory curves with zero intraday leakage and zero collisions.
class MacroCopyVi extends MacroCopyPack {
  const MacroCopyVi();

  @override
  AppLocale get locale => AppLocale.vietnamese;

  String _seasonLabel(int seasonIndex) => switch (seasonIndex % 4) {
    0 => 'tiết khí mùa Xuân đang khơi mầm',
    1 => 'tiết khí mùa Hạ đang mở thế vượng',
    2 => 'tiết khí mùa Thu đang thu liễm và sàng lọc',
    _ => 'tiết khí mùa Đông đang lắng sâu tích trữ',
  };

  @override
  String buildAnchorSentence({
    required CosmicTimeAnchor anchor,
    required MacroProfile profile,
  }) {
    final pfx = switch (anchor.period) {
      TimePeriod.week => 'Trong nhịp tuần này',
      TimePeriod.month => 'Trong chu kỳ tháng này',
      TimePeriod.quarter => 'Xuyên suốt quý này',
      TimePeriod.year => 'Trong đại cục năm nay',
      _ => 'Trong chu kỳ hiện tại',
    };

    final transit = switch (anchor.period) {
      TimePeriod.week => anchor.dayText != null
          ? 'khởi nhịp từ khí ngày ${anchor.dayText}'
          : 'theo dòng chuyển động tuần',
      TimePeriod.month => anchor.monthText != null
          ? 'dưới nguyệt lệnh ${anchor.monthText}'
          : 'dưới nguyệt lệnh hiện hành',
      TimePeriod.quarter => anchor.monthText != null
          ? 'giữa ${_seasonLabel(profile.seasonIndex)} qua tháng ${anchor.monthText}'
          : 'giữa ${_seasonLabel(profile.seasonIndex)}',
      TimePeriod.year => () {
          final yr = anchor.yearText != null
              ? 'dưới lưu niên ${anchor.yearText}'
              : 'trong lưu niên hiện hành';
          final hasDecade = profile.decadePillar != null &&
              profile.decadePillar!.isNotEmpty;
          return hasDecade ? '$yr kết hợp mạch đại vận đang hành' : yr;
        }(),
      _ => 'theo chu kỳ thời vận',
    };

    final cat = switch (anchor.category) {
      ReadingCategory.career => 'xét trên lộ trình sự nghiệp',
      ReadingCategory.love => 'xét về chiều sâu tình cảm',
      ReadingCategory.money => 'về mặt hoạch định nguồn lực',
      ReadingCategory.study => 'trên chặng đường học hỏi và trau dồi',
      ReadingCategory.friends => 'trong mạng lưới giao hảo và đồng hành',
      ReadingCategory.general => 'đối với bức tranh tổng thể',
      ReadingCategory.other => 'trước trăn trở bạn đang đặt ra',
    };

    final elem = anchor.elementText;
    final interaction = switch (anchor.lean) {
      CosmicLean.first => elem != null
          ? 'mạch thời vận đang tạo lực nâng đỡ rõ nét cho bản mệnh $elem của bạn'
          : 'mạch thời vận đang mở ra thế nâng đỡ rõ nét cho hướng đi của bạn',
      CosmicLean.second => elem != null
          ? 'khí vận thiên về rèn độ vững cho bản mệnh $elem và ưu tiên sự chừng mực'
          : 'khí vận thiên về rèn độ vững và ưu tiên sự chọn lọc chừng mực',
      CosmicLean.balanced => elem != null
          ? 'thời vận và bản mệnh $elem đang đứng ở điểm giao thoa cần sự điềm tĩnh định vị'
          : 'các dòng khí đang đứng ở điểm giao thoa cần sự điềm tĩnh định vị',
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
    final godPart = switch (profile.dominantTenGod) {
      'wealth' => switch (anchor.period) {
        TimePeriod.week => 'Bát Tự tuần này khơi rõ khí Tài Tinh thiên về hiệu quả thực tế',
        TimePeriod.month => 'Tháng này mạch Tài Tinh nổi trội giúp khả năng xoay chuyển nguồn lực sắc bén hơn',
        TimePeriod.quarter => 'Quý này khí Tài Tinh dẫn nhịp, hướng tâm trí bạn tới những kết quả đo lường được',
        _ => 'Lưu niên năm nay làm nổi bật trục Tài Tinh, mở ra bài toán quản trị và tăng trưởng thực chất',
      },
      'authority' => switch (anchor.period) {
        TimePeriod.week => 'Bát Tự tuần này mang sắc thái Quan Sát đòi hỏi kỷ luật và trách nhiệm rõ ràng',
        TimePeriod.month => 'Tháng này khí Quan Sát tác động mạnh, vừa mở vị thế mới vừa thử thách bản lĩnh chịu áp lực',
        TimePeriod.quarter => 'Quý này mạch Quan Sát đặt bạn vào tâm điểm của quy chuẩn, trật tự và sự khẳng định vai trò',
        _ => 'Lưu niên năm nay kích hoạt rõ trục Quan Sát, đánh thức khát vọng định vị vị thế đi kèm trọng trách lớn',
      },
      'output' => switch (anchor.period) {
        TimePeriod.week => 'Bát Tự tuần này vượng khí Thực Thương khơi mở sức sáng tạo và nhu cầu thể hiện',
        TimePeriod.month => 'Tháng này mạch Thực Thương dồi dào giúp ý tưởng mới tuôn chảy và dễ tạo dấu ấn cá nhân',
        TimePeriod.quarter => 'Quý này khí Thực Thương thúc đẩy đổi mới phương pháp và tháo bỏ những khuôn mẫu cũ kỹ',
        _ => 'Lưu niên năm nay đề cao năng lượng Thực Thương, khuyến khích bạn bứt khỏi lối mòn bằng năng lực riêng',
      },
      'resource' => switch (anchor.period) {
        TimePeriod.week => 'Bát Tự tuần này nhận khí Ấn Tinh êm ấm thiên về lắng nghe, học hỏi và bồi đắp nền',
        TimePeriod.month => 'Tháng này mạch Ấn Tinh nâng đỡ chiều sâu tư duy và khả năng nhận sự chỉ dẫn quý giá',
        TimePeriod.quarter => 'Quý này khí Ấn Tinh nuôi dưỡng nội lực, tạo điều kiện củng cố kiến thức và chỗ dựa tinh thần',
        _ => 'Lưu niên năm nay đặt trọng tâm vào trục Ấn Tinh, thiên về tích lũy chiều sâu và hoàn thiện nền tảng dài lâu',
      },
      _ => switch (anchor.period) {
        TimePeriod.week => 'Bát Tự tuần này nổi khí Tỷ Kiếp nhấn mạnh sự phối hợp ngang hàng và ranh giới cá nhân',
        TimePeriod.month => 'Tháng này mạch Tỷ Kiếp vừa mở rộng kết nối đồng hành vừa nhắc bạn giữ vững chính kiến giữa cạnh tranh',
        TimePeriod.quarter => 'Quý này khí Tỷ Kiếp đưa yếu tố tập thể và phân chia vai trò trở thành phép thử quan trọng',
        _ => 'Lưu niên năm nay xoay quanh trục Tỷ Kiếp, đòi hỏi sự tỉnh táo khi hợp lực để tránh phân tán công sức',
      },
    };

    final mutagenPart = switch (profile.ziWeiPattern) {
      'triad_auspicious' =>
        'đặc biệt cung chủ quản hội tụ thế Tam Kỳ Gia Hội (Lộc Quyền Khoa tương phùng) mở ra độ hanh thông hiếm gặp',
      'double_lu' =>
        'đặc biệt cung chủ quản đón Song Lộc trùng phùng nuôi dưỡng mạnh nguồn lực và cơ hội',
      'double_ji' =>
        'nhưng thế Song Kỵ điệp chiếu tại cung liên quan cũng cảnh báo cần thận trọng gỡ nút thắt gốc trước khi mở rộng',
      'flying_lu' =>
        'kèm mạch Phi Hóa Lộc hướng thẳng về cung chủ quản khơi thông dòng cơ hội chủ động',
      'flying_ji' =>
        'nhưng tia Phi Hóa Kỵ chạm cung liên quan nhắc bạn kiểm soát chặt các chi tiết ngầm dễ gây hụt nhịp',
      _ => switch (profile.ziWeiMutagen) {
        'lu' => 'trong khi cung chủ quản đón Hóa Lộc mở dòng sinh khí và cơ hội thuận tay',
        'quan' => 'cộng hưởng cùng Hóa Quyền tiếp thêm thế chủ động và sức quyết đoán cầm nhịp',
        'ke' => 'đi kèm Hóa Khoa soi sáng phương pháp, giúp mọi trao đổi thêm phần minh bạch và có quý nhân dẫn lối',
        _ => 'nhưng dấu ấn Hóa Kỵ tại cung liên quan cũng nhắc bạn sớm tháo gỡ nút thắt ngầm thay vì bỏ qua chi tiết nhỏ',
      },
    };

    final relationPart = switch (profile.baziSpecialPattern) {
      'heaven_earth_clash' =>
        'giữa cục diện Thiên Khắc Địa Xung báo hiệu bước ngoặt chuyển hóa lớn cần sự bản lĩnh và tỉnh táo cao độ.',
      'decade_year_clash' =>
        'trong thế Tuế Vận tương xung tạo sức ép đổi mới khiến lối đi cũ khó giữ nguyên như trước.',
      'three_harmony' =>
        'được thế Tam Hợp cục nâng đỡ giúp các nguồn lực bên ngoài dễ quy tụ về cùng một hướng.',
      'decade_year_sync' =>
        'nhờ nhịp Tuế Vận tương hợp khuếch đại rõ nét những gì bạn kiên trì theo đuổi.',
      'thai_tue' =>
        'trước nhịp Thái Tuế chuyển vận nhắc bạn ưu tiên sự điềm tĩnh, chắc chắn và tránh nóng vội.',
      'void_branch' =>
        'chạm khoảng lặng Tuần Không nên thành quả bề ngoài đến chậm hơn nhưng lại rất tốt cho việc rà soát chiều sâu.',
      _ => switch (profile.branchRelation) {
        'combination' => 'nhờ địa chi tương hợp giữ cho dòng vận chuyển hóa khá êm.',
        'clash' => 'trước nhịp địa chi xung động báo hiệu những bước ngoặt cần linh hoạt thích ứng.',
        'friction' => 'dù vẫn có vài điểm ma sát ngầm đòi hỏi sự mềm mỏng trong ứng xử.',
        _ => 'trên nền địa chi bình hòa tạo khoảng lặng để bạn chủ động điều tiết.',
      },
    };

    return '$godPart, $mutagenPart, $relationPart';
  }

  @override
  String buildStrategySentence({
    required TimePeriod period,
    required DecisionMode mode,
    required CosmicLean lean,
    required MacroProfile profile,
    required int variant,
  }) {
    final tensionPhrase = switch (profile.tensionState) {
      'steady_tail' => 'Nền tảng hỗ trợ khá êm và ít lực cản bất ngờ',
      'opportunity_wave' => 'Cơ hội mở rộng đi song hành với nhịp biến động mạnh',
      'quiet_build' => 'Bề mặt tình hình đang lắng nhịp để chờ độ chín sâu hơn',
      _ => 'Lực cản ngoại cảnh và độ nhiễu đang hiện diện khá rõ',
    };

    final strategy = _modeHorizonCore(period, mode, lean);
    final bridge = (lean == CosmicLean.first &&
            (profile.tensionState == 'high_friction' ||
                profile.tensionState == 'quiet_build'))
        ? '; tuy vậy, '
        : (lean == CosmicLean.second && profile.tensionState == 'steady_tail')
        ? '; dù vậy, '
        : '; ';
    return '$tensionPhrase$bridge$strategy.';
  }

  String _modeHorizonCore(TimePeriod period, DecisionMode mode, CosmicLean lean) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return switch (period) {
        TimePeriod.week => 'cán cân tuần này ở thế ngang sức nên hãy giữ lịch trình linh hoạt và chỉ chốt phần đã chắc tay',
        TimePeriod.month => 'hai chiều lựa chọn trong tháng đang tương đương nhau, phù hợp để thử nghiệm quy mô nhỏ trước khi định đoạt',
        TimePeriod.quarter => 'cục diện quý này ở trạng thái chuyển giao cân bằng, ưu tiên giữ biên độ an toàn thay vì dồn toàn lực một phía',
        _ => 'đại cục năm nay ở thế quân bình đối trọng, cho phép bạn chủ động chọn nhịp độ vừa sức thay vì chạy theo cực đoan',
      };
    }

    final first = lean == CosmicLean.first;
    final h = period.wireValue;
    return switch (mode) {
      DecisionMode.yesNo => first
          ? switch (h) {
              'week' => 'cán cân tuần nghiêng về phương án đồng thuận và mở nhịp triển khai ngay những bước đầu tiên',
              'month' => 'tổng cục tháng ủng hộ sự gật đầu có chuẩn bị để tận dụng trọn vẹn chu kỳ thuận lợi này',
              'quarter' => 'tầm nhìn quý mở rộng cánh cửa đón nhận, thích hợp để bạn xác lập mục tiêu mới và bắt đầu gieo hạt',
              _ => 'bức tranh cả năm nghiêng rõ về sự đón nhận chủ động, mở ra chương phát triển đáng giá nếu bạn giữ đúng kỷ luật',
            }
          : switch (h) {
              'week' => 'cán cân tuần khuyên bạn khéo léo từ chối các đề nghị vội để bảo toàn sự tập trung cho việc lõi',
              'month' => 'tổng cục tháng cho thấy chưa nên gật đầu mở rộng ngay, tạm khép lại lời mời thiếu chắc chắn sẽ an toàn hơn',
              'quarter' => 'tầm nhìn quý ưu tiên thế phòng thủ chọn lọc, nói không với những hạng mục chưa rõ nền tảng giúp bạn giữ vững nguồn lực',
              _ => 'bức tranh cả năm nhắc bạn giữ ranh giới chặt chẽ, ưu tiên bảo toàn thành quả và sàng lọc kỹ thay vì ôm thêm cam kết mới',
            },
      DecisionMode.actWait => first
          ? switch (h) {
              'week' => 'nhịp tuần ủng hộ sự chủ động ra tay sớm để tạo đà thông suốt cho các đầu việc then chốt',
              'month' => 'chu kỳ tháng khuyến khích biến kế hoạch thành bước đi cụ thể theo từng tuần thay vì chỉ dừng ở bàn giấy',
              'quarter' => 'giai đoạn quý là thời điểm đẹp để khởi động lộ trình mới và tạo dấu ấn thực tế qua từng mốc kiểm chứng',
              _ => 'vận trình năm ủng hộ tinh thần tiên phong có lộ trình, chuyển hóa sự chuẩn bị lâu nay thành bước ngoặt rõ rệt',
            }
          : switch (h) {
              'week' => 'nhịp tuần hợp với việc quan sát, rà lại chi tiết và chờ thời điểm thuận tay hơn trong tuần trước khi chốt hạ',
              'month' => 'chu kỳ tháng khuyên bạn ưu tiên tích lũy, hoàn thiện khâu hậu phương và giữ sức cho những nhịp sáng hơn sắp tới',
              'quarter' => 'giai đoạn quý đóng vai trò bản lề củng cố nội lực; chậm lại có chủ đích giúp bạn tránh tiêu hao vì bước đi non chín',
              _ => 'vận trình năm mang tính dưỡng sức và chuẩn bị chiến lược sâu, giữ thế phòng thủ chủ động sẽ mở ra bệ phóng vững hơn về sau',
            },
      DecisionMode.advanceRetreat => first
          ? switch (h) {
              'week' => 'đà tuần thuận để bạn chủ động tiến thêm một nấc trong tiến độ và mở rộng phạm vi ảnh hưởng',
              'month' => 'thế vận tháng nâng đỡ bước tiến chắc chắn, giúp bạn từng bước khẳng định năng lực qua kết quả cụ thể',
              'quarter' => 'cục diện quý mở đường cho chiến lược tăng tốc có kiểm soát nhằm mở rộng vị thế bền vững',
              _ => 'đại vận năm ủng hộ bước tiến dài hơi, khuyến khích bạn nâng chuẩn mực và vươn tới tầm vóc lớn hơn',
            }
          : switch (h) {
              'week' => 'khí tuần khuyên nên chủ động thu gọn phạm vi, lùi một nhịp để xử lý gọn các tồn đọng trước mắt',
              'month' => 'thế vận tháng ưu tiên bước lùi chiến thuật nhằm giảm tải áp lực và gia cố lại phòng tuyến cốt lõi',
              'quarter' => 'cục diện quý thích hợp để tái cơ cấu, cắt bớt mũi nhọn kém hiệu quả và bảo toàn sức bền đường dài',
              _ => 'đại vận năm đề cao nghệ thuật thu mình củng cố gốc rễ, giữ vững thành quả sẵn có thay vì lao vào cuộc đua tốn sức',
            },
      DecisionMode.stayGo => first
          ? switch (h) {
              'week' => 'vị trí hiện tại trong tuần vẫn đang là điểm tựa ổn định để bạn hoàn thiện tốt phần việc dang dở',
              'month' => 'bối cảnh tháng ủng hộ sự gắn bó bền bỉ, khai thác sâu hơn những giá trị sẵn có thay vì xáo trộn vội vàng',
              'quarter' => 'giai đoạn quý cho thấy mảnh đất hiện tại vẫn còn dư địa tăng trưởng nếu bạn kiên nhẫn đào sâu thêm một tầng',
              _ => 'trục vận năm nghiêng về việc bám rễ sâu và nâng tầm ngay tại nền tảng hiện hữu trước khi nghĩ tới chuyển dịch lớn',
            }
          : switch (h) {
              'week' => 'nhịp tuần gợi mở sự dịch chuyển linh hoạt, mạnh dạn bước khỏi thói quen cũ đang gây trì trệ',
              'month' => 'bối cảnh tháng thúc đẩy một sự chuyển dịch cần thiết để bạn tiếp cận không gian mới thoáng đãng và hợp nhịp hơn',
              'quarter' => 'giai đoạn quý đánh dấu điểm chín muồi để khép lại môi trường đã chạm trần và chuẩn bị lộ trình chuyển sang chương mới',
              _ => 'trục vận năm mở ra chu kỳ đổi mới không gian sống và phát triển, sẵn sàng dời bước có kế hoạch hướng tới chân trời rộng mở hơn',
            },
      DecisionMode.keepLetGo => first
          ? switch (h) {
              'week' => 'những nguyên tắc và giá trị bạn đang nắm giữ vẫn phát huy tác dụng tốt trong suốt tuần này',
              'month' => 'chu kỳ tháng khuyến khích kiên định bảo vệ thành quả và tiếp tục chăm chút cho điều thực sự có ý nghĩa lâu dài',
              'quarter' => 'tầm nhìn quý khẳng định giá trị bền vững của điều bạn đang gìn giữ, chưa phải lúc buông tay vì dao động ngắn hạn',
              _ => 'vận trình năm đề cao sự thủy chung với cốt lõi, bền bỉ nuôi dưỡng nền tảng quý giá để thu hái quả ngọt theo thời gian',
            }
          : switch (h) {
              'week' => 'khí tuần ủng hộ việc buông bớt những đầu việc rườm rà để giải phóng sự nhẹ nhõm cho tâm trí',
              'month' => 'chu kỳ tháng là dịp thích hợp để sàng lọc và rời tay khỏi những ràng buộc không còn mang lại sinh khí',
              'quarter' => 'tầm nhìn quý nhắc bạn tinh giản mạnh tay những gánh nặng cũ nhằm tạo khoảng trống cho bước chuyển mình sắp tới',
              _ => 'vận trình năm mang sứ mệnh thanh lọc sâu sắc, nhẹ lòng khép lại chương cũ đã hoàn thành vai trò để đón nguồn lực mới',
            },
      DecisionMode.commitWithdraw => first
          ? switch (h) {
              'week' => 'các tín hiệu trong tuần đủ rõ để bạn xác lập thỏa thuận minh bạch và đồng hành dứt khoát',
              'month' => 'chu kỳ tháng tạo nền tin cậy tốt cho việc gắn bó dài hơi và thực hiện trọn vẹn các mốc cam kết chung',
              'quarter' => 'cục diện quý nâng đỡ những liên kết chiến lược có chiều sâu, càng rõ ràng trách nhiệm càng dễ tạo đòn bẩy lớn',
              _ => 'bức tranh năm ủng hộ sự dấn thân bền bỉ vào một định hướng xứng tầm, lấy chữ tín làm nền móng bứt phá lâu dài',
            }
          : switch (h) {
              'week' => 'khí tuần nhắc bạn giữ khoảng cách an toàn, tránh buộc mình vào lời hứa vượt quá biên độ thực tế',
              'month' => 'chu kỳ tháng bộc lộ vài điểm thiếu đồng bộ, chủ động rút lui sớm hoặc thu hẹp ràng buộc sẽ giúp bạn nhẹ gánh',
              'quarter' => 'cục diện quý khuyên bạn thu hồi nguồn lực khỏi những cam kết mờ nhạt để bảo vệ quỹ thời gian cho mục tiêu xứng đáng hơn',
              _ => 'bức tranh năm ưu tiên sự tự chủ linh hoạt, khéo léo rút khỏi các ràng buộc tiêu hao để giữ trọn quyền chủ động đường dài',
            },
      DecisionMode.leftRight => first
          ? switch (h) {
              'week' => 'nhịp tuần đề cao thái độ tĩnh tại, lắng nghe sâu và quan sát kỹ trước khi phát biểu hay phản ứng',
              'month' => 'chu kỳ tháng nghiêng về hướng nội thu nạp, chắt lọc thông tin đa chiều để xây dựng góc nhìn sắc sảo',
              'quarter' => 'giai đoạn quý ủng hộ chiến lược ẩn mình tích lũy, ưu tiên chất lượng chiều sâu hơn là phô trương bề nổi',
              _ => 'vận trình năm thiên về thế âm nhu điềm tĩnh, lấy sự thấu hiểu và bền bỉ âm thầm làm nguồn sức mạnh dẫn đường',
            }
          : switch (h) {
              'week' => 'nhịp tuần mở cửa cho sự chủ động lên tiếng, chia sẻ góc nhìn và dẫn dắt cuộc đối thoại tích cực',
              'month' => 'chu kỳ tháng nâng đỡ khí thế hướng ngoại, tự tin bước ra ánh sáng để kết nối và lan tỏa dấu ấn riêng',
              'quarter' => 'giai đoạn quý khuyến khích thái độ xông xáo thể hiện bản lĩnh, biến ý tưởng ấp ủ thành tiếng nói có trọng lượng',
              _ => 'vận trình năm thiên về thế dương chủ động, thuận lợi để bạn khẳng định vị thế công khai và mở rộng tầm ảnh hưởng',
            },
      DecisionMode.reasonEmotion => first
          ? switch (h) {
              'week' => 'nhịp tuần đòi hỏi sự tỉnh táo khách quan, bám sát dữ kiện thực tế hơn là quyết theo cảm xúc nhất thời',
              'month' => 'chu kỳ tháng ủng hộ tư duy hệ thống và kiểm chứng rõ ràng giúp mọi quyết sách giữ vững độ chuẩn xác',
              'quarter' => 'giai đoạn quý đặt lý trí sáng suốt lên hàng đầu, lập khung tiêu chí rạch ròi sẽ bảo vệ bạn khỏi nhiễu loạn cảm tính',
              _ => 'trục vận năm lấy bản lĩnh phân tích sắc lạnh làm la bàn, ưu tiên hiệu quả dài hạn và cấu trúc vững vàng',
            }
          : switch (h) {
              'week' => 'nhịp tuần đánh thức sự tinh nhạy của trực giác, lắng nghe cảm nhận chân thật sẽ giúp bạn chọn hướng êm lòng',
              'month' => 'chu kỳ tháng nuôi dưỡng sự đồng cảm và kết nối sâu, những rung cảm tự nhiên đang chỉ ra điều thực sự hợp với bạn',
              'quarter' => 'giai đoạn quý đề cao giá trị tinh thần và sự thấu hiểu con người, đừng bỏ quên tiếng nói nội tâm sau những tính toán khô cứng',
              _ => 'trục vận năm hướng bạn về sự hòa hợp từ bên trong, chọn con đường nuôi dưỡng bình an và cảm hứng bền bỉ',
            },
      DecisionMode.confrontAvoid => first
          ? switch (h) {
              'week' => 'nhịp tuần thích hợp để mở lời thẳng thắn, tháo gỡ gọn gàng khúc mắc thay vì để kéo dài sang tuần sau',
              'month' => 'chu kỳ tháng ủng hộ thái độ trực diện xây dựng, đối thoại minh bạch sẽ giúp khai thông điểm nghẽn tồn đọng',
              'quarter' => 'giai đoạn quý đòi hỏi sự dũng cảm nhìn thẳng vào vấn đề gốc rễ để xử lý dứt điểm một lần cho trọn vẹn',
              _ => 'đại cục năm khuyến khích bản lĩnh đối diện và giải quyết triệt để những nút thắt kéo dài nhằm mở đường cho chặng mới',
            }
          : switch (h) {
              'week' => 'nhịp tuần có vài điểm căng thẳng vụn vặt, khéo léo lùi bước tránh va chạm trực diện sẽ giữ được hòa khí',
              'month' => 'chu kỳ tháng khuyên bạn đứng ngoài các tranh luận tiêu hao, ưu tiên giữ bình an để tập trung vào việc của mình',
              'quarter' => 'giai đoạn quý đề cao sự mềm dẻo hóa giải, chủ động né thế đối đầu cứng nhắc giúp bảo toàn trọn vẹn nguyên khí',
              _ => 'đại cục năm lấy nhu thắng cương làm thượng sách, giữ ranh giới điềm đạm và tránh cuốn vào xung đột không đáng có',
            },
      DecisionMode.forwardBackward => 'hãy điều tiết nhịp độ tỉnh táo và bám sát các mốc thuận lợi của kỳ này',
    };
  }

  @override
  String buildTrajectorySentence({
    required TimePeriod period,
    required CosmicLean lean,
    required MacroProfile profile,
  }) {
    final unit = switch (period) {
      TimePeriod.week => 'tuần',
      TimePeriod.month => 'tháng',
      TimePeriod.quarter => 'quý',
      _ => 'năm',
    };
    return switch (profile.trajectoryShape) {
      'front_loaded' =>
        'Đà năng lượng sáng rõ hơn ở nửa đầu $unit, thuận lợi để bạn sớm định hình mũi nhọn rồi chuyển sang giữ nhịp chắc ở nửa sau.',
      'back_loaded' =>
        'Nhịp vận có xu hướng tích lũy âm thầm lúc mở đầu và bật sáng rõ rệt hơn về nửa sau $unit, nên hãy kiên nhẫn chuẩn bị cho các mốc thuận bên dưới.',
      'mid_peak' =>
        'Điểm hội tụ tốt nhất nằm ở quãng giữa $unit, thích hợp để bạn chuẩn bị kỹ ở đầu chặng, tập trung bứt phá đúng nhịp rồi rà soát gọn ở cuối chặng.',
      'wave' =>
        'Dòng khí lên xuống theo từng đợt xen kẽ suốt $unit thay vì đi thẳng một mạch, vì vậy chia nhỏ mục tiêu và bám sát các cửa sổ sáng nhất bên dưới sẽ tối ưu nhất.',
      _ =>
        'Mạch năng lượng duy trì độ ổn định khá đều xuyên suốt $unit, rất hợp với lối đi bền bỉ, kỷ luật và tiến từng bước chắc chắn.',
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
      TimePeriod.week => 'Trọng tâm tuần này: ',
      TimePeriod.month => 'Trọng tâm tháng này: ',
      TimePeriod.quarter => 'Trọng tâm quý này: ',
      _ => 'Trọng tâm năm nay: ',
    };

    final core = _shouldDoHorizonCategory(period, category, lean);
    final cycleNuance = _cycleExecutionNuance(
      profile.cycleArchetype,
      mode,
      lean,
      period,
    );
    return '$prefix$core $cycleNuance';
  }

  String _shouldDoHorizonCategory(
    TimePeriod period,
    ReadingCategory category,
    CosmicLean lean,
  ) {
    final key = '${period.wireValue}:${category.wireValue}:${lean.name}';
    return _viMacroShouldDo[key] ??
        _viMacroShouldDo['${period.wireValue}:general:${lean.name}']!;
  }

  String _cycleExecutionNuance(
    int cycle,
    DecisionMode mode,
    CosmicLean lean,
    TimePeriod period,
  ) {
    final cycleTone = switch (cycle) {
      1 => 'Nhịp chu kỳ khởi mầm ủng hộ việc đặt viên gạch đầu tiên thật gọn gàng',
      2 => 'Nhịp chu kỳ kết nối đề cao sự lắng nghe kiên nhẫn và phối hợp tinh tế',
      3 => 'Nhịp chu kỳ biểu đạt giúp lời trao đổi cởi mở và ý tưởng mới dễ được đón nhận',
      4 => 'Nhịp chu kỳ xây nền khuyến khích sự chỉn chu, quy trình rõ ràng và kỷ luật bền bỉ',
      5 => 'Nhịp chu kỳ chuyển mình nhắc bạn giữ tâm thế linh hoạt để xoay chuyển kịp thời',
      6 => 'Nhịp chu kỳ chăm chút ưu tiên sự hài hòa, trách nhiệm và củng cố niềm tin chung',
      7 => 'Nhịp chu kỳ đào sâu hợp với sự chiêm nghiệm tĩnh lặng và kiểm chứng thực chất',
      8 => 'Nhịp chu kỳ thu hoạch hướng sự tập trung vào hiệu suất rõ ràng và kết quả thực tế',
      _ => 'Nhịp chu kỳ thanh lọc thuận lợi để khép lại phần dang dở và tinh giản ưu tiên',
    };

    final modeAction = switch (mode) {
      DecisionMode.yesNo => lean == CosmicLean.second
          ? 'nên hãy giữ ranh giới lựa chọn thật dứt khoát.'
          : 'nên hãy chủ động đón nhận cơ hội phù hợp nhất.',
      DecisionMode.actWait => lean == CosmicLean.second
          ? 'nên hãy kiên nhẫn chuẩn bị kỹ trước khi ấn nút triển khai.'
          : 'nên hãy sớm chuyển dự định thành hành động đo lường được.',
      DecisionMode.advanceRetreat => lean == CosmicLean.second
          ? 'nên hãy lùi một nhịp để gia cố nền móng thật chắc.'
          : 'nên hãy tự tin đẩy nhịp tiến lên ở hạng mục mũi nhọn.',
      DecisionMode.stayGo => lean == CosmicLean.second
          ? 'nên hãy mở lối chuẩn bị chu đáo cho bước chuyển sang không gian mới.'
          : 'nên hãy kiên định bồi đắp chiều sâu ngay tại chỗ đứng hiện tại.',
      DecisionMode.keepLetGo => lean == CosmicLean.second
          ? 'nên hãy nhẹ nhàng cắt bỏ những phần việc không còn phục vụ mục tiêu.'
          : 'nên hãy bền bỉ gìn giữ những giá trị cốt lõi đã kiểm chứng.',
      DecisionMode.commitWithdraw => lean == CosmicLean.second
          ? 'nên hãy khéo léo thu gọn ràng buộc để giữ thế chủ động.'
          : 'nên hãy xác lập cam kết minh bạch và đi tới cùng với lời hứa.',
      DecisionMode.leftRight => lean == CosmicLean.second
          ? 'nên hãy tự tin cất tiếng nói và chủ động dẫn nhịp trao đổi.'
          : 'nên hãy ưu tiên quan sát sâu và thu nạp thông tin đa chiều.',
      DecisionMode.reasonEmotion => lean == CosmicLean.second
          ? 'nên hãy tin tưởng vào cảm nhận chân thành và sự bình an nội tâm.'
          : 'nên hãy bám sát dữ kiện khách quan và tiêu chí rõ ràng.',
      DecisionMode.confrontAvoid => lean == CosmicLean.second
          ? 'nên hãy giữ sự điềm đạm mềm mỏng để hóa giải căng thẳng từ xa.'
          : 'nên hãy mở cuộc đối thoại thẳng thắn để gỡ dứt điểm khúc mắc.',
      DecisionMode.forwardBackward => 'nên hãy điều tiết tiến độ thật chủ động.',
    };

    return '$cycleTone, $modeAction';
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
    final key = '${period.wireValue}:${category.wireValue}:${lean.name}';
    final core = _viMacroAvoid[key] ??
        _viMacroAvoid['${period.wireValue}:general:${lean.name}']!;

    final frictionNote = _frictionWarning(profile, mode, lean);
    final modeGuard = switch (mode) {
      DecisionMode.yesNo => 'Không gật đầu hay khước từ theo áp lực đám đông',
      DecisionMode.actWait => 'Không đánh đồng sự kiên nhẫn chuẩn bị với tâm lý trì hoãn thụ động',
      DecisionMode.advanceRetreat => 'Không đẩy tốc độ vượt sức chịu đựng hay lùi bước vì dao động nhất thời',
      DecisionMode.stayGo => 'Không xáo trộn nền tảng ổn định chỉ vì cảm giác bồn chồn thoáng qua',
      DecisionMode.keepLetGo => 'Không níu giữ những thói quen cũ kỹ đã cản trở sự nhẹ nhõm',
      DecisionMode.commitWithdraw => 'Không ràng buộc mình vào cam kết mờ nhạt thiếu ranh giới rõ ràng',
      DecisionMode.leftRight => 'Không để sự im lặng quá mức hay nóng vội lên tiếng làm lệch nhịp chung',
      DecisionMode.reasonEmotion => 'Không tách rời dữ kiện thực tế khỏi sự lắng nghe cảm nhận chân thật',
      DecisionMode.confrontAvoid => 'Không để cảm xúc bốc đồng đẩy bất đồng nhỏ thành căng thẳng kéo dài',
      DecisionMode.forwardBackward => 'Không bỏ qua bước tự đánh giá giữa chặng',
    };
    final cadence = switch (period) {
      TimePeriod.week => '(tránh dồn mọi quyết định quan trọng vào sát cuối tuần).',
      TimePeriod.month => '(tránh vội vàng tuần đầu rồi hụt hơi giữa tháng).',
      TimePeriod.quarter => '(tránh dàn trải nguồn lực khiến mục tiêu quý bị phân tán).',
      _ => '(tránh đổi hướng liên tục giữa năm làm ngắt quãng đà tích lũy).',
    };

    return '$core $frictionNote. $modeGuard $cadence';
  }

  String _frictionWarning(
    MacroProfile profile,
    DecisionMode mode,
    CosmicLean lean,
  ) {
    if (profile.mercuryRetrograde &&
        (profile.horizon == 'week' || profile.horizon == 'month')) {
      return 'Lưu ý rà kỹ từng điều khoản trao đổi và lịch hẹn để tránh hiểu nhầm do thông tin truyền đạt thiếu đồng bộ';
    }
    return switch (profile.ziWeiMutagen) {
      'ji' =>
        'Đặc biệt cảnh giác tâm lý cố chấp hoặc bỏ sót một nút thắt nhỏ ngay ở khâu tưởng như đã quen thuộc',
      'quan' => profile.branchRelation == 'clash'
          ? 'Tránh đẩy ý chí cá nhân quá gắt giữa lúc ngoại cảnh xung động khiến đôi bên khó tìm tiếng nói chung'
          : 'Cảnh giác xu hướng ôm quyền quyết đoán một chiều mà bỏ qua góc nhìn phản biện thực tế từ người đồng hành',
      'lu' => profile.branchRelation == 'clash'
          ? 'Đừng để cảm giác thuận lợi ban đầu làm bạn xem nhẹ các biến số bất ngờ từ địa chi xung động'
          : 'Tránh tâm lý chủ quan khi thấy cơ hội đến thuận tay mà nới lỏng kỷ luật kiểm soát chất lượng',
      _ => profile.branchRelation == 'clash'
          ? 'Đừng để những biến động bất ngờ từ ngoại cảnh kéo bạn vào phản ứng nóng vội thiếu đường lui'
          : profile.branchRelation == 'friction'
          ? 'Hạn chế sa vào những bất đồng vụn vặt làm tiêu hao năng lượng đáng lẽ dành cho mục tiêu chính'
          : 'Tránh sa đà vào việc cân nhắc lý thuyết quá cầu toàn khiến nhịp thực thi chậm hơn thời điểm chín muồi',
    };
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
    final unit = switch (period) {
      TimePeriod.week => 'tuần này',
      TimePeriod.month => 'tháng này',
      TimePeriod.quarter => 'quý này',
      _ => 'năm nay',
    };

    final convLead = switch (profile.convergence) {
      'high' =>
        'Tổng hợp đồng thuận cao giữa Bát Tự, Tử Vi, Chiêm Tinh và Chu kỳ cá nhân cho thấy mạch vận $unit đang chỉ về một hướng rất rõ ràng',
      'moderate' =>
        'Phần lớn các hệ quy chiếu trên lá số trong $unit cùng nghiêng về một trục chính, dù vẫn xen kẽ vài nhịp điều chỉnh cần sự tinh tế',
      _ =>
        'Các tầng vận trình $unit xuất hiện sự đan xen giữa lực đẩy và lực thử thách, đòi hỏi bạn đọc rõ ngữ cảnh trước khi dồn sức',
    };

    final strengthClause = switch (profile.dayMasterStrength) {
      'strong' => 'với nền tảng thân vượng đủ lực gánh vác',
      'weak' => 'khi bản mệnh cần ưu tiên dưỡng lực và có chỗ dựa vững',
      _ => 'trên nền bản mệnh cân bằng dễ điều phối nhịp độ',
    };

    final catAnchor = switch (category) {
      ReadingCategory.career => 'định vị nghề nghiệp',
      ReadingCategory.money => 'cấu trúc nguồn lực',
      ReadingCategory.love => 'sự gắn kết tình cảm',
      ReadingCategory.study => 'chiều sâu học thuật',
      ReadingCategory.friends => 'vòng tròn đồng hành',
      ReadingCategory.general => 'trục ưu tiên cuộc sống',
      ReadingCategory.other => 'bài toán trọng tâm hiện tại',
    };

    final verdict = _conclusionVerdict(mode, lean, period);

    final compassRule = switch (profile.cycleArchetype) {
      1 => 'Kim chỉ nam cho $catAnchor $unit là khởi sự gọn gàng và chọn đúng một mũi nhọn đầu tiên để mở đà.',
      2 => 'Kim chỉ nam cho $catAnchor $unit là lấy sự kiên nhẫn, lắng nghe và đồng thuận làm đòn bẩy bền bỉ.',
      3 => 'Kim chỉ nam cho $catAnchor $unit là biến sự cởi mở và sáng tạo thành giá trị cụ thể thay vì nói suông.',
      4 => 'Kim chỉ nam cho $catAnchor $unit là xây kỷ luật nền tảng thật chắc để mọi bước tiến sau này không bị lung lay.',
      5 => 'Kim chỉ nam cho $catAnchor $unit là giữ tâm thế linh hoạt, đón bước chuyển mới có chọn lọc thay vì chống lại thay đổi.',
      6 => 'Kim chỉ nam cho $catAnchor $unit là đặt chữ tín, sự chăm chút và trách nhiệm hài hòa lên vị trí trung tâm.',
      7 => 'Kim chỉ nam cho $catAnchor $unit là đi chậm lại một nhịp để thẩm định sâu, chọn chất lượng thực chất hơn hào nhoáng.',
      8 => 'Kim chỉ nam cho $catAnchor $unit là bám sát hiệu quả đo lường được và dứt khoát thu hái thành quả xứng đáng.',
      _ => 'Kim chỉ nam cho $catAnchor $unit là chủ động tinh giản điều cũ kỹ để mở khoảng trống trong lành cho chương kế tiếp.',
    };

    return '$convLead: $strengthClause, $verdict. $compassRule';
  }

  String _conclusionVerdict(
    DecisionMode mode,
    CosmicLean lean,
    TimePeriod period,
  ) {
    if (lean == CosmicLean.balanced || mode.legacy) {
      return 'lựa chọn khôn ngoan nhất là giữ thế chủ động linh hoạt, đi từng bước có kiểm chứng thay vì chốt cực đoan';
    }
    final first = lean == CosmicLean.first;
    final pacing = switch (period) {
      TimePeriod.week => 'theo đúng nhịp các ngày sáng nhất trong tuần',
      TimePeriod.month => 'qua từng chặng tuần thay vì dồn một nhịp',
      TimePeriod.quarter => 'theo lộ trình cuốn chiếu từng tháng trong quý',
      _ => 'nhờ sự kiên định giữ trục lớn xuyên suốt các mùa trong năm',
    };
    return switch (mode) {
      DecisionMode.yesNo => first
          ? 'nước cờ thuận nhất là đồng thuận có chuẩn bị và hiện thực hóa $pacing'
          : 'nước cờ an toàn nhất là khéo léo từ chối các lời mời chưa đủ chín và bảo toàn trọng tâm $pacing',
      DecisionMode.actWait => first
          ? 'nước cờ tối ưu là chủ động hành động sớm và duy trì đà triển khai $pacing'
          : 'nước cờ tối ưu là tích lũy nội lực, chuẩn bị hậu phương kỹ và chỉ mở van $pacing',
      DecisionMode.advanceRetreat => first
          ? 'thế vận ủng hộ việc chủ động tiến bước mở rộng vị thế $pacing'
          : 'thế vận đề cao bước lùi chiến thuật để tinh gọn và củng cố gốc rễ $pacing',
      DecisionMode.stayGo => first
          ? 'ở lại đào sâu và nâng chuẩn ngay trên nền tảng sẵn có là lựa chọn đắc lợi nhất $pacing'
          : 'chủ động chuẩn bị lộ trình chuyển dịch sang môi trường xứng tầm hơn là bước ngoặt đúng lúc $pacing',
      DecisionMode.keepLetGo => first
          ? 'kiên định gìn giữ và bồi đắp những giá trị cốt lõi đang nắm trong tay sẽ mang lại quả ngọt $pacing'
          : 'dứt khoát buông bớt gánh nặng cũ để giải phóng nguồn lực cho hướng mới sẽ giúp bạn nhẹ bước $pacing',
      DecisionMode.commitWithdraw => first
          ? 'xác lập cam kết minh bạch và đi tới cùng với chữ tín là chìa khóa tạo bứt phá $pacing'
          : 'khéo léo thu hẹp những ràng buộc thiếu rõ ràng sẽ bảo vệ trọn vẹn thế chủ động $pacing',
      DecisionMode.leftRight => first
          ? 'giữ tâm tĩnh tại, thu nạp góc nhìn sâu và làm chắc nội lực sẽ mang lại ưu thế bền $pacing'
          : 'mạnh dạn lên tiếng, chủ động kết nối và dẫn dắt dòng chảy là lợi thế rõ rệt $pacing',
      DecisionMode.reasonEmotion => first
          ? 'đặt lý trí tỉnh táo và dữ kiện khách quan làm chuẩn mực sẽ giúp quyết định đứng vững $pacing'
          : 'tin vào trực giác chín chắn và sự bình an nội tâm sẽ dẫn bạn tới lựa chọn tròn vẹn $pacing',
      DecisionMode.confrontAvoid => first
          ? 'đối thoại thẳng thắn trên tinh thần xây dựng sẽ mở thông điểm nghẽn bền vững $pacing'
          : 'giữ khoảng cách điềm đạm và hóa giải va chạm bằng sự mềm mỏng là thượng sách $pacing',
      DecisionMode.forwardBackward => 'điều tiết nhịp độ tỉnh táo và bám sát mục tiêu lõi $pacing',
    };
  }
}

/// 4 horizons × 7 categories × 3 leans = 84 distinct, native Vietnamese macro
/// positive actions (zero forbidden words, zero intraday phrases).
const Map<String, String> _viMacroShouldDo = <String, String>{
  // === WEEK ===
  'week:career:first': 'Xác định hai đầu việc tạo tác động lớn nhất ngay đầu tuần và chủ động chốt lịch phối hợp sớm với cộng sự.',
  'week:career:second': 'Tập trung hoàn thiện gọn gàng các phần việc đang tồn đọng trong tuần và rà soát lại quy trình trước khi nhận thêm nhiệm vụ.',
  'week:career:balanced': 'Giữ nhịp làm việc ổn định từng ngày trong tuần, tách rõ việc gấp và việc quan trọng để không bị cuốn theo lịch phát sinh.',
  'week:money:first': 'Lập bảng phân bổ nguồn lực rõ ràng cho cả tuần và ưu tiên các hạng mục mang lại giá trị sử dụng bền vững.',
  'week:money:second': 'Giữ chặt hạn mức chi tiêu tuần này, tạm gác các khoản phát sinh chưa cấp thiết để bảo toàn biên độ an toàn.',
  'week:money:balanced': 'Kiểm tra lại các khoản thu chi cố định trong tuần và chỉ mở rộng ngân sách khi mọi điều kiện đã minh bạch.',
  'week:love:first': 'Chủ động tạo một khoảng thời gian chất lượng, trò chuyện chân thành để hâm nóng sự thấu hiểu trong tuần.',
  'week:love:second': 'Giữ sự dịu dàng và cho cả hai không gian riêng vừa đủ để lắng nghe cảm xúc thật mà không tạo áp lực.',
  'week:love:balanced': 'Quan sát nhịp cảm xúc tự nhiên xuyên suốt tuần và duy trì sự quan tâm đều đặn qua những cử chỉ giản dị.',
  'week:study:first': 'Chia nhỏ giáo trình thành từng khung tập trung cố định trong tuần và thực hành ngay điều vừa tiếp thu.',
  'week:study:second': 'Dành tuần này để hệ thống lại kiến thức cốt lõi còn hổng thay vì nhồi nhét thêm nhiều chủ đề mới.',
  'week:study:balanced': 'Cân bằng giữa việc đọc mở rộng và ghi chép tóm lược để giữ độ sắc bén cho tư duy suốt tuần.',
  'week:friends:first': 'Chủ động kết nối lại với những người bạn tích cực và mở lòng chia sẻ ý tưởng trong các cuộc gặp tuần này.',
  'week:friends:second': 'Ưu tiên những cuộc trò chuyện chọn lọc sâu sắc thay vì trải rộng lịch gặp gỡ khiến bạn kiệt sức cuối tuần.',
  'week:friends:balanced': 'Lắng nghe chân thành và giữ thái độ cởi mở, ôn hòa trong mọi tương tác xã giao của tuần.',
  'week:general:first': 'Khởi động tuần mới bằng một mục tiêu rõ ràng nhất và duy trì đà hoàn thành gọn từng bước nhỏ.',
  'week:general:second': 'Điều chỉnh lại nhịp sinh hoạt tuần này cho nhẹ nhàng, dọn gọn các việc tồn để tái tạo sự minh mẫn.',
  'week:general:balanced': 'Sắp xếp lịch tuần có khoảng thở hợp lý để bạn vừa giữ tiến độ vừa kịp thích ứng với thay đổi.',
  'week:other:first': 'Chốt một bước hành động thực tế nhất cho băn khoăn hiện tại ngay trong nửa đầu tuần để kiểm chứng phản hồi.',
  'week:other:second': 'Thu thập đủ thông tin đa chiều suốt tuần này và tạm hoãn quyết định cuối cho tới khi bức tranh sáng rõ.',
  'week:other:balanced': 'Ghi rõ hai phương án song song trong tuần và lắng nghe xem hướng nào mang lại sự an tâm vững vàng hơn.',

  // === MONTH ===
  'month:career:first': 'Triển khai trọn vẹn một cột mốc chuyên môn trọng tâm trong tháng và chủ động đề xuất sáng kiến tối ưu hiệu suất.',
  'month:career:second': 'Củng cố chất lượng công việc hiện tại, hoàn thiện hồ sơ quy trình và lắng nghe phản hồi chuyên sâu suốt tháng.',
  'month:career:balanced': 'Chia tiến độ tháng thành các chặng rà soát rõ ràng để kịp thời điều chỉnh chiến thuật mà không mất nhịp.',
  'month:money:first': 'Hoạch định kế hoạch tích lũy và phân bổ nguồn lực theo đúng mục tiêu tháng, ưu tiên những kênh minh bạch và chắc chắn.',
  'month:money:second': 'Tập trung tinh gọn các khoản chi lặp lại trong tháng và củng cố quỹ dự phòng trước khi cân nhắc bước đi mới.',
  'month:money:balanced': 'Theo dõi sát dòng chảy ngân sách theo từng tuần trong tháng để giữ thế chủ động ở mọi tình huống phát sinh.',
  'month:love:first': 'Xây dựng những kế hoạch gắn kết ấm áp trong tháng, thẳng thắn bày tỏ sự trân trọng để tình cảm thêm sâu sắc.',
  'month:love:second': 'Kiên nhẫn nuôi dưỡng sự tin cậy từ những điều nhỏ bé và nhẹ nhàng tháo gỡ các kỳ vọng chưa nói thành lời.',
  'month:love:balanced': 'Giữ nhịp quan tâm bền bỉ suốt tháng, cân bằng hài hòa giữa đời sống cá nhân và sự sẻ chia cùng đối phương.',
  'month:study:first': 'Đặt một đích hoàn thành kỹ năng cụ thể cho tháng này và duy trì thói quen ôn luyện đều đặn qua từng tuần.',
  'month:study:second': 'Đào sâu vào một lĩnh vực trọng điểm duy nhất trong tháng để biến hiểu biết rời rạc thành năng lực thực thụ.',
  'month:study:balanced': 'Kết hợp học lý thuyết với áp dụng thực tế hàng tuần để đo lường tiến bộ một cách rõ ràng suốt tháng.',
  'month:friends:first': 'Mở rộng giao lưu với những cộng đồng cùng chí hướng trong tháng và sẵn sàng trao đi giá trị trước khi mong nhận lại.',
  'month:friends:second': 'Dành năng lượng vun đắp cho vòng tròn thân thiết đáng tin cậy và thiết lập ranh giới lịch sự với kết nối gây mệt mỏi.',
  'month:friends:balanced': 'Duy trì nhịp liên lạc ấm áp và giữ thái độ trung dung, khách quan trong các mối quan hệ quanh bạn.',
  'month:general:first': 'Chọn một chủ đề trọng tâm xuyên suốt tháng và dồn nguồn lực tốt nhất để tạo ra chuyển biến nhìn thấy được.',
  'month:general:second': 'Biến tháng này thành giai đoạn sắp xếp lại trật tự sống, loại bỏ những thói quen gây phân tâm và nạp lại sức bền.',
  'month:general:balanced': 'Giữ nhịp sống cân bằng giữa tiến lên và nghỉ ngơi, đánh giá lại mục tiêu vào giữa tháng để điều chỉnh êm ái.',
  'month:other:first': 'Thử nghiệm một lộ trình cụ thể cho vấn đề bạn quan tâm suốt tháng để thu về dữ kiện thực tế đáng tin cậy.',
  'month:other:second': 'Kiên nhẫn theo dõi diễn biến khách quan trong tháng, chuẩn bị sẵn phương án dự phòng trước khi ấn định hướng đi.',
  'month:other:balanced': 'Đặt băn khoăn vào bối cảnh toàn tháng thay vì chỉ nhìn từng khoảnh khắc lẻ để thấy phương án hài hòa nhất.',

  // === QUARTER ===
  'quarter:career:first': 'Khởi động một mũi nhọn nghề nghiệp mang tính đột phá cho cả quý và xây dựng mạng lưới phối hợp chặt chẽ để nhân rộng kết quả.',
  'quarter:career:second': 'Dành trọn quý này để chuẩn hóa năng lực lõi, tái cấu trúc quy trình làm việc và tạo nền móng vững trước mùa tăng tốc.',
  'quarter:career:balanced': 'Thiết lập lộ trình quý gồm hai tầng vừa duy trì ổn định công việc chính vừa thử nghiệm có kiểm soát hướng phát triển mới.',
  'quarter:money:first': 'Xây dựng cấu trúc nguồn lực có kỷ luật cho cả quý, tập trung mở rộng dòng giá trị bền vững đã qua kiểm chứng.',
  'quarter:money:second': 'Siết chặt kỷ luật quản trị rủi ro trong quý, ưu tiên thanh khoản an toàn và rà soát lại toàn bộ các cam kết nguồn lực.',
  'quarter:money:balanced': 'Phân tầng ngân sách quý rõ ràng giữa phần an toàn cốt lõi và phần linh hoạt để thích ứng tốt với biến động mùa.',
  'quarter:love:first': 'Nuôi dưỡng sự gắn bó bằng những cam kết thực chất và cùng nhau chia sẻ tầm nhìn chung cho chặng đường sắp tới.',
  'quarter:love:second': 'Tạo không gian trò chuyện cởi mở, chữa lành những hiểu lầm cũ và để tình cảm lớn lên tự nhiên theo nhịp chín chắn.',
  'quarter:love:balanced': 'Giữ sự ổn định cảm xúc xuyên suốt mùa chuyển giao, tôn trọng nhịp riêng của mỗi người trong sự đồng hành bền lâu.',
  'quarter:study:first': 'Hoàn thành một chặng đào tạo hoặc dự án nghiên cứu bài bản trong quý để nâng hẳn trình độ chuyên môn lên nấc mới.',
  'quarter:study:second': 'Xây dựng thói quen tự học kỷ luật, đào sâu tài liệu nền tảng và tìm người hướng dẫn tin cậy để chỉnh sửa kịp thời.',
  'quarter:study:balanced': 'Phân bổ thời gian quý hài hòa giữa tích lũy kiến thức mới và thực hành tổng hợp để kiến thức ngấm sâu bền vững.',
  'quarter:friends:first': 'Gây dựng những liên kết đồng hành chất lượng cao trong quý thông qua sự tin cậy, sòng phẳng và cùng hướng mục tiêu chung.',
  'quarter:friends:second': 'Thanh lọc nhẹ nhàng các kết nối xã giao bề nổi để tập trung chăm sóc những tình bạn thực sự nâng đỡ tinh thần.',
  'quarter:friends:balanced': 'Giữ thái độ cởi mở nhưng chừng mực, xây dựng cầu nối hợp tác dựa trên sự tôn trọng ranh giới đôi bên.',
  'quarter:general:first': 'Định hình một bước chuyển giai đoạn rõ nét cho cả quý, tập trung tối đa vào ba cột mốc quan trọng nhất thay vì làm dàn trải.',
  'quarter:general:second': 'Coi quý này là mùa dưỡng lực và tái thiết nền tảng, dọn sạch những vướng bận cũ để sẵn sàng bứt phá ở quý kế tiếp.',
  'quarter:general:balanced': 'Điều phối năng lượng theo đúng nhịp chuyển mùa của quý, giữ sự dẻo dai cả thể chất lẫn tinh thần cho đường dài.',
  'quarter:other:first': 'Đặt mục tiêu giải quyết dứt điểm băn khoăn này theo lộ trình từng tháng trong quý để tạo bước ngoặt rõ ràng.',
  'quarter:other:second': 'Tách vấn đề thành từng lớp nhỏ để quan sát thấu đáo qua quý này, ưu tiên sự chín chắn hơn là kết quả chớp nhoáng.',
  'quarter:other:balanced': 'Giữ tầm nhìn rộng suốt cả quý và kiểm chứng từng giả định một cách bình tĩnh trước khi đưa ra quyết định lớn.',

  // === YEAR ===
  'year:career:first': 'Định vị rõ trục phát triển sự nghiệp mũi nhọn của cả năm và kiên định dồn lực cho những dự án tạo uy tín dài hạn.',
  'year:career:second': 'Lấy năm nay làm cột mốc rèn sâu chuyên môn lõi, gia cố vị thế và chuẩn bị đầy đủ nguồn lực cho bước nhảy vọt bền vững.',
  'year:career:balanced': 'Xây chiến lược nghề nghiệp hai chân vững chắc suốt năm, vừa giữ chặt giá trị cốt lõi vừa mở cửa đón cơ hội chất lượng.',
  'year:money:first': 'Hoạch định kiến trúc nguồn lực dài hạn cho cả năm theo nguyên tắc tăng trưởng đều đặn, minh bạch và có biên độ bảo vệ rõ ràng.',
  'year:money:second': 'Đặt sự bền vững và an toàn cấu trúc lên hàng đầu suốt năm, tích lũy đều đặn và chọn lọc thật khắt khe trước mỗi quyết định lớn.',
  'year:money:balanced': 'Cân đối hài hòa giữa tích lũy dài hạn và bồi đắp năng lực bản thân để nguồn lực tăng trưởng chắc chắn.',
  'year:love:first': 'Vun đắp đời sống tình cảm bằng sự chân thành nhất quán và cùng nhau xây dựng nền tảng đồng hành vững chãi qua từng mùa.',
  'year:love:second': 'Dành năm nay để hiểu sâu hơn nhu cầu thật của trái tim, chữa lành những khuôn mẫu cũ và nuôi dưỡng sự bình an từ bên trong.',
  'year:love:balanced': 'Duy trì nhịp sẻ chia bền bỉ và bao dung suốt năm, để sự gắn kết phát triển sâu sắc trên nền tảng tôn trọng lẫn nhau.',
  'year:study:first': 'Chọn một năng lực trụ cột mang tính thay đổi cuộc chơi cho cả năm và theo đuổi lộ trình rèn luyện có chiều sâu đến cùng.',
  'year:study:second': 'Tập trung củng cố hệ thống tư duy nền tảng, đọc sâu và thực hành kiên trì để xây kho tri thức vững vàng qua năm tháng.',
  'year:study:balanced': 'Kết hợp học tập có hệ thống với trải nghiệm thực tế đa dạng suốt năm nhằm mở rộng cả chiều sâu lẫn tầm nhìn.',
  'year:friends:first': 'Xây dựng vòng tròn đồng hành tinh hoa gồm những người cùng hệ giá trị, sẵn sàng hỗ trợ và thúc đẩy nhau tiến xa suốt năm.',
  'year:friends:second': 'Trân trọng chiều sâu hơn số lượng trong các mối giao hảo, giữ vững ranh giới lành mạnh và bảo vệ sự bình yên tinh thần.',
  'year:friends:balanced': 'Nuôi dưỡng các kết nối bền lâu bằng chữ tín và sự chân thành, mở lòng đón thêm những người bạn đồng điệu mới.',
  'year:general:first': 'Xác lập một trục chủ đề lớn xuyên suốt năm và tổ chức mọi ưu tiên xoay quanh mục tiêu tạo giá trị bền vững nhất.',
  'year:general:second': 'Xem năm nay là chặng đường bồi đắp nội lực, tái thiết trật tự cuộc sống và sàng lọc kỹ những gì đáng mang theo về sau.',
  'year:general:balanced': 'Giữ nhịp tiến đều đặn qua từng quý của năm, lắng nghe tín hiệu thực tế để cân chỉnh hướng đi mềm mại mà vững vàng.',
  'year:other:first': 'Biến trăn trở lớn này thành một hành trình chuyển hóa có kế hoạch rõ ràng qua từng chặng của năm.',
  'year:other:second': 'Cho vấn đề này đủ thời gian và không gian để chín muồi qua các mùa trong năm thay vì ép bản thân chốt sớm khi chưa trọn vẹn.',
  'year:other:balanced': 'Nhìn nhận câu chuyện trên tầm nhìn dài hạn của cả năm để chọn phương án giữ được sự thanh thản lâu bền nhất.',
};

/// 4 horizons × 7 categories × 3 leans = 84 distinct, native Vietnamese macro
/// pitfalls (zero forbidden words, zero intraday phrases).
const Map<String, String> _viMacroAvoid = <String, String>{
  // === WEEK ===
  'week:career:first': 'Ôm thêm quá nhiều đầu việc phụ ngoài kế hoạch tuần làm phân tán sức tập trung vào mục tiêu chính.',
  'week:career:second': 'Vội vàng cam kết tiến độ quá sát khi các khâu phối hợp trong tuần chưa thực sự thông suốt.',
  'week:career:balanced': 'Thay đổi thứ tự ưu tiên liên tục giữa tuần khiến công việc dang dở ở nhiều đầu mối.',
  'week:money:first': 'Chi tiêu vượt kế hoạch tuần vì tâm lý phấn khởi nhất thời mà bỏ qua nguyên tắc dự trù.',
  'week:money:second': 'Quyết định xuất ngân sách lớn một cách vội vã trong tuần khi chưa kiểm chứng kỹ thông tin.',
  'week:money:balanced': 'Bỏ quên việc ghi nhận các khoản chi lặt vặt khiến cân đối nguồn lực cuối tuần bị lệch nhịp.',
  'week:love:first': 'Áp đặt kỳ vọng quá nhanh khiến nhịp cảm xúc tự nhiên trong tuần trở nên gượng gạo.',
  'week:love:second': 'Giữ im lặng căng thẳng hoặc suy diễn quá đà về những chi tiết nhỏ nhặt trong tuần.',
  'week:love:balanced': 'Để áp lực công việc lấn át hoàn toàn sự hiện diện ấm áp dành cho người thân thương.',
  'week:study:first': 'Học dàn trải quá nhiều nguồn tài liệu cùng lúc trong tuần dẫn tới quá tải và khó ghi nhớ sâu.',
  'week:study:second': 'Trì hoãn lịch ôn tập rồi dồn khối lượng lớn vào một buổi khiến tâm trí mệt mỏi.',
  'week:study:balanced': 'Chỉ đọc lướt bề mặt mà thiếu bước tự tổng kết lại kiến thức cốt lõi cuối tuần.',
  'week:friends:first': 'Hứa hẹn tham gia quá nhiều cuộc hẹn trong tuần vượt quá quỹ thời gian và năng lượng của bạn.',
  'week:friends:second': 'Cuốn vào những câu chuyện thị phi hoặc so sánh không cần thiết làm hao tổn sự bình tâm.',
  'week:friends:balanced': 'Ngại nêu rõ giới hạn cá nhân khiến bản thân rơi vào thế bị động trong giao tiếp tuần này.',
  'week:general:first': 'Đốt cháy giai đoạn vì nóng lòng thấy kết quả ngay trong vài ngày đầu tuần.',
  'week:general:second': 'Tự tạo áp lực cầu toàn quá mức khi nhịp năng lượng tuần đang cần sự thư thả vừa phải.',
  'week:general:balanced': 'Để những xao nhãng vụn vặt cắt vụn lịch trình và làm mất cảm giác chủ động cả tuần.',
  'week:other:first': 'Vội vàng chốt hạ hướng đi ngay khi mới chỉ nghe thông tin từ một phía trong tuần.',
  'week:other:second': 'Quẩn quanh lo âu mà không viết ra các phương án cụ thể để nhìn nhận khách quan hơn.',
  'week:other:balanced': 'Để ý kiến trái chiều bên ngoài làm lung lay tiêu chí cốt lõi bạn đã đặt ra.',

  // === MONTH ===
  'month:career:first': 'Chủ quan trước đà thuận của tháng mà bỏ lơi khâu kiểm tra chất lượng và phối hợp đội ngũ.',
  'month:career:second': 'Bứt phá vội vàng bằng những bước đi thiếu nền tảng chỉ vì sốt ruột trước tốc độ của người khác.',
  'month:career:balanced': 'Để các việc phát sinh nhỏ lẻ chiếm hết quỹ thời gian tháng mà không có cột mốc hoàn thành rõ ràng.',
  'month:money:first': 'Nới lỏng kỷ luật ngân sách tháng hoặc chạy theo xu hướng hào nhoáng thiếu giá trị bền vững.',
  'month:money:second': 'Bị cuốn vào những lời mời chào hấp dẫn bề ngoài mà chưa thẩm định kỹ độ an toàn dài hạn.',
  'month:money:balanced': 'Trì hoãn việc rà soát nguồn lực đến tận cuối tháng mới xử lý các khoản chênh lệch.',
  'month:love:first': 'Để sự bận rộn cuốn đi mà quên nuôi dưỡng những khoảnh khắc lắng nghe chân thành trong tháng.',
  'month:love:second': 'Đem những bực dọc dồn nén từ ngoài xã hội trút lên sự gắn kết thân thiết của mình.',
  'month:love:balanced': 'Nửa vời trong thái độ bày tỏ khiến đối phương khó nắm bắt được mong muốn thật sự của bạn.',
  'month:study:first': 'Đặt mục tiêu học tập tháng quá ôm đồm dẫn đến bỏ dở giữa chừng khi lịch trình bận rộn.',
  'month:study:second': 'Nản chí sớm khi gặp phần kiến thức khó thay vì kiên nhẫn chia nhỏ để tháo gỡ dần.',
  'month:study:balanced': 'Học theo cảm hứng thất thường làm đứt quãng mạch tích lũy kiến thức trong tháng.',
  'month:friends:first': 'Tin tưởng quá nhanh vào những lời hứa xã giao chưa qua kiểm chứng thực tế.',
  'month:friends:second': 'Khép mình quá mức hoặc giữ thành kiến cũ làm mất đi những cơ hội kết nối thiện lành.',
  'month:friends:balanced': 'Cố gắng làm hài lòng tất cả mọi người trong tháng khiến bản thân đánh mất sự thoải mái tự nhiên.',
  'month:general:first': 'Phân tán sức lực vào quá nhiều dự định mới cùng lúc làm loãng kết quả trọng tâm của tháng.',
  'month:general:second': 'Nhìn một giai đoạn lắng nhịp như bước lùi thay vì cơ hội quý để chỉnh trang lại nội lực.',
  'month:general:balanced': 'Bỏ qua việc tự nhìn lại giữa tháng khiến những lệch nhịp nhỏ tích tụ thành mệt mỏi.',
  'month:other:first': 'Hành động theo sự hưng phấn nhất thời mà bỏ qua các bước chuẩn bị hậu cần thiết yếu.',
  'month:other:second': 'Chần chừ kéo dài quá mức khiến bạn đánh mất cảm giác chủ động trước tình huống của mình.',
  'month:other:balanced': 'Tìm kiếm sự đảm bảo tuyệt đối từ bên ngoài thay vì tự định hình tiêu chuẩn rõ ràng.',

  // === QUARTER ===
  'quarter:career:first': 'Mở rộng quá nhiều mặt trận sự nghiệp trong cùng một quý khi nguồn lực cốt lõi chưa kịp theo sát.',
  'quarter:career:second': 'Nóng vội thay đổi cấu trúc công việc lớn khi chưa chuẩn bị đầy đủ phương án chuyển tiếp an toàn.',
  'quarter:career:balanced': 'Duy trì những quy trình kém hiệu quả suốt cả quý chỉ vì ngại đối diện với bước tinh chỉnh cần thiết.',
  'quarter:money:first': 'Đánh đổi sự ổn định dài hạn của nguồn lực lấy những bước tăng trưởng thiếu nền tảng vững chắc.',
  'quarter:money:second': 'Ràng buộc nguồn lực vào các cam kết thiếu minh bạch hoặc vượt quá biên độ chịu đựng của quý.',
  'quarter:money:balanced': 'Thiếu kế hoạch dự phòng cho các biến động theo mùa khiến ngân sách quý rơi vào thế bị động.',
  'quarter:love:first': 'Xem nhẹ những tín hiệu nhỏ về cảm xúc khiến khoảng cách âm thầm lớn dần qua từng tháng trong quý.',
  'quarter:love:second': 'Phản ứng cứng nhắc hoặc phòng vệ quá mức khi cả hai đang cần sự bao dung để hiểu nhau hơn.',
  'quarter:love:balanced': 'Để sự quen thuộc làm nhạt đi ý thức chăm chút cho đời sống tinh thần chung suốt quý.',
  'quarter:study:first': 'Chạy theo số lượng chứng chỉ hay đầu sách trong quý mà bỏ quên khả năng vận dụng thực chất.',
  'quarter:study:second': 'Tự cô lập khi gặp vướng mắc chuyên môn thay vì chủ động hỏi ý kiến người giàu kinh nghiệm.',
  'quarter:study:balanced': 'Đổi chủ đề học tập liên tục giữa quý khiến công sức tích lũy không kịp tạo thành chiều sâu.',
  'quarter:friends:first': 'Xây dựng kỳ vọng quá cao vào các mối hợp tác mới khi chưa đủ thời gian thử thách chữ tín.',
  'quarter:friends:second': 'Duy trì những vòng kết nối tiêu hao năng lượng suốt cả quý chỉ vì tâm lý nể nang.',
  'quarter:friends:balanced': 'Thiếu sự chủ động giữ liên lạc khiến những mối quan hệ quý giá dần nguội lạnh theo thời gian.',
  'quarter:general:first': 'Đẩy nhịp sống lên quá căng liên tục suốt quý mà không chừa khoảng nghỉ phục hồi sức bền.',
  'quarter:general:second': 'Bi quan trước tốc độ chuyển biến chậm mà từ bỏ những nền tảng tốt đẹp đang hình thành.',
  'quarter:general:balanced': 'Thiếu một trục ưu tiên rõ ràng khiến ba tháng trôi qua bận rộn nhưng khó đọng lại thành tựu rõ nét.',
  'quarter:other:first': 'Bỏ qua các dấu hiệu cảnh báo sớm vì quá tin vào kịch bản thuận lợi ban đầu.',
  'quarter:other:second': 'Để nỗi lo mơ hồ kéo dài xuyên suốt quý mà không tách bạch phần kiểm soát được và phần cần buông.',
  'quarter:other:balanced': 'Chờ đợi hoàn cảnh bên ngoài tự thay đổi mà không chủ động điều chỉnh cách tiếp cận của mình.',

  // === YEAR ===
  'year:career:first': 'Tự mãn với những bước tiến đầu năm mà bỏ quên chiến lược nâng cấp năng lực cho chặng đường dài.',
  'year:career:second': 'Hấp tấp rẽ hướng sự nghiệp trong cảm xúc bức bối nhất thời khi chưa xây đủ bệ phóng dự phòng.',
  'year:career:balanced': 'Ôm giữ quá nhiều vai trò phân tán suốt năm làm mờ đi thế mạnh chuyên môn sắc bén nhất của bạn.',
  'year:money:first': 'Chạy theo nhịp mở rộng nóng vội vượt quá khả năng kiểm soát bền vững của cấu trúc nguồn lực.',
  'year:money:second': 'Đặt toàn bộ nguồn lực vào một lựa chọn thiếu kiểm chứng hoặc lơ là kỷ luật tích lũy dài hạn.',
  'year:money:balanced': 'Thiếu rà soát định kỳ theo từng quý khiến kế hoạch nguồn lực năm bị trượt khỏi quỹ đạo ban đầu.',
  'year:love:first': 'Chủ quan cho rằng sự gắn bó bền lâu sẽ tự duy trì mà không cần kiên nhẫn lắng nghe và làm mới qua từng chặng.',
  'year:love:second': 'Mang theo những tổn thương hoặc định kiến từ quá khứ làm rào cản cho sự cởi mở chân thành trong năm.',
  'year:love:balanced': 'Tránh né những cuộc trò chuyện sâu về giá trị sống chung khiến khác biệt nhỏ kéo dài suốt cả năm.',
  'year:study:first': 'Đặt kế hoạch học hỏi năm quá dàn trải khiến năng lượng bị chia nhỏ và khó đạt độ tinh thông thực sự.',
  'year:study:second': 'Đánh giá thấp sức mạnh của sự tích lũy bền bỉ đều đặn mà chỉ chờ đợi cảm hứng bất chợt.',
  'year:study:balanced': 'Học nhiều nhưng ngại bước ra thực hành kiểm chứng khiến tri thức dừng lại ở mức lý thuyết.',
  'year:friends:first': 'Mở rộng giao tiếp ồ ạt mà thiếu sự chọn lọc giá trị cốt lõi dẫn tới những hiểu lầm không đáng có.',
  'year:friends:second': 'Cố níu kéo những mối liên kết đã lệch hẳn nhịp sống khiến tinh thần nặng nề xuyên suốt năm.',
  'year:friends:balanced': 'Để sự bận rộn dài ngày làm gián đoạn việc chăm sóc những tình bạn tri kỷ đáng trân trọng.',
  'year:general:first': 'Dồn sức quá mức vào mục tiêu ngắn hạn mà đánh mất sự cân bằng thể chất và bình an lâu dài.',
  'year:general:second': 'Sốt ruột so sánh chặng đường của mình với tốc độ của người khác trong một năm cần xây rễ sâu.',
  'year:general:balanced': 'Trôi theo quán tính thói quen cũ mà không định kỳ dừng lại rà soát hướng đi lớn của cả năm.',
  'year:other:first': 'Quyết định những bước ngoặt dài hạn dựa trên áp lực bên ngoài thay vì sự chín muồi từ bên trong.',
  'year:other:second': 'Đóng khung bản thân trong nỗi sợ sai lầm khiến những cơ hội chuyển hóa quý giá của năm trôi qua.',
  'year:other:balanced': 'Để câu chuyện chưa ngã ngũ tiêu tốn tâm trí triền miên mà không đặt mốc đánh giá rõ ràng.',
};
