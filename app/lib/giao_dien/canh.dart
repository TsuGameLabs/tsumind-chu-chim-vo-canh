/// Bối cảnh Núi Cấm (Thất Sơn, An Giang) vẽ thủ tục - chuyển từ `web/game/canh-nui-cam.js`, không ảnh ngoài.
/// Lớp (xa -> gần): bầu trời, mặt trời/trăng, dãy Thất Sơn có tượng Phật trên đỉnh, mây, đồi rừng, hàng thốt nốt;
/// vách đá (chướng ngại), trái thốt nốt (vật phẩm), chim sáo (nhân vật), ruộng lúa (mặt đất).
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../loi/the_gioi.dart';

class BangMau {
  const BangMau({
    required this.id,
    required this.ten,
    required this.troiTren,
    required this.troiDuoi,
    required this.mat,
    required this.matQuang,
    required this.nuiXa,
    required this.tuong,
    required this.doi,
    required this.doiToi,
    required this.may,
    required this.thotNot,
    required this.da,
    required this.daSang,
    required this.daToi,
    required this.reu,
    required this.lua,
    required this.luaToi,
    required this.bo,
    this.sao = false,
    this.vienChim,
  });

  final String id;
  final String ten;
  final Color troiTren, troiDuoi, mat, matQuang, nuiXa, tuong, doi, doiToi, may, thotNot, da, daSang, daToi, reu, lua, luaToi, bo;
  final bool sao;
  final Color? vienChim;
}

const dsBangMau = <BangMau>[
  BangMau(
    id: 'ngay', ten: 'Ban ngày', //
    troiTren: Color(0xFF7CC6EF), troiDuoi: Color(0xFFDFF3FB), mat: Color(0xFFFFF3B0), matQuang: Color(0x59FFF0AA),
    nuiXa: Color(0xFFA9C3D3), tuong: Color(0xFFF4F1E6), doi: Color(0xFF5C8F6A), doiToi: Color(0xFF41704F), may: Color(0xCCFFFFFF),
    thotNot: Color(0xFF3D5A3A), da: Color(0xFF9A9B8E), daSang: Color(0xFFC3C4B6), daToi: Color(0xFF64665C), reu: Color(0xFF5C9A3A),
    lua: Color(0xFF9CC04A), luaToi: Color(0xFF7AA036), bo: Color(0xFF6F8F2C),
  ),
  BangMau(
    id: 'hoang-hon', ten: 'Hoàng hôn', //
    troiTren: Color(0xFFF08A5D), troiDuoi: Color(0xFFFFD59A), mat: Color(0xFFFFE08A), matQuang: Color(0x73FFBE6E),
    nuiXa: Color(0xFFB98D8F), tuong: Color(0xFFFFE7C4), doi: Color(0xFF7A6A4C), doiToi: Color(0xFF5D5038), may: Color(0xBFFFE4C8),
    thotNot: Color(0xFF4A3A2C), da: Color(0xFFA08C78), daSang: Color(0xFFC9B29A), daToi: Color(0xFF6B5A4A), reu: Color(0xFF7D8A3A),
    lua: Color(0xFFC9B04A), luaToi: Color(0xFFA88F36), bo: Color(0xFF8A7A2C),
  ),
  BangMau(
    id: 'dem', ten: 'Ban đêm', //
    troiTren: Color(0xFF0D1630), troiDuoi: Color(0xFF27406A), mat: Color(0xFFEEF3FF), matQuang: Color(0x2EC8DCFF),
    nuiXa: Color(0xFF33476B), tuong: Color(0xFFC9D4EA), doi: Color(0xFF22384A), doiToi: Color(0xFF182A38), may: Color(0x59BECDEB),
    thotNot: Color(0xFF121E2A), da: Color(0xFF5A6274), daSang: Color(0xFF7D869A), daToi: Color(0xFF3A4050), reu: Color(0xFF3A6A4A),
    lua: Color(0xFF3D5A3A), luaToi: Color(0xFF2E4A2E), bo: Color(0xFF25402A), sao: true, vienChim: Color(0xB3EBF2FF),
  ),
];

/// Cảnh sắc theo giờ trong ngày của máy: 6-17 giờ ban ngày, 17-19 giờ hoàng hôn, còn lại ban đêm.
BangMau bangMauTheoGio(DateTime t) => t.hour >= 6 && t.hour < 17 ? dsBangMau[0] : (t.hour >= 17 && t.hour < 19 ? dsBangMau[1] : dsBangMau[2]);

/// Số giả ngẫu nhiên có hạt (mulberry32, giống bản web) - cùng hạt cho cùng hình, không nhấp nháy giữa các khung.
double Function() taoNgauNhien(int hat) {
  var a = hat & 0xFFFFFFFF;
  return () {
    a = (a + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = a;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= (t + _imul(t ^ (t >>> 7), t | 61)) & 0xFFFFFFFF;
    return ((t ^ (t >>> 14)) & 0xFFFFFFFF) / 4294967296;
  };
}

int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;

const _rongO = 640.0; // chu kỳ lặp của các lớp nền

List<double> _dayDoCao(int hat, int soDiem, double thap, double cao) {
  final r = taoNgauNhien(hat);
  final d = [for (var i = 0; i < soDiem; i++) thap + r() * (cao - thap)];
  return d..add(d.first); // khép vòng để lặp liền mạch
}

final _nuiXa = () {
  final d = _dayDoCao(7, 16, 0.18, 0.42);
  d[10] = 0.62; // Vồ Bồ Hong, đỉnh cao nhất Núi Cấm
  d[9] = 0.5;
  d[11] = 0.48;
  return d;
}();
final _doi = _dayDoCao(19, 24, 0.08, 0.2);
final _sao = () {
  final r = taoNgauNhien(3);
  return [for (var i = 0; i < 40; i++) (r() * _rongO, r() * 0.55, 0.4 + r() * 0.6)];
}();
final _may = () {
  final r = taoNgauNhien(11);
  return [for (var i = 0; i < 6; i++) (r() * _rongO, 0.12 + r() * 0.38, 26 + r() * 30)];
}();
final _cayThotNot = () {
  final r = taoNgauNhien(23);
  return [for (var i = 0; i < 5; i++) (i * 128 + r() * 70, 46 + r() * 24)];
}();

double _noiSuy(List<double> day, double t) {
  final n = day.length - 1;
  final f = ((t % 1) + 1) % 1 * n;
  final i = f.floor();
  final u = f - i;
  final s = (1 - cos(u * pi)) / 2; // làm mềm sườn núi
  return day[i] * (1 - s) + day[i + 1] * s;
}

double _lap(double x) => (x % _rongO + _rongO) % _rongO;

/// Vẽ toàn bộ khung hình của thế giới. Toạ độ thế giới (rộng x 480) được co giãn vừa khung bằng `canvas.scale` bên ngoài.
class VeTheGioi extends CustomPainter {
  VeTheGioi({required this.tg, required this.m, required this.khungCanh, required this.lanVe});

  final TheGioi tg;
  final BangMau m;

  /// Khung vỗ cánh 0..2.
  final int khungCanh;

  /// Tăng mỗi khung hình để báo vẽ lại (thế giới đổi tại chỗ).
  final int lanVe;

  static final _but = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    // Co theo chiều chật hơn để luôn thấy đủ bề ngang thế giới (tầm nhìn phía trước chim như bản web); phần dư trên/dưới
    // kéo dài bầu trời và ruộng lúa.
    final k = min(size.height / TheGioi.cao, size.width / tg.rong);
    final du = size.height - TheGioi.cao * k;
    final dy = du * 0.65; // phần dư nghiêng về bầu trời cho khung hình cân
    if (du > 0) {
      canvas
        ..drawRect(Rect.fromLTWH(0, 0, size.width, dy + 1), _but..color = m.troiTren)
        ..drawRect(Rect.fromLTWH(0, size.height - (du - dy) - 1, size.width, du - dy + 1), _but..color = m.lua);
    }
    canvas
      ..save()
      ..translate(0, dy)
      ..scale(k);
    final rong = size.width / k;
    _veNen(canvas, rong);
    for (final v in tg.vach) {
      final tren = dy / k; // vách trên kéo tới mép màn
      _veVachDa(canvas, v.x, -tren, VachDa.rong, v.caoTren + tren, true, v.hat);
      final hDuoi = max(40.0, TheGioi.cao - v.dinhDuoi - TheGioi.matDat);
      _veVachDa(canvas, v.x, v.dinhDuoi, VachDa.rong, hDuoi, false, v.hat ^ 0x5bd1e995);
      final t = v.trai;
      if (t != null && !t.nhat) _veTrai(canvas, v.x + t.dx, t.y);
    }
    _veMatDat(canvas, rong);
    _veChim(canvas, tg.chimX, tg.chimY, tg.trangThai == TrangThai.cho ? 0 : tg.gocChim);
    canvas.restore();
  }

  void _veDayNui(Canvas c, List<double> day, double cuon, double rong, double dayY, double caoToiDa, Color mau) {
    final p = Path()..moveTo(0, dayY);
    for (var x = 0.0; x <= rong + 4; x += 4) {
      p.lineTo(x, dayY - _noiSuy(day, (x + cuon) / _rongO) * caoToiDa);
    }
    p
      ..lineTo(rong + 4, dayY)
      ..close();
    c.drawPath(p, _but..color = mau);
  }

  void _veNen(Canvas c, double rong) {
    const cao = TheGioi.cao;
    final cuon = tg.cuon;
    c.drawRect(
      Rect.fromLTWH(0, 0, rong, cao),
      Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, cao), [m.troiTren, m.troiDuoi]),
    );
    if (m.sao) {
      for (final (sx, sy, a) in _sao) {
        final x = _lap(sx - cuon * 0.02);
        if (x > rong) continue;
        c.drawRect(Rect.fromLTWH(x, sy * cao, 1.4, 1.4), _but..color = Colors.white.withValues(alpha: a));
      }
      // Dải sao rộng hơn khung 640 khi màn dài: lặp lại bản thứ hai.
      if (rong > _rongO) {
        for (final (sx, sy, a) in _sao) {
          final x = _lap(sx - cuon * 0.02) + _rongO;
          if (x <= rong) c.drawRect(Rect.fromLTWH(x, sy * cao, 1.4, 1.4), _but..color = Colors.white.withValues(alpha: a));
        }
      }
    }
    final mt = Offset(rong * 0.74, cao * 0.17);
    c
      ..drawCircle(mt, 44, Paint()..shader = ui.Gradient.radial(mt, 44, [m.matQuang, m.matQuang.withValues(alpha: 0)], [14 / 44, 1]))
      ..drawCircle(mt, 17, _but..color = m.mat);

    const day = cao - TheGioi.matDat;
    final cuonXa = cuon * 0.12 + 260; // lệch để đỉnh có tượng Phật nằm trong khung lúc bắt đầu
    const caoXa = cao * 0.6;
    _veDayNui(c, _nuiXa, cuonXa, rong, day, caoXa, m.nuiXa);
    const dinhX = (10 / 16) * _rongO;
    for (var k = -1; k <= (rong / _rongO).ceil(); k++) {
      final x = dinhX + k * _rongO - (cuonXa % _rongO);
      if (x > -20 && x < rong + 20) _veTuong(c, x, day - _noiSuy(_nuiXa, (x + cuonXa) / _rongO) * caoXa + 1);
    }
    final cuonMay = cuon * 0.3;
    for (var lap = 0.0; lap < rong + 60; lap += _rongO) {
      for (final (sx, sy, r) in _may) {
        final x = _lap(sx - cuonMay) - 60 + lap;
        if (x < rong + 60) _veMay(c, x, sy * cao, r);
      }
    }
    _veDayNui(c, _doi, cuon * 0.35, rong, day, cao * 0.5, m.doi);
    _veDayNui(c, _doi, cuon * 0.35 + 211, rong, day, cao * 0.32, m.doiToi);
    final cuonCay = cuon * 0.6;
    for (var lap = 0.0; lap < rong + 20; lap += _rongO) {
      for (final (sx, h) in _cayThotNot) {
        final x = _lap(sx - cuonCay) - 20 + lap;
        if (x < rong + 20) _veCay(c, x, day + 2, h);
      }
    }
  }

  void _veTuong(Canvas c, double x, double y) {
    _but.color = m.tuong;
    c
      ..drawRect(Rect.fromLTWH(x - 6, y - 3, 12, 3), _but)
      ..drawOval(Rect.fromCenter(center: Offset(x, y - 8), width: 12, height: 11), _but)
      ..drawCircle(Offset(x, y - 15.5), 3, _but);
  }

  void _veMay(Canvas c, double x, double y, double r) {
    _but.color = m.may;
    for (final (dx, dy, rx, ry) in const [(0.0, 0.0, 1.0, 0.38), (-0.55, 2.0, 0.6, 0.28), (0.6, 3.0, 0.55, 0.26)]) {
      c.drawOval(Rect.fromCenter(center: Offset(x + dx * r, y + dy), width: r * rx * 2, height: r * ry * 2), _but);
    }
  }

  // Cây thốt nốt: thân thẳng mảnh, tán lá quạt tròn - biểu tượng vùng Bảy Núi.
  void _veCay(Canvas c, double x, double dayY, double cao) {
    final net = Paint()
      ..color = m.thotNot
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..isAntiAlias = true;
    c.drawLine(Offset(x, dayY), Offset(x + 1, dayY - cao), net);
    final ty = dayY - cao;
    net.strokeWidth = 1.6;
    for (var i = 0; i < 9; i++) {
      final g = pi * (1.05 + i * 0.1);
      c.drawLine(Offset(x + 1, ty), Offset(x + 1 + cos(g) * 11, ty + sin(g) * 9), net);
    }
    c.drawCircle(Offset(x + 1, ty), 3, _but..color = m.thotNot);
  }

  // Vách đá: mép lởm chởm nằm TRONG khung va chạm (thụt tối đa 4 px - đúng biên tha lỗi).
  void _veVachDa(Canvas c, double x, double y, double w, double h, bool laTren, int hat) {
    if (h <= 0) return;
    final r = taoNgauNhien(hat);
    const buoc = 12.0;
    final trai = <double>[], phai = <double>[];
    for (var yy = 0.0; yy <= h; yy += buoc) {
      trai.add(r() * 4);
      phai.add(r() * 4);
    }
    final p = Path();
    for (var i = 0; i < trai.length; i++) {
      final yy = y + min(h, i * buoc);
      i == 0 ? p.moveTo(x + trai[i], yy) : p.lineTo(x + trai[i], yy);
    }
    for (var i = phai.length - 1; i >= 0; i--) {
      p.lineTo(x + w - phai[i], y + min(h, i * buoc));
    }
    p.close();
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset(x, 0), Offset(x + w, 0), [m.daSang, m.da, m.daToi], [0, 0.45, 1]));
    final van = Paint()
      ..color = m.daToi.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var yy = y + 10 + r() * 14; yy < y + h - 6; yy += 16 + r() * 18) {
      final x0 = x + 6 + r() * 10, x1 = x0 + 10 + r() * 18;
      c.drawLine(Offset(x0, yy), Offset(x1, yy + (r() - 0.5) * 5), van);
    }
    final mieng = laTren ? y + h : y;
    c.drawRect(Rect.fromLTWH(x, laTren ? mieng - 6 : mieng, w, 6), _but..color = m.daToi);
    if (laTren) {
      final re = Paint()
        ..color = m.reu
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (var i = 0; i < 4; i++) {
        final rx = x + 8 + i * 12 + r() * 4;
        c.drawPath(Path()
          ..moveTo(rx, mieng - 6)
          ..quadraticBezierTo(rx + 3, mieng - 2, rx + 1, mieng - 6 + min(6, 2 + r() * 4)), re);
      }
    } else {
      _but.color = m.reu;
      for (var i = 0; i < 6; i++) {
        final rx = x + 3 + i * 8 + r() * 3;
        c.drawArc(Rect.fromCenter(center: Offset(rx, mieng + 1), width: 10, height: 6), pi, pi, true, _but);
      }
    }
  }

  // Trái thốt nốt: tròn tím sẫm, cuống ba lá, nhấp nhô nhẹ.
  void _veTrai(Canvas c, double x, double y) {
    const r = TraiThotNot.r;
    final ny = y + sin(tg.thoiGian * 4 + x * 0.05) * 2;
    c
      ..drawCircle(Offset(x, ny), r + 4, _but..color = const Color(0x59FFEB96))
      ..drawCircle(Offset(x, ny), r, _but..color = const Color(0xFF3E2A3D))
      ..drawCircle(Offset(x - r * 0.35, ny - r * 0.35), r * 0.3, _but..color = const Color(0x59FFFFFF));
    _but.color = const Color(0xFF6D8F2C);
    for (var i = -1; i <= 1; i++) {
      c
        ..save()
        ..translate(x + i * 2.5, ny - r + 0.5)
        ..rotate(i * 0.6)
        ..drawOval(Rect.fromCenter(center: Offset.zero, width: 4.4, height: 2.8), _but)
        ..restore();
    }
  }

  // Chim sáo: thân đen, mảng trắng trên cánh, mỏ và da quanh mắt vàng.
  void _veChim(Canvas c, double x, double y, double goc) {
    c
      ..save()
      ..translate(x, y)
      ..rotate(goc);
    if (m.vienChim case final v?) {
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 26, height: 21),
        Paint()
          ..color = v
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    c
      ..drawPath(Path()
        ..moveTo(-9, -2)
        ..lineTo(-17, -5)
        ..lineTo(-16, 3)
        ..close(), _but..color = const Color(0xFF1F1F26))
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 24, height: 19), _but..color = const Color(0xFF2A2A33))
      ..drawOval(Rect.fromCenter(center: const Offset(1, 4), width: 16, height: 8), _but..color = const Color(0xFF44444F));
    final dy = const [-7.0, -1.0, 4.0][khungCanh % 3];
    c
      ..drawPath(Path()
        ..moveTo(-6, -1)
        ..quadraticBezierTo(-2, dy - 4, 6, dy)
        ..lineTo(3, 2)
        ..close(), _but..color = const Color(0xFF1B1B22))
      ..save()
      ..translate(1.5, (dy + 1) / 2)
      ..rotate(-0.3)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 6, height: 3.6), _but..color = const Color(0xFFF4F4F0))
      ..restore()
      ..drawOval(Rect.fromCenter(center: const Offset(7, -3.5), width: 7.2, height: 6), _but..color = const Color(0xFFF6C234))
      ..drawCircle(const Offset(7.5, -3.8), 1.5, _but..color = const Color(0xFF111111))
      ..drawRect(const Rect.fromLTWH(7.8, -4.6, 0.8, 0.8), _but..color = Colors.white)
      ..drawPath(Path()
        ..moveTo(10.5, -2.5)
        ..lineTo(17, -0.5)
        ..lineTo(10.5, 1.5)
        ..close(), _but..color = const Color(0xFFF6C234))
      ..restore();
  }

  // Mặt đất: bờ cỏ + ruộng lúa có luống chạy theo tốc độ trò chơi.
  void _veMatDat(Canvas c, double rong) {
    const cao = TheGioi.cao, matDat = TheGioi.matDat, y = cao - matDat;
    c
      ..drawRect(Rect.fromLTWH(0, y, rong, matDat), _but..color = m.lua)
      ..drawRect(Rect.fromLTWH(0, y, rong, 5), _but..color = m.bo);
    _but.color = m.luaToi;
    const buoc = 16.0;
    final lech = tg.cuon % buoc;
    final p = Path();
    for (var x = -lech; x < rong + buoc; x += buoc) {
      p
        ..moveTo(x, y + 8)
        ..lineTo(x + 4, y + 8)
        ..lineTo(x - 6, cao)
        ..lineTo(x - 10, cao)
        ..close();
    }
    c.drawPath(p, _but);
  }

  @override
  bool shouldRepaint(VeTheGioi old) => old.lanVe != lanVe || old.m != m;
}
