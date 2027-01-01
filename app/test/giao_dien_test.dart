import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:chu_chim_vo_canh/loi/the_gioi.dart';
import 'package:chu_chim_vo_canh/giao_dien/canh.dart';
import 'package:chu_chim_vo_canh/giao_dien/chim.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chu_chim_vo_canh/giao_dien/man_choi.dart';
import 'package:chu_chim_vo_canh/giao_dien/man_phu.dart';
import 'package:chu_chim_vo_canh/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

NoiLuuBoNho noiDaXemHuongDan() {
  final n = NoiLuuBoNho();
  CaiDat(n, thongTinGame.id).daXemHuongDan = true;
  return n;
}

void main() {
  testWidgets('màn chính: tên game, nút bay, nút phụ', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(find.text('Chú Chim\nVỗ Cánh'), findsOneWidget);
    expect(find.text('Bay ngay'), findsOneWidget);
    expect(find.text('Cảnh sắc'), findsOneWidget);
    expect(find.text('Kỷ lục'), findsOneWidget);
  });

  testWidgets('cảnh sắc: 4 lựa chọn, chọn được Ban đêm', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManCanhSac()));
    await t.pumpAndSettle();
    for (final nhan in [RegExp('^Theo giờ'), 'Ban ngày', 'Hoàng hôn', 'Ban đêm']) {
      expect(find.bySemanticsLabel(nhan), findsOneWidget);
    }
    await t.tap(find.text('Ban đêm'));
    await t.pump();
    expect(t.getSemantics(find.bySemanticsLabel('Ban đêm')), isSemantics(label: 'Ban đêm', isSelected: true, isButton: true, hasTapAction: true));
  });

  testWidgets('màn bay không tràn ở cỡ chữ 2,0 trên màn nhỏ và màn ngang', (t) async {
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 2;
    for (final co in const [Size(320, 568), Size(375, 667), Size(1280, 800)]) {
      t.view.physicalSize = co;
      await t.pumpWidget(UngDungGame(key: UniqueKey(), thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChoi(hatGiong: 1)));
      await t.pump();
      await t.tapAt(Offset(co.width / 2, co.height / 2));
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(t.takeException(), isNull);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    }
  });

  testWidgets('bay: chờ chạm, không chạm nữa thì rơi, hiện kết quả; 0 điểm thì không báo kỷ lục', (t) async {
    final n = noiDaXemHuongDan();
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChoi(hatGiong: 1)));
    await t.pump();
    expect(find.text('Chạm để bay'), findsOneWidget);
    await t.tapAt(const Offset(200, 400));
    await t.pump();
    expect(find.text('Chạm để bay'), findsNothing);
    for (var i = 0; i < 300; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pumpAndSettle();
    expect(find.text('Chim sáo đã va vách đá!'), findsOneWidget);
    expect(find.text('Kỷ lục mới!'), findsNothing);
    expect(SoKyLuc(n, thongTinGame.id).tot(0), isNull);
  });

  // Cổng ADR-0002 mục 3.3: 4,7 inch, máy tính bảng dọc/ngang, cỡ chữ hệ thống 1,3 và 2,0, Sáng/Tối.
  for (final (ten, co) in const [('4,7 inch', Size(375, 667)), ('nhỏ 320', Size(320, 568)), ('dài', Size(412, 915)), ('bảng dọc', Size(800, 1280)), ('bảng ngang', Size(1280, 800))]) {
    for (final chu in const [1.0, 1.3, 2.0]) {
      testWidgets('không tràn: $ten, chữ $chu', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = co;
        t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
        t.platformDispatcher.textScaleFactorTestValue = chu;
        t.platformDispatcher.platformBrightnessTestValue = chu == 1.3 ? Brightness.dark : Brightness.light;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        final n = noiDaXemHuongDan();
        await SoKyLuc(n, thongTinGame.id).ghi(0, KetQuaLuot(diem: 1234, sao: 2, giay: 65, luot: 7, ngay: DateTime(2026)));
        for (final man in <Widget>[const ManChinh(), const ManCanhSac(), const ManKyLuc()]) {
          await t.pumpWidget(UngDungGame(key: UniqueKey(), thongTin: thongTinGame, noi: n, manDau: (_) => man));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '${man.runtimeType}');
          // Màn 320 dp nhỏ hơn mức hỗ trợ (4,7 inch): chỉ cần không tràn.
          if (co.width >= 360) await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        }
      });
    }
  }

  testWidgets('tiếp tục sau tạm dừng: đếm 3-2-1, trong lúc đếm chim đứng yên', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChoi(hatGiong: 1)));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isFalse, reason: 'chưa bay thì không hoãn khoá cập nhật');
    await t.tapAt(const Offset(200, 400));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.widget<GiuVan>(find.byType(GiuVan)).ban, isTrue, reason: 'đang bay');
    await t.tap(find.byTooltip('Tạm dừng'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('Tiếp tục'));
    await t.pump(const Duration(milliseconds: 300));
    TheGioi tg() => (t.widget<CustomPaint>(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is VeTheGioi)).painter! as VeTheGioi).tg;
    expect(find.text('3'), findsOneWidget);
    final y = tg().chimY;
    await t.pump(const Duration(milliseconds: 650));
    expect(find.text('2'), findsOneWidget);
    expect(tg().chimY, y);
    await t.pump(const Duration(milliseconds: 650));
    await t.pump(const Duration(milliseconds: 650));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(tg().chimY, lessThan(y), reason: 'bay tiếp bằng một nhịp vỗ lên');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('màn khoá cập nhật sắp hiện giữa lúc bay: điểm đang có được ghi một lần; bay tập thì không', (t) async {
    TheGioi tg() => (t.widget<CustomPaint>(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is VeTheGioi)).painter! as VeTheGioi).tg;
    for (final tap in [false, true]) {
      final n = noiDaXemHuongDan();
      await t.pumpWidget(UngDungGame(key: UniqueKey(), thongTin: thongTinGame, noi: n, manDau: (_) => ManChoi(hatGiong: 1, changDau: tap ? 1 : 0)));
      await t.pump(const Duration(milliseconds: 500));
      await t.tapAt(const Offset(200, 400));
      await t.pump(const Duration(milliseconds: 50));
      tg().trai = 2;
      final ghi = t.widget<GiuVan>(find.byType(GiuVan)).ghi!;
      await ghi();
      await ghi();
      expect(SoKyLuc(n, thongTinGame.id).top(0).length, tap ? 0 : 1);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('bay tập: chỉ mở chặng đã tới, không ghi kỷ lục', (t) async {
    final n = noiDaXemHuongDan();
    await SoKyLuc(n, thongTinGame.id).ghi(0, KetQuaLuot(diem: 9, sao: 1, giay: 20, luot: 9, ngay: DateTime(2026)));
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManBayTap()));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.play_arrow_rounded), findsNWidgets(3));
    await t.tap(find.textContaining('Rừng thốt nốt'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Bay tập · Rừng thốt nốt'), findsOneWidget);
    await t.tapAt(const Offset(200, 400));
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('không tính khi bay tập'), findsOneWidget);
    expect(SoKyLuc(n, thongTinGame.id).top(0).length, 1);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('giảm chuyển động: màn chính hiện đủ ngay, không chờ hoạt ảnh', (t) async {
    final n = noiDaXemHuongDan();
    CaiDat(n, thongTinGame.id).giamChuyenDong = true;
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: n, manDau: (_) => const ManChinh()));
    await t.pump();
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('màn 384x592: nút chơi thấy ngay, không phải cuộn', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(384, 592);
    t.view.padding = const FakeViewPadding(top: 24);
    addTearDown(t.view.reset);
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManChinh()));
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Kỷ lục')).bottom, lessThanOrEqualTo(592));
  });

  test('chim sáo: mỗi pha vỗ cánh ra một dáng khác, vẽ gọn trong khung quanh tâm va chạm', () async {
    Future<Uint8List> ve(double pha) async {
      final g = ui.PictureRecorder();
      final c = Canvas(g)..translate(40, 40);
      veChimSao(c, pha: pha);
      final a = await g.endRecording().toImage(80, 80);
      return (await a.toByteData())!.buffer.asUint8List();
    }

    final len = await ve(0), xuong = await ve(3.4), gap = await ve(5);
    expect(len, isNot(orderedEquals(xuong)));
    expect(xuong, isNot(orderedEquals(gap)));
    for (final b in [len, xuong, gap]) {
      // Tâm va chạm nằm trên thân chim; bốn mép khung trống (không bị cắt).
      expect(b[(40 * 80 + 40) * 4 + 3], 255);
      for (var i = 0; i < 80; i++) {
        expect(b[i * 4 + 3] + b[(79 * 80 + i) * 4 + 3] + b[i * 80 * 4 + 3] + b[(i * 80 + 79) * 4 + 3], 0);
      }
    }
  });
}
