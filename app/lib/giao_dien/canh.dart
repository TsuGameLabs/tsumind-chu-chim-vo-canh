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
    required this.hoa,
    required this.nuoc,
    this.sao = false,
    this.vienChim,
  });

  final String id;
  final String ten;
  final Color troiTren, troiDuoi, mat, matQuang, nuiXa, tuong, doi, doiToi, may, thotNot, da, daSang, daToi, reu, lua, luaToi, bo, hoa, nuoc;
  final bool sao;
  final Color? vienChim;
}

const dsBangMau = <BangMau>[
  BangMau(
    id: 'ngay', ten: 'Ban ngày', //
    troiTren: Color(0xFF7CC6EF), troiDuoi: Color(0xFFDFF3FB), mat: Color(0xFFFFF3B0), matQuang: Color(0x59FFF0AA),
    nuiXa: Color(0xFFA9C3D3), tuong: Color(0xFFF4F1E6), doi: Color(0xFF5C8F6A), doiToi: Color(0xFF41704F), may: Color(0xCCFFFFFF),
    thotNot: Color(0xFF3D5A3A), da: Color(0xFF9A9B8E), daSang: Color(0xFFC3C4B6), daToi: Color(0xFF64665C), reu: Color(0xFF5C9A3A),
    lua: Color(0xFF9CC04A), luaToi: Color(0xFF7AA036), bo: Color(0xFF6F8F2C), hoa: Color(0xFFFFFFFF), nuoc: Color(0xFF4FA6C9),
  ),
  BangMau(
    id: 'hoang-hon', ten: 'Hoàng hôn', //
    troiTren: Color(0xFFF08A5D), troiDuoi: Color(0xFFFFD59A), mat: Color(0xFFFFE08A), matQuang: Color(0x73FFBE6E),
    nuiXa: Color(0xFFB98D8F), tuong: Color(0xFFFFE7C4), doi: Color(0xFF7A6A4C), doiToi: Color(0xFF5D5038), may: Color(0xBFFFE4C8),
    thotNot: Color(0xFF4A3A2C), da: Color(0xFFA08C78), daSang: Color(0xFFC9B29A), daToi: Color(0xFF6B5A4A), reu: Color(0xFF7D8A3A),
    lua: Color(0xFFC9B04A), luaToi: Color(0xFFA88F36), bo: Color(0xFF8A7A2C), hoa: Color(0xFFFFE9F0), nuoc: Color(0xFFB97A6A),
  ),
  BangMau(
    id: 'dem', ten: 'Ban đêm', //
    troiTren: Color(0xFF0D1630), troiDuoi: Color(0xFF27406A), mat: Color(0xFFEEF3FF), matQuang: Color(0x2EC8DCFF),
    nuiXa: Color(0xFF33476B), tuong: Color(0xFFC9D4EA), doi: Color(0xFF22384A), doiToi: Color(0xFF182A38), may: Color(0x59BECDEB),
    thotNot: Color(0xFF121E2A), da: Color(0xFF5A6274), daSang: Color(0xFF7D869A), daToi: Color(0xFF3A4050), reu: Color(0xFF3A6A4A),
    lua: Color(0xFF3D5A3A), luaToi: Color(0xFF2E4A2E), bo: Color(0xFF25402A), hoa: Color(0xFFB9C6E6), nuoc: Color(0xFF1F3A63), sao: true, vienChim: Color(0xB3EBF2FF),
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
  VeTheGioi({
    required this.tg,
    required this.m,
    required this.lanVe,
    this.canh = 0.5,
    this.nuoc = 0,
    this.suong = 0,
    this.chim,
    this.coChim = 1,
    this.gocThem = 0,
    this.lucNhat = const {},
    this.tRoi = 0,
  });

  final TheGioi tg;
  final BangMau m;

  /// Vị trí cánh: 1 giơ cao nhất, -1 đập xuống thấp nhất.
  final double canh;

  /// Độ hiện của mặt hồ (chặng Hồ Thủy Liêm) và sương (chặng Mây mù), 0..1.
  final double nuoc, suong;

  /// Vị trí chim (toạ độ thế giới) khi không theo [tg] - cho màn chính.
  final Offset? chim;
  final double coChim, gocThem;

  /// Lúc nhặt từng trái (giây theo `tg.thoiGian`) - cho vòng sáng lan ra.
  final Map<TraiThotNot, double> lucNhat;

  /// Giây đã trôi từ lúc va (0 = chưa va): chim rơi xoay, lông bay ra.
  final double tRoi;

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
    if (suong > 0) _veSuong(canvas, rong);
    for (final v in tg.vach) {
      final tren = dy / k; // vách trên kéo tới mép màn
      final hDuoi = max(40.0, TheGioi.cao - v.dinhDuoi - TheGioi.matDat);
      canvas
        ..save()
        ..translate(v.x, 0)
        ..drawPicture(_anhVach(v, tren, hDuoi))
        ..restore();
      final t = v.trai;
      if (t != null) {
        final luc = lucNhat[t];
        if (!t.nhat) {
          _veTrai(canvas, v.x + t.dx, t.y);
        } else if (luc != null && tg.thoiGian - luc < 0.5) {
          final u = (tg.thoiGian - luc) / 0.5;
          canvas.drawCircle(
            Offset(v.x + t.dx, t.y),
            10 + 22 * u,
            Paint()
              ..color = const Color(0xFFFFE27A).withValues(alpha: 1 - u)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5 * (1 - u) + 0.5,
          );
        }
      }
    }
    _veMatDat(canvas, rong, (du - dy) / k + 1);
    final o = chim ?? Offset(tg.chimX, tg.chimY);
    if (tRoi > 0) {
      final roi = min(TheGioi.cao - TheGioi.matDat - 8, o.dy - 90 * tRoi + 620 * tRoi * tRoi);
      _veLong(canvas, o, tRoi);
      _veChim(canvas, Offset(o.dx, max(o.dy - 10, roi)), tg.gocChim + tRoi * 5);
    } else {
      _veChim(canvas, o, (tg.trangThai == TrangThai.cho ? 0 : tg.gocChim) + gocThem);
    }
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

  // Vách đã ghi sẵn thành ảnh véc-tơ: mỗi khung hình chỉ dời và phát lại, không dựng lại đường nét.
  static final _anh = Expando<(BangMau, double, ui.Picture)>();

  ui.Picture _anhVach(VachDa v, double tren, double hDuoi) {
    if (_anh[v] case (final b, final t, final a) when b == m && t == tren) return a;
    final ghi = ui.PictureRecorder();
    final c = Canvas(ghi);
    if (v.caoTren + tren > 0) _veVach(c, v.caoTren, v.caoTren + tren, true, v.hat);
    _veVach(c, v.dinhDuoi, hDuoi, false, v.hat ^ 0x5bd1e995);
    final a = ghi.endRecording();
    _anh[v] = (m, tren, a);
    return a;
  }

  /// Một khối đá, vẽ từ miệng khe (y = [mieng]) đi xa khe một đoạn [h]. Khối luôn phủ kín khung va chạm (sai tối đa 4 px,
  /// đúng biên tha lỗi) và chỉ phình RA NGOÀI khung: chim không bao giờ va vào chỗ trông như trống.
  void _veVach(Canvas c, double mieng, double h, bool laTren, int hat) {
    final r = taoNgauNhien(hat);
    const w = VachDa.rong;
    c.save();
    c.translate(0, mieng);
    if (laTren) c.scale(1, -1); // từ đây +y luôn là hướng xa khe
    // Mép trái/phải phình dần theo bậc đá.
    final p = Path()..moveTo(9, 0);
    final trai = <Offset>[], phai = <Offset>[];
    var y = 10.0;
    while (y < h) {
      final phinh = 3 + 13 * min(1.0, y / 150);
      trai.add(Offset(1.5 - r() * phinh, y));
      phai.add(Offset(w - 1.5 + r() * phinh, y));
      y += 20 + r() * 26;
    }
    trai.add(Offset(-8, h));
    phai.add(Offset(w + 8, h));
    p.lineTo(w - 9, 0);
    p
      ..lineTo(w - 2, 3)
      ..lineTo(phai.first.dx, phai.first.dy);
    phai.skip(1).forEach((o) => p.lineTo(o.dx, o.dy));
    for (final o in trai.reversed) {
      p.lineTo(o.dx, o.dy);
    }
    p
      ..lineTo(2, 3)
      ..close();
    c
      ..drawPath(p, _but..color = m.da)
      ..save()
      ..clipPath(p);
    // Mặt đá: sống đá chạy dọc, bên trái hứng sáng, bên phải khuất; mỗi bậc một sắc độ khác nhau.
    var song = Offset(16 + r() * 18, 0);
    for (var i = -1; i < trai.length - 1; i++) {
      final a = i < 0 ? const Offset(-2, 0) : trai[i], b = trai[i + 1];
      final d = i < 0 ? const Offset(w + 2, 0) : phai[i], e = phai[i + 1];
      final ke = Offset(12 + r() * 28, b.dy + (r() - 0.5) * 12);
      void mat(List<Offset> o, Color mau) => c.drawPath(Path()..addPolygon(o, true), _but..color = mau);
      mat([a, song, ke, b], Color.lerp(m.daSang, m.da, r() * 0.75)!);
      mat([song, d, e, ke], Color.lerp(m.da, m.daToi, 0.35 + r() * 0.6)!);
      // Mảng vỡ nhỏ ở sống đá.
      mat([song, Offset(song.dx + 6 + r() * 8, song.dy + 9), ke], Color.lerp(m.da, m.daToi, r() * 0.3)!);
      song = ke;
    }
    c.restore();
    // Rêu phủ miệng khe.
    final reu = Path()..moveTo(6, 0.5);
    reu.lineTo(w - 6, 0.5);
    reu.quadraticBezierTo(w + 2, 1, w + 1, 8);
    var x = w;
    while (x > 0) {
      final b = min(x, 7 + r() * 5);
      reu.quadraticBezierTo(x - b / 2, 12 + r() * 9, x - b, 7);
      x -= b;
    }
    reu
      ..quadraticBezierTo(-2, 1, 6, 0.5)
      ..close();
    c.drawPath(reu, _but..color = m.reu);
    if (laTren) {
      // Dây leo bò dọc hai bên thân đá, xa miệng khe.
      final day = Paint()
        ..color = m.reu
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      for (final x0 in [4 + r() * 8, w - 14 + r() * 8]) {
        final dai = min(h, 40 + r() * 60);
        c.drawPath(Path()
          ..moveTo(x0, 6)
          ..cubicTo(x0 + 8, dai * 0.3, x0 - 8, dai * 0.7, x0, dai), day);
        for (var yy = 14.0; yy < dai; yy += 11) {
          c.drawOval(Rect.fromCenter(center: Offset(x0 + (yy % 22 < 11 ? 4 : -4), yy), width: 7, height: 4), _but..color = m.reu);
        }
      }
    } else {
      // Bụi hoa trên thân đá.
      for (var i = 0; i < 3; i++) {
        final o = Offset(8 + r() * (w - 16), 18 + r() * max(1, min(70, h - 24)));
        for (var k = 0; k < 5; k++) {
          c.drawCircle(o + Offset.fromDirection(k * 2 * pi / 5, 2.6), 2.1, _but..color = m.hoa);
        }
        c.drawCircle(o, 1.6, _but..color = const Color(0xFFF6C234));
      }
    }
    c.restore();
  }

  void _veSuong(Canvas c, double rong) {
    c.drawRect(Rect.fromLTWH(0, 0, rong, TheGioi.cao), _but..color = m.may.withValues(alpha: 0.38 * suong));
    for (var i = 0; i < 6; i++) {
      final x = _lap(i * 131.0 - tg.cuon * (0.5 + i * 0.05)) - 120;
      c.drawOval(Rect.fromLTWH(x, 90 + i * 52, 260, 34), _but..color = m.may.withValues(alpha: 0.3 * suong));
    }
  }

  void _veLong(Canvas c, Offset o, double t) {
    for (var i = 0; i < 7; i++) {
      final g = i * 2 * pi / 7;
      c
        ..save()
        ..translate(o.dx + cos(g) * 70 * t, o.dy + sin(g) * 50 * t + 60 * t * t)
        ..rotate(g + t * 6)
        ..drawOval(const Rect.fromLTWH(-4, -1.4, 8, 2.8), _but..color = (i.isEven ? const Color(0xFF2A2A33) : const Color(0xFFF4F4F0)).withValues(alpha: (1 - t * 1.4).clamp(0, 1)))
        ..restore();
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

  // Chim sáo: thân đen, mảng trắng trên cánh, mào ngắn, mỏ và da quanh mắt vàng.
  void _veChim(Canvas c, Offset o, double goc) {
    const den = Color(0xFF2A2A33), vang = Color(0xFFF6C234);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(goc)
      ..scale(coChim);
    final than = Path()
      ..moveTo(12, -4)
      ..cubicTo(11, -11, 2, -11, -3, -7)
      ..cubicTo(-9, -4, -14, -4, -21, -6)
      ..lineTo(-19, -1.5)
      ..lineTo(-22, 1.5)
      ..cubicTo(-13, 3, -10, 9, 0, 9)
      ..cubicTo(8, 9, 13, 3, 12, -4)
      ..close();
    if (m.vienChim case final v?) {
      c.drawPath(
        than,
        Paint()
          ..color = v
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..strokeJoin = StrokeJoin.round,
      );
    }
    _veCanh(c, const Offset(2, -3), 0.8, const Color(0xFF15151B)); // cánh xa
    c
      ..drawPath(than, _but..color = den)
      // Mào
      ..drawPath(Path()
        ..moveTo(9, -8)
        ..quadraticBezierTo(6, -13, 1, -12.5)
        ..quadraticBezierTo(4, -10, 3, -8)
        ..close(), _but..color = den)
      // Bụng sáng
      ..drawPath(Path()
        ..moveTo(9, 3)
        ..cubicTo(6, 9, -4, 9, -9, 4)
        ..cubicTo(-3, 6, 4, 5, 9, 3)
        ..close(), _but..color = const Color(0xFF5A5A68))
      ..drawOval(Rect.fromCenter(center: const Offset(7.6, -4), width: 7.6, height: 6), _but..color = vang)
      ..drawCircle(const Offset(8.2, -4.2), 1.8, _but..color = const Color(0xFF111111))
      ..drawCircle(const Offset(8.8, -4.9), 0.6, _but..color = Colors.white)
      ..drawPath(Path()
        ..moveTo(11.3, -4.6)
        ..quadraticBezierTo(16, -4.4, 18.5, -1)
        ..lineTo(11.6, 0.4)
        ..close(), _but..color = vang)
      ..drawLine(
          const Offset(11.8, -1.8),
          const Offset(17.6, -1.3),
          Paint()
            ..color = const Color(0xFFB9801A)
            ..strokeWidth = 0.7);
    _veCanh(c, const Offset(0, -2), 1, const Color(0xFF17171E)); // cánh gần
    c.restore();
  }

  void _veCanh(Canvas c, Offset vai, double co, Color mau) {
    c
      ..save()
      ..translate(vai.dx, vai.dy)
      ..scale(co, co * (canh.abs() < 0.12 ? (canh < 0 ? -0.12 : 0.12) : canh))
      // +1: cánh dựng lên và ngả về sau; -1: đập xuống.
      ..drawPath(Path()
        ..moveTo(6, 1)
        ..cubicTo(3, -8, -4, -16, -13, -19)
        ..quadraticBezierTo(-11, -14, -13, -12)
        ..quadraticBezierTo(-9, -10, -11, -7)
        ..quadraticBezierTo(-8, -4, -7, 1)
        ..close(), _but..color = mau)
      ..drawPath(Path()
        ..moveTo(-1, -5)
        ..quadraticBezierTo(-5, -11, -10, -13.5)
        ..quadraticBezierTo(-8, -8, -5, -4)
        ..close(), _but..color = const Color(0xFFF4F4F0))
      ..restore();
  }

  // Mặt đất: bờ cỏ + ruộng lúa có luống chạy theo tốc độ trò chơi.
  /// [them]: phần kéo dài tới đáy màn trên máy dài.
  void _veMatDat(Canvas c, double rong, double them) {
    const y = TheGioi.cao - TheGioi.matDat;
    final matDat = TheGioi.matDat + them, cao = y + matDat, nghieng = matDat * 0.32;
    c
      ..drawRect(Rect.fromLTWH(0, y, rong, matDat), _but..color = m.lua)
      ..drawRect(Rect.fromLTWH(0, y, rong, 5), _but..color = m.bo);
    _but.color = m.luaToi;
    const buoc = 16.0;
    final lech = tg.cuon % buoc;
    final p = Path();
    for (var x = -lech; x < rong + buoc + nghieng; x += buoc) {
      p
        ..moveTo(x, y + 8)
        ..lineTo(x + 4, y + 8)
        ..lineTo(x + 2 - nghieng, cao)
        ..lineTo(x - 4 - nghieng, cao)
        ..close();
    }
    c.drawPath(p, _but);
    if (nuoc <= 0) return;
    // Mặt hồ: phủ lên ruộng khi vào chặng Hồ Thủy Liêm.
    c.drawRect(Rect.fromLTWH(0, y, rong, matDat), _but..color = m.nuoc.withValues(alpha: nuoc));
    final song = Paint()
      ..color = Colors.white.withValues(alpha: 0.55 * nuoc)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < (matDat - 8) / 11; i++) {
      for (var x = -(tg.cuon * (0.8 + i * 0.1)) % 70 - 70; x < rong; x += 70) {
        c.drawLine(Offset(x + i % 3 * 23, y + 8 + i * 11), Offset(x + i % 3 * 23 + 22, y + 8 + i * 11), song);
      }
    }
  }

  @override
  bool shouldRepaint(VeTheGioi old) => old.lanVe != lanVe || old.m != m;
}
