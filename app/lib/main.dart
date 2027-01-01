import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'giao_dien/canh.dart';
import 'giao_dien/man_phu.dart';

const thongTinGame = ThongTinGame(
  id: 'chu-chim-vo-canh',
  ten: 'Chú Chim Vỗ Cánh',
  moTa: 'Điều khiển chú chim sáo bay qua vách đá Núi Cấm, nhặt trái thốt nốt - sáu chặng từ Chân núi tới Vồ Bồ Hong.',
  phienBan: '1.2.1',
  logo: 'assets/logo.png',
  mauNhan: Color(0xFF2E6E8E),
  trangWeb: 'game.tsumind.com/chu-chim-vo-canh/',
  cachChoi: [
    ('Chạm để vỗ cánh', 'Chạm bất kỳ đâu trên màn hình, chim sáo vỗ cánh bay lên. Thả tay thì chim rơi dần - giữ nhịp đều để bay qua khe vách đá.', Icons.touch_app_rounded),
    ('Vách đá và trái thốt nốt', 'Mỗi vách đá vượt qua được 1 điểm. Trái thốt nốt giữa hai vách được thêm 2 điểm. Chạm vách hoặc mặt ruộng là kết thúc.', Icons.landscape_rounded),
    ('Sáu chặng Núi Cấm', 'Càng bay xa càng nhanh, khe càng hẹp: Chân núi, Hồ Thủy Liêm, Rừng thốt nốt, Vách đá, Mây mù, Vồ Bồ Hong. Chặng nào đã bay tới thì vào Bay tập để luyện riêng.', Icons.flag_rounded),
  ],
);

Future<void> main() => chayGame(thongTin: thongTinGame, manDau: (_) {
  unawaited(VeTheGioi.napDa());
  return const ManChinh();
});
