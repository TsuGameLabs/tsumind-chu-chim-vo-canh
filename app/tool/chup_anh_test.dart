// Ảnh chụp app cho trang giới thiệu (Phase G2) - KHÔNG phải test CI (nằm ngoài test/).
import 'package:chu_chim_vo_canh/giao_dien/man_choi.dart';
import 'package:chu_chim_vo_canh/giao_dien/man_phu.dart';
import 'package:chu_chim_vo_canh/giao_dien/tuy_chon.dart';
import 'package:chu_chim_vo_canh/loi/the_gioi.dart';
import 'package:chu_chim_vo_canh/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'phong_chup.dart';

void main() {
  setUpAll(napPhong);

  NoiLuuBoNho noi(String canh) {
    final n = NoiLuuBoNho();
    CaiDat(n, thongTinGame.id).daXemHuongDan = true;
    TuyChon.cua(n).canhSac = canh;
    return n;
  }

  void manHinh(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.625;
    addTearDown(t.view.reset);
  }

  testWidgets('1-man-chinh', (t) async {
    manHinh(t);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi('ngay'), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    await choAnh(t);
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/1-man-chinh.png'));
  });

  // Bay thật qua vài vách: một thế giới "gương" cùng hạt giống chạy song song để quyết định lúc chạm.
  Future<void> bay(WidgetTester t, String canh, String ten, double giay) async {
    manHinh(t);
    const hat = 3;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noi(canh), manDau: (_) => const ManChoi(hatGiong: hat)));
    await t.pump(); // khung đầu: dt = 0
    final g = TheGioi(rong: 320, hatGiong: hat);
    const f = Duration(microseconds: 16667);
    await t.tapAt(const Offset(200, 600));
    g.vo();
    for (var i = 0; i < giay * 60 && g.trangThai != TrangThai.roi; i++) {
      final truoc = g.vach.where((v) => v.x + VachDa.rong >= g.chimX - TheGioi.banKinhChim).firstOrNull;
      final dich = truoc == null ? TheGioi.cao / 2 : truoc.caoTren + truoc.khe * 0.62;
      if (g.chimY > dich && g.vanToc > -1) {
        await t.tapAt(const Offset(200, 600));
        g.vo();
      }
      await t.pump(f);
      g.tien(f.inMicroseconds / 1e6);
    }
    await expectLater(find.byType(UngDungGame), matchesGoldenFile('anh/$ten.png'));
  }

  testWidgets('2-dang-bay', (t) => bay(t, 'ngay', '2-dang-bay', 14));
  testWidgets('3-hoang-hon', (t) => bay(t, 'hoang-hon', '3-hoang-hon', 9));
  testWidgets('4-ban-dem', (t) => bay(t, 'dem', '4-ban-dem', 11));
}
