/// Chim sáo nâu (Acridotheres tristis), loài quen thuộc ở miền Tây: đầu đen bóng, thân nâu, mỏ và da quanh mắt vàng,
/// mảng trắng ở gốc lông cánh, bụng dưới và mút đuôi trắng, chân vàng. Vẽ hoàn toàn bằng véc-tơ, không ảnh ngoài.
///
/// Toạ độ vẽ: chim dài khoảng 240 đơn vị, tâm va chạm ở (0, 0), quay mặt sang phải; [veChimSao] thu về cỡ thế giới.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Chim dài khoảng 44 điểm ảnh logic khi `co` = 1.
const _thu = 0.185;

const _nauDam = Color(0xFF2B1E17), _nau = Color(0xFF4A3225), _nauSang = Color(0xFF7A563F), _nauVien = Color(0xFF9A7458);
const _trang = Color(0xFFF7F2E8), _vang = Color(0xFFF7B718), _vangToi = Color(0xFFCB7D0A), _denDau = Color(0xFF14131A);

/// Vẽ chim với tâm ở gốc toạ độ hiện tại. [pha] là pha vỗ cánh (radian): 0 = cánh cao nhất, đi xuống tới pi, rồi gập khuỷu
/// kéo lên tới 2 pi. [bien] là biên độ vỗ 0..1. [vien] là viền sáng cho cảnh đêm.
void veChimSao(Canvas c, {double co = 1, required double pha, double bien = 1, Color? vien, bool nhamMat = false}) {
  c
    ..save()
    ..scale(co * _thu);
  final xa = _Canh.theoPha(pha + 0.12, bien, xa: true), gan = _Canh.theoPha(pha, bien, xa: false);
  // Thân nhấc nhẹ khi cánh đập xuống, đuôi ngược lại.
  final nhip = sin(pha) * bien;
  if (vien != null) {
    final but = Paint()
      ..color = vien
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeJoin = StrokeJoin.round;
    c
      ..drawPath(xa.hinh, but)
      ..drawPath(gan.hinh, but)
      ..drawPath(_than, but)
      ..drawPath(_mo, but)
      ..drawPath(_duoiVien, but);
  }
  _veCanh(c, xa, xa: true);
  c
    ..save()
    ..translate(-52, -4)
    ..rotate(0.07 * nhip)
    ..translate(52, 4)
    ..drawPicture(_anhDuoi)
    ..restore()
    ..drawPicture(_anhThan);
  if (nhamMat) c.drawPath(_miMat, Paint()..color = _vangToi);
  _veCanh(c, gan, xa: false);
  c.restore();
}

/// Lông rụng khi va vách.
void veLongRung(Canvas c, Offset o, double t) {
  final mo = (1 - t * 1.4).clamp(0.0, 1.0);
  if (mo <= 0) return;
  for (var i = 0; i < 8; i++) {
    final g = i * 2 * pi / 8;
    c
      ..save()
      ..translate(o.dx + cos(g) * 75 * t, o.dy + sin(g) * 50 * t + 60 * t * t)
      ..rotate(g + sin(t * 9 + i) * 0.9)
      ..drawPath(_longRoi, Paint()..color = (i % 3 == 0 ? _trang : (i.isEven ? _nauSang : _nau)).withValues(alpha: mo))
      ..drawLine(const Offset(-6, 0), const Offset(5, 0), Paint()
        ..color = _nauDam.withValues(alpha: mo * 0.6)
        ..strokeWidth = 0.5)
      ..restore();
  }
}

final _longRoi = Path()
  ..moveTo(-5, 0)
  ..quadraticBezierTo(0, -3, 6, 0)
  ..quadraticBezierTo(0, 2.4, -5, 0)
  ..close();

// ---------------------------------------------------------------------------------------------------------------- cánh

/// Một lông: gốc, ngọn, nửa bề rộng.
typedef _Long = (Offset, Offset, double);

class _Canh {
  _Canh(this.hinh, this.longCap, this.phuLon, this.phuNho, this.mangTrang, this.tay);

  /// Bóng cả cánh (tô nền, viền đêm).
  final Path hinh;
  final List<_Long> longCap, phuLon, phuNho;
  final Path mangTrang, tay;

  static final _bo = <int, _Canh>{};

  /// Dùng lại dáng cánh đã dựng: 48 pha x 9 mức biên độ, đủ mịn cho mắt mà mỗi khung hình không phải tính lại.
  static _Canh theoPha(double pha, double bien, {required bool xa}) {
    final p = (pha / (2 * pi) * 48).round() % 48, b = (bien.clamp(0, 1) * 8).round();
    return _bo[(p * 9 + b) * 2 + (xa ? 1 : 0)] ??= tinh(p * 2 * pi / 48, b / 8, xa: xa);
  }

  /// Dựng cánh từ khớp xương: vai - cổ tay - đầu cánh. Bàn cánh trễ pha hơn cánh tay và gập lại khi kéo lên, như chim thật.
  static _Canh tinh(double pha, double bien, {required bool xa}) {
    const dayTay = 50.0, dayBan = 56.0;
    final vai = xa ? const Offset(30, -22) : const Offset(22, -17);
    final k = xa ? 0.92 : 1.0;
    // Góc nâng: +1,15 rad ở đỉnh, -0,75 rad ở đáy.
    double nang(double p) => 0.2 + 0.95 * cos(p) * bien;
    final g1 = nang(pha), g2 = nang(pha - 0.75) + 0.12;
    final gap = 0.95 * max(0.0, -sin(pha - 0.25)) * bien + 0.12; // gập khuỷu lúc kéo lên
    // Chiếu trục sải cánh xuống màn hình: nhìn chếch từ trên, cánh gần đổ xuống dưới, cánh xa đổ lên trên.
    Offset sai(double g) => Offset(-0.20 * cos(g) - 0.10 * sin(g).abs(), -sin(g) + (xa ? -0.30 : 0.34) * cos(g));
    final lui = Offset(-1, 0.10 - 0.16 * sin(pha) * bien); // hướng ra sau, ngửa theo nhịp
    final s1 = sai(g1), s2 = sai(g2);
    final co = vai + (s1 * cos(gap * 0.5) + lui * (-0.22 + 0.5 * sin(gap * 0.5))) * (dayTay * k);
    final huongBan = s2 * cos(gap) + lui * sin(gap);
    final dau = co + huongBan * (dayBan * k);

    final cap = <_Long>[], lon = <_Long>[], nho = <_Long>[];
    final mang = Path();
    // Lông cánh thứ cấp: từ nách ra cổ tay, chĩa ra sau.
    const nTc = 7;
    for (var i = 0; i < nTc; i++) {
      final t = (i + 0.2) / nTc;
      final goc = Offset.lerp(vai + lui * 6, co, t)!;
      final huong = _chuan(lui + s1 * (0.05 + 0.42 * t));
      cap.add((goc, goc + huong * ((60 + 8 * t) * k), 8.5 * k));
    }
    // Lông cánh sơ cấp: xoè như ngón tay, ngoài cùng gần như nối dài bàn cánh.
    const nSc = 9;
    for (var i = 0; i < nSc; i++) {
      final t = (i + 0.5) / nSc;
      final goc = Offset.lerp(co, dau, t * 0.72)!;
      final xoe = pow(t, 0.85).toDouble();
      final huong = _chuan(lui * (1 - xoe) + huongBan * (0.45 + 1.15 * xoe) + lui * 0.18);
      final dai = (66 + 26 * sin(t * pi * 0.78)) * k;
      final ngon = goc + huong * dai;
      cap.add((goc, ngon, (8 - 2.2 * t) * k));
      if (i < 8) _la(mang, Offset.lerp(goc, ngon, 0.16)!, Offset.lerp(goc, ngon, 0.60)!, (7.2 - 2 * t) * k);
    }
    // Hai lớp lông phủ, ngắn dần về mép trước.
    for (final (ds, n, dai, rong) in [(lon, 10, 33.0, 8.0), (nho, 9, 19.0, 7.5)]) {
      for (var i = 0; i < n; i++) {
        final t = (i + 0.3) / n;
        final goc = t < 0.55 ? Offset.lerp(vai + lui * 3, co, t / 0.55)! : Offset.lerp(co, dau, (t - 0.55) / 0.45 * 0.7)!;
        final huong = _chuan(Offset.lerp(lui + s1 * 0.25, lui * 0.55 + huongBan, t)!);
        ds.add((goc, goc + huong * (dai * k * (1 - 0.25 * t)), rong * k));
      }
    }
    // Mép trước (cơ cánh tay) che gốc lông.
    final d1 = _chuan(co - vai), d2 = _chuan(dau - co);
    Offset vuong(Offset v) => Offset(v.dy, -v.dx);
    final phia = vuong(d1).dx > 0 ? 1.0 : -1.0; // luôn dày về phía trước
    final n1 = vuong(d1) * phia, n2 = vuong(d2) * (vuong(d2).dx >= -0.35 ? 1.0 : -1.0);
    final tay = Path()
      ..moveTo((vai - n1 * 9).dx, (vai - n1 * 9).dy)
      ..quadraticBezierTo((vai + n1 * 13).dx, (vai + n1 * 13).dy, (Offset.lerp(vai, co, 0.55)! + n1 * 8).dx, (Offset.lerp(vai, co, 0.55)! + n1 * 8).dy)
      ..quadraticBezierTo((co + n1 * 7).dx, (co + n1 * 7).dy, (Offset.lerp(co, dau, 0.35)! + n2 * 4).dx, (Offset.lerp(co, dau, 0.35)! + n2 * 4).dy)
      ..quadraticBezierTo((Offset.lerp(co, dau, 0.7)! + n2 * 2).dx, (Offset.lerp(co, dau, 0.7)! + n2 * 2).dy, (Offset.lerp(co, dau, 0.86)!).dx, (Offset.lerp(co, dau, 0.86)!).dy)
      ..quadraticBezierTo((Offset.lerp(co, dau, 0.3)! - n2 * 7).dx, (Offset.lerp(co, dau, 0.3)! - n2 * 7).dy, (co - n1 * 8).dx, (co - n1 * 8).dy)
      ..quadraticBezierTo((Offset.lerp(vai, co, 0.5)! - n1 * 12).dx, (Offset.lerp(vai, co, 0.5)! - n1 * 12).dy, (vai - n1 * 9).dx, (vai - n1 * 9).dy)
      ..close();
    final hinh = Path();
    for (final (a, b, r) in cap) {
      _la(hinh, a, b, r);
    }
    hinh.addPath(tay, Offset.zero);
    return _Canh(hinh, cap, lon, nho, mang, tay);
  }
}

Offset _chuan(Offset v) => v / max(0.001, v.distance);

/// Hình một chiếc lông: gốc hẹp, phình ở hai phần ba, ngọn tròn. Mọi lông cùng chiều nên gộp chung một `Path` không thủng.
void _la(Path p, Offset a, Offset b, double r) {
  final d = _chuan(b - a), n = Offset(-d.dy, d.dx), l = (b - a).distance;
  final m1 = a + d * (l * 0.35) + n * r, m2 = b - d * (l * 0.10) + n * (r * 0.95), m3 = b - d * (l * 0.10) - n * (r * 0.8), m4 = a + d * (l * 0.35) - n * r;
  p
    ..moveTo(a.dx, a.dy)
    ..cubicTo(m1.dx, m1.dy, m2.dx, m2.dy, b.dx, b.dy)
    ..cubicTo(m3.dx, m3.dy, m4.dx, m4.dy, a.dx, a.dy)
    ..close();
}

void _veCanh(Canvas c, _Canh w, {required bool xa}) {
  Color t(Color m) => xa ? Color.lerp(m, const Color(0xFF120C09), 0.38)! : m;
  final to = Paint()..isAntiAlias = true;
  final ke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  void lop(List<_Long> ds, Color nen, Color vien, double net) {
    final p = Path(), song = Path();
    for (final (a, b, r) in ds) {
      _la(p, a, b, r);
      // Mép dưới của từng lông hắt sáng: tách lớp mà không cần tô riêng từng chiếc.
      final d = _chuan(b - a), n = Offset(-d.dy, d.dx), l = (b - a).distance;
      final m = a + d * (l * 0.30), g1 = a + d * (l * 0.62) - n * (r * 0.72), g2 = b - d * (l * 0.02);
      song
        ..moveTo(m.dx, m.dy)
        ..quadraticBezierTo(g1.dx, g1.dy, g2.dx, g2.dy);
    }
    c
      ..drawPath(p, to..color = t(nen))
      ..drawPath(song, ke
        ..color = t(vien)
        ..strokeWidth = net);
  }

  lop(w.longCap, _nauDam, const Color(0xFF6B4A36), 1.8);
  c.drawPath(w.mangTrang, to..color = t(_trang));
  // Khe giữa các lông trong mảng trắng.
  final khe = Path();
  for (final (a, b, _) in w.longCap.skip(7).take(8)) {
    final x = Offset.lerp(a, b, 0.2)!, y = Offset.lerp(a, b, 0.6)!;
    khe
      ..moveTo(x.dx, x.dy)
      ..lineTo(y.dx, y.dy);
  }
  c.drawPath(khe, ke
    ..color = t(const Color(0xFFB9AC98))
    ..strokeWidth = 1.6);
  lop(w.phuLon, _nau, _nauVien, 1.7);
  lop(w.phuNho, const Color(0xFF5E4131), const Color(0xFFAF8767), 1.5);
  c.drawPath(w.tay, to..color = t(_nauSang));
}

// ---------------------------------------------------------------------------------------------------------- thân, đuôi

final _than = Path()
  ..moveTo(89, -20) // gốc mỏ trên
  ..cubicTo(84, -41, 58, -46, 42, -36) // đỉnh đầu, gáy
  ..cubicTo(26, -29, 4, -30, -16, -24) // lưng
  ..cubicTo(-38, -18, -58, -11, -88, -3) // hông, lông phủ gốc đuôi
  ..cubicTo(-90, 0, -84, 5, -76, 7)
  ..cubicTo(-58, 12, -40, 25, -18, 31) // bụng dưới
  ..cubicTo(8, 38, 38, 34, 56, 20) // ức
  ..cubicTo(70, 9, 80, 2, 88, -9) // cổ họng
  ..close();

final _mo = Path()
  ..moveTo(84, -22)
  ..cubicTo(97, -23, 110, -17, 119, -8)
  ..cubicTo(110, -8, 102, -7, 86, -7)
  ..close();

final _miMat = Path()..addOval(Rect.fromCircle(center: const Offset(73, -23), radius: 7));

final _duoiVien = () {
  final p = Path();
  for (final (a, b, r) in _longDuoi) {
    _la(p, a, b, r);
  }
  return p;
}();

/// Lông đuôi xoè nhẹ, chiếc giữa dài nhất.
final _longDuoi = <_Long>[
  for (final (g, dai) in const [(0.34, 62.0), (-0.12, 64.0), (0.23, 68.0), (-0.02, 70.0), (0.11, 74.0)])
    (const Offset(-52, -3), const Offset(-52, -3) + Offset(-cos(g), sin(g)) * dai, 9.5),
];

final _anhDuoi = _ghi((c) {
  for (final (a, b, r) in _longDuoi) {
    final p = Path();
    _la(p, a, b, r);
    c
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(a, b, const [_nau, _nauDam, _nauDam, _trang, _trang], const [0, 0.4, 0.76, 0.84, 1]))
      ..drawPath(p, Paint()
        ..color = const Color(0x66A9826A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4)
      ..drawLine(a, Offset.lerp(a, b, 0.92)!, Paint()
        ..color = const Color(0x80130C08)
        ..strokeWidth = 1.2);
  }
});

final _anhThan = _ghi((c) {
  // Chân thu dưới bụng.
  final chan = Paint()
    ..color = _vangToi
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  for (final d in const [Offset.zero, Offset(9, 1)]) {
    c.drawPath(
        Path()
          ..moveTo(-14 + d.dx, 27 + d.dy)
          ..quadraticBezierTo(-22 + d.dx, 37 + d.dy, -34 + d.dx, 35 + d.dy)
          ..moveTo(-34 + d.dx, 35 + d.dy)
          ..quadraticBezierTo(-42 + d.dx, 31 + d.dy, -48 + d.dx, 34 + d.dy)
          ..moveTo(-34 + d.dx, 35 + d.dy)
          ..quadraticBezierTo(-41 + d.dx, 37 + d.dy, -46 + d.dx, 41 + d.dy),
        d == Offset.zero ? chan : (chan..color = _vang));
  }
  c
    ..drawPath(_than, Paint()..shader = ui.Gradient.linear(const Offset(0, -40), const Offset(0, 38), const [Color(0xFF8A6249), Color(0xFF6E4A36), Color(0xFF8E6A52)], const [0, 0.45, 1]))
    ..save()
    ..clipPath(_than);
  // Bụng dưới trắng, tan dần vào ức nâu.
  c.drawRect(
      const Rect.fromLTWH(-80, -20, 110, 70),
      Paint()..shader = ui.Gradient.radial(const Offset(-46, 26), 46, const [_trang, _trang, Color(0x00F7F2E8)], const [0, 0.45, 1]));
  // Vệt sáng dọc lưng và bóng dưới ức tạo khối tròn.
  _quang(c, const Rect.fromLTWH(-42, -40, 100, 28), const Color(0x59FFD9B0));
  c.drawPath(
        Path()
          ..moveTo(-30, 34)
          ..cubicTo(6, 30, 40, 28, 70, 2)
          ..lineTo(74, 40)
          ..lineTo(-30, 44)
          ..close(),
        Paint()..shader = ui.Gradient.linear(const Offset(6, 14), const Offset(16, 40), const [Color(0x001E120B), Color(0x731E120B)]));
  // Lông tơ ở ức và sườn: hàng vảy so le.
  final vay = Paint()
    ..color = const Color(0x5CC29A7A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;
  for (var h = 0; h < 5; h++) {
    for (var i = 0; i < 9; i++) {
      final x = 52.0 - i * 10 - (h.isOdd ? 5 : 0), y = -6.0 + h * 8;
      c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x - 7, y + 1, x - 8, y + 6),
          vay);
    }
  }
  // Đầu và cổ đen bóng, chân tua lông tan vào ức.
  final dau = Path()
    ..moveTo(120, -60)
    ..lineTo(34, -60)
    ..lineTo(28, -30);
  // Mép lông cổ: nhiều chùm nhỏ, ngọn tròn, so le.
  var y = -31.0, x = 30.0;
  for (var i = 0; i < 11; i++) {
    final dai = i.isEven ? 7.0 : 4.5;
    dau
      ..quadraticBezierTo(x - dai, y + 3.5, x - dai + 1.5, y + 6.5)
      ..quadraticBezierTo(x + 1, y + 6, x + 4, y + 5.2);
    y += 5.2;
    x += 3.4;
  }
  dau
    ..lineTo(120, 30)
    ..close();
  c.drawPath(dau, Paint()..color = _denDau);
  // Ánh xanh tím của lông đen.
  _quang(c, const Rect.fromLTWH(38, -49, 46, 24), const Color(0xA66F86C9));
  _quang(c, const Rect.fromLTWH(38, -14, 38, 24), const Color(0x664C8C8A));
  c
    ..restore()
    // Mỏ hai mảnh, hơi khoằm.
    ..drawPath(_mo, Paint()..shader = ui.Gradient.linear(const Offset(100, -22), const Offset(100, -6), const [Color(0xFFFFD75A), _vang, _vangToi], const [0, 0.5, 1]))
    ..drawPath(
        Path()
          ..moveTo(86, -13)
          ..quadraticBezierTo(102, -14, 118, -8.4),
        Paint()
          ..color = const Color(0xFF8A4F06)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6)
    ..drawOval(const Rect.fromLTWH(92, -18.6, 5, 2.2), Paint()..color = const Color(0xFF8A4F06))
    // Da trần vàng quanh mắt, kéo vệt ra sau.
    ..drawPath(
        Path()
          ..moveTo(83, -25)
          ..cubicTo(80, -34, 66, -33, 63, -25)
          ..cubicTo(60, -19, 55, -15, 50, -13)
          ..cubicTo(62, -10, 78, -13, 83, -25)
          ..close(),
        Paint()..shader = ui.Gradient.linear(const Offset(60, -32), const Offset(70, -10), const [Color(0xFFFFCF3E), Color(0xFFEFA00F)]))
    // Mắt nâu đỏ, đồng tử, hai điểm sáng.
    ..drawCircle(const Offset(73, -23), 6.4, Paint()..color = const Color(0xFF3A1709))
    ..drawCircle(const Offset(73, -23), 5.4, Paint()..shader = ui.Gradient.radial(const Offset(73, -21), 6, const [Color(0xFFB9602A), Color(0xFF6A2C10)]))
    ..drawCircle(const Offset(73.6, -23), 3.5, Paint()..color = const Color(0xFF0B0706))
    ..drawCircle(const Offset(75.3, -25.2), 1.7, Paint()..color = Colors.white)
    ..drawCircle(const Offset(71.6, -20.6), 0.8, Paint()..color = const Color(0xB3FFFFFF));
});

/// Vệt sáng mềm hình bầu dục bằng dải màu: rẻ hơn hẳn bộ lọc mờ khi vẽ lại ở mỗi khung hình.
void _quang(Canvas c, Rect o, Color mau) {
  c
    ..save()
    ..translate(o.center.dx, o.center.dy)
    ..scale(o.width / 2, o.height / 2)
    ..drawCircle(Offset.zero, 1, Paint()..shader = ui.Gradient.radial(Offset.zero, 1, [mau, mau.withValues(alpha: 0)]))
    ..restore();
}

ui.Picture _ghi(void Function(Canvas) ve) {
  final g = ui.PictureRecorder();
  ve(Canvas(g));
  return g.endRecording();
}
