// Bảng rà soát chim: tám pha vỗ cánh phóng lớn, ba nền trời - KHÔNG phải test CI.
import 'dart:math';

import 'package:chu_chim_vo_canh/giao_dien/chim.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Bang extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    for (var h = 0; h < 3; h++) {
      c.drawRect(Rect.fromLTWH(0, h * 400, 1600, 400), Paint()..color = const [Color(0xFF9AD3F2), Color(0xFFF5A872), Color(0xFF16264A)][h]);
    }
    for (var i = 0; i < 8; i++) {
      c
        ..save()
        ..translate(210 + i % 4 * 395, 200 + i ~/ 4 * 400);
      veChimSao(c, co: 7, pha: i * pi / 4);
      c.restore();
    }
    for (var i = 0; i < 8; i++) {
      c
        ..save()
        ..translate(100 + i * 200, 1000)
        ..rotate(i < 4 ? -0.3 : 0.4);
      veChimSao(c, co: 3.4, pha: i * pi / 4, vien: const Color(0xB3EBF2FF), nhamMat: i == 7);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Bang old) => false;
}

void main() {
  testWidgets('bảng chim', (t) async {
    t.view.physicalSize = const Size(1600, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(Center(child: CustomPaint(size: const Size(1600, 1200), painter: _Bang())));
    await expectLater(find.byType(CustomPaint), matchesGoldenFile('anh/ra-soat/chim.png'));
  });
}
