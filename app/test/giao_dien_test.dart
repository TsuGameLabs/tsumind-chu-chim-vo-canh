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
    expect(find.text('Chú Chim Vỗ Cánh'), findsOneWidget);
    expect(find.text('Bay ngay'), findsOneWidget);
    expect(find.text('Cảnh sắc'), findsOneWidget);
    expect(find.text('Kỷ lục'), findsOneWidget);
  });

  testWidgets('cảnh sắc: 4 lựa chọn, chọn được Ban đêm', (t) async {
    await t.pumpWidget(UngDungGame(thongTin: thongTinGame, noi: noiDaXemHuongDan(), manDau: (_) => const ManCanhSac()));
    await t.pumpAndSettle();
    expect(find.byType(RadioListTile<String>), findsNWidgets(4));
    await t.tap(find.text('Ban đêm'));
    await t.pump();
    expect(t.widget<RadioGroup<String>>(find.byType(RadioGroup<String>)).groupValue, 'dem');
  });

  testWidgets('bay: chờ chạm, không chạm nữa thì rơi, hiện kết quả và ghi kỷ lục', (t) async {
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
    expect(SoKyLuc(n, thongTinGame.id).tot(0), isNotNull);
  });
}
