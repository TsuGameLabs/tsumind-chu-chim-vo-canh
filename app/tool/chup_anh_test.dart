// Ảnh chụp app cho trang giới thiệu (Phase G2) - KHÔNG phải test CI (nằm ngoài test/).
import 'package:chu_chim_vo_canh/giao_dien/canh.dart';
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

  // Kết cấu đá giải mã ngoài đồng hồ giả của bài thử.
  setUp(() => TestWidgetsFlutterBinding.instance.runAsync(VeTheGioi.napDa));

  NoiLuuBoNho noi([String canh = 'ngay']) {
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
    await chup(t, 'anh/1-man-chinh.png');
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
    await chup(t, 'anh/$ten.png');
  }

  testWidgets('2-dang-bay', (t) => bay(t, 'ngay', '2-dang-bay', 14));
  testWidgets('3-hoang-hon', (t) => bay(t, 'hoang-hon', '3-hoang-hon', 9));
  testWidgets('4-ban-dem', (t) => bay(t, 'dem', '4-ban-dem', 11));

  // Ảnh rà soát (không đưa lên trang): Tối, cỡ chữ lớn, màn nhỏ, máy tính bảng ngang.
  Future<void> raSoat(WidgetTester t, String ten, Widget man, {bool toi = false, Size co = const Size(1080, 2340), double dpr = 2.625, double chu = 1}) async {
    t.view.physicalSize = co;
    t.view.devicePixelRatio = dpr;
    t.view.padding = FakeViewPadding(top: 24 * dpr, bottom: 24 * dpr);
    t.platformDispatcher.textScaleFactorTestValue = chu;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    final n = noi();
    CaiDat(n, thongTinGame.id).cheDoSang = toi ? CheDoSang.toi : CheDoSang.sang;
    for (var i = 0; i < 3; i++) {
      await SoKyLuc(n, thongTinGame.id).ghi(i, KetQuaLuot(diem: 320 - i * 40, sao: 3 - i, giay: 65, luot: 9, ngay: DateTime(2026, 12, 27)));
    }
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => man));
    await t.pumpAndSettle();
    await choAnh(t);
    await chup(t, 'anh/ra-soat/$ten.png');
  }

  testWidgets('rs chinh-chu-2', (t) => raSoat(t, 'chinh-chu-2', const ManChinh(), co: const Size(750, 1334), dpr: 2, chu: 2));
  testWidgets('rs chinh-ngang', (t) => raSoat(t, 'chinh-ngang', const ManChinh(), co: const Size(1280, 800), dpr: 1));
  testWidgets('rs canh-sac', (t) => raSoat(t, 'canh-sac', const ManCanhSac()));
  testWidgets('rs ky-luc', (t) => raSoat(t, 'ky-luc', const ManKyLuc(), toi: true));
  testWidgets('rs bay-tap', (t) => raSoat(t, 'bay-tap', const ManBayTap()));
}

/// Chụp có bóng đổ thật (flutter test mặc định vẽ bóng thành khối đen).
Future<void> chup(WidgetTester t, String tep) async {
  debugDisableShadows = false;
  void veLai(RenderObject o) {
    o.markNeedsPaint();
    o.visitChildren(veLai);
  }

  veLai(t.binding.renderViews.first);
  await t.pump();
  await expectLater(find.byType(UngDungGame), matchesGoldenFile(tep));
  debugDisableShadows = true;
}
