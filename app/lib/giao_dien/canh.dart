/// Bối cảnh Núi Cấm (Thất Sơn, An Giang) vẽ thủ tục - chuyển từ `web/game/canh-nui-cam.js`, chỉ kết cấu đá là ảnh (`assets/da.webp`).
/// Lớp (xa -> gần): bầu trời, mặt trời/trăng, dãy Thất Sơn có tượng Phật trên đỉnh, mây, đồi rừng, hàng thốt nốt;
/// vách đá (chướng ngại), trái thốt nốt (vật phẩm), chim sáo (nhân vật), ruộng lúa (mặt đất).
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../loi/the_gioi.dart';
import 'chim.dart';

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
    this.pha = 0.3,
    this.bien = 0.9,
    this.nuoc = 0,
    this.suong = 0,
    this.chim,
    this.coChim = 1.15,
    this.gocThem = 0,
    this.lucNhat = const {},
    this.tRoi = 0,
  });

  final TheGioi tg;
  final BangMau m;

  /// Pha (radian) và biên độ (0..1) vỗ cánh, xem [veChimSao].
  final double pha, bien;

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
      veLongRung(canvas, o, tRoi);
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

  // Tượng Di Lặc ngồi trên đỉnh: bệ sen, thân áo rộng, vai tròn, đầu.
  static final _tuong = Path()
    ..addPolygon(const [Offset(-9, 0), Offset(-7.5, -3), Offset(7.5, -3), Offset(9, 0)], true)
    ..moveTo(-8, -3)
    ..cubicTo(-9.5, -7, -6.5, -8.5, -6, -10)
    ..cubicTo(-5.5, -13.5, -3, -14.5, 0, -14.5)
    ..cubicTo(3, -14.5, 5.5, -13.5, 6, -10)
    ..cubicTo(6.5, -8.5, 9.5, -7, 8, -3)
    ..close()
    ..addOval(Rect.fromCenter(center: const Offset(0, -17.2), width: 6.2, height: 6.8));

  void _veTuong(Canvas c, double x, double y) {
    c
      ..save()
      ..translate(x, y)
      ..drawPath(_tuong, _but..color = m.tuong)
      ..clipPath(_tuong)
      // Bên khuất sáng và nếp áo.
      ..drawRect(const Rect.fromLTWH(2.2, -22, 10, 22), _but..color = m.nuiXa.withValues(alpha: 0.45))
      ..drawArc(const Rect.fromLTWH(-5, -11, 10, 7), 0.3, 2.5, false, Paint()
        ..color = m.nuiXa.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8)
      ..restore();
  }

  // Mây: các khối gộp thành một hình nên không hiện vòng chồng nhau.
  void _veMay(Canvas c, double x, double y, double r) {
    final p = Path();
    for (final (dx, dy, k) in const [(-0.62, 0.02, 0.24), (-0.28, -0.12, 0.34), (0.14, -0.2, 0.42), (0.52, -0.06, 0.3), (0.82, 0.05, 0.19)]) {
      p.addOval(Rect.fromCircle(center: Offset(x + dx * r, y + dy * r), radius: k * r));
    }
    p.addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(x - 0.92 * r, y + 0.02 * r, x + 1.04 * r, y + 0.26 * r), Radius.circular(0.12 * r)));
    c.drawPath(p, _but..color = m.may);
  }

  // Cây thốt nốt: thân thẳng mảnh, tán lá quạt tròn - biểu tượng vùng Bảy Núi.
  static final _tan = () {
    final p = Path();
    // Mỗi lá là một quạt tròn có khía, cuống ngắn, xoè quanh ngọn.
    for (var i = 0; i < 11; i++) {
      final g = pi * (0.93 + i * 0.114), dai = 12.5 - (i - 5).abs() * 0.35;
      final o = Offset(cos(g), sin(g)) * 4.5;
      p.moveTo(o.dx * 0.2, o.dy * 0.2);
      for (var k = 0; k <= 8; k++) {
        final gg = g - 0.5 + k * 0.125, r = k.isEven ? dai - 4.5 : dai - 7;
        p.lineTo(o.dx + cos(gg) * r, o.dy + sin(gg) * r);
      }
      p.close();
    }
    return p..addOval(Rect.fromCircle(center: Offset.zero, radius: 3.6));
  }();

  void _veCay(Canvas c, double x, double dayY, double cao) {
    c
      ..save()
      ..translate(x, dayY - cao)
      // Thân phình ở gốc.
      ..drawPath(
          Path()
            ..moveTo(-1.1, 0)
            ..lineTo(1.1, 0)
            ..quadraticBezierTo(1.3, cao * 0.7, 2.6, cao)
            ..lineTo(-2.6, cao)
            ..quadraticBezierTo(-1.3, cao * 0.7, -1.1, 0)
            ..close(),
          _but..color = m.thotNot)
      ..drawPath(_tan, _but)
      ..restore();
  }

  // Vách đã ghi sẵn thành ảnh véc-tơ: mỗi khung hình chỉ dời và phát lại, không dựng lại đường nét.
  static final _anh = Expando<(BangMau, double, bool, ui.Picture)>();

  /// Kết cấu đá xám, nhuộm theo bảng màu lúc vẽ. Chưa nạp xong (hoặc nạp lỗi) thì vách là màu trơn có khe nứt.
  static ui.Image? _daXam;
  static Future<void>? _luotNap;

  static Future<void> napDa() => _luotNap ??= () async {
        try {
          final d = await rootBundle.load('assets/da.webp');
          final b = await ui.instantiateImageCodec(d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
          _daXam = (await b.getNextFrame()).image;
        } on Object catch (e) {
          debugPrint('Không nạp được kết cấu đá: $e');
        }
      }();

  ui.Picture _anhVach(VachDa v, double tren, double hDuoi) {
    final coDa = _daXam != null;
    if (_anh[v] case (final b, final t, final d, final a) when b == m && t == tren && d == coDa) return a;
    final ghi = ui.PictureRecorder();
    final c = Canvas(ghi);
    if (v.caoTren + tren > 0) _veVach(c, v.caoTren, v.caoTren + tren, true, v.hat);
    _veVach(c, v.dinhDuoi, hDuoi, false, v.hat ^ 0x5bd1e995);
    final a = ghi.endRecording();
    _anh[v] = (m, tren, coDa, a);
    return a;
  }

  /// Một khối đá, vẽ từ miệng khe (y = [mieng]) đi xa khe một đoạn [h]. Khối luôn phủ kín khung va chạm (sai tối đa 4 px,
  /// đúng biên tha lỗi) và chỉ phình RA NGOÀI khung: chim không bao giờ va vào chỗ trông như trống.
  void _veVach(Canvas c, double mieng, double h, bool laTren, int hat) {
    final r = taoNgauNhien(hat);
    const w = VachDa.rong;
    c
      ..save()
      ..translate(0, mieng);
    if (laTren) c.scale(1, -1); // từ đây +y luôn là hướng xa khe
    final cao = h + 6;

    // Mép đá: tổng ba sóng lệch pha, luôn nằm trong 0..1, nhân với độ phình tăng dần khi xa khe.
    List<Offset> mep(double goc, int huong) {
      final p1 = r() * 2 * pi, p2 = r() * 2 * pi, p3 = r() * 2 * pi;
      return [
        for (var y = 4.0; y < cao + 7; y += 7)
          Offset(goc + huong * (3 + 11 * min(1.0, y / 130)) * (0.5 + 0.27 * sin(y / 41 + p1) + 0.15 * sin(y / 17 + p2) + 0.08 * sin(y / 7.5 + p3)), y),
      ];
    }

    final trai = mep(1.5, -1), phai = mep(w - 1.5, 1);
    final than = Path()..moveTo(3, 0);
    void men(Iterable<Offset> ds) {
      Offset? truoc;
      for (final o in ds) {
        if (truoc != null) than.quadraticBezierTo(truoc.dx, truoc.dy, (truoc.dx + o.dx) / 2, (truoc.dy + o.dy) / 2);
        truoc = o;
      }
      than.lineTo(truoc!.dx, truoc.dy);
    }

    than
      ..lineTo(w - 3, 0)
      ..lineTo(phai.first.dx, phai.first.dy);
    men(phai);
    than.lineTo(trai.last.dx, trai.last.dy);
    men(trai.reversed);
    than.close();

    final khung = Rect.fromLTRB(-16, 0, w + 16, cao);
    final da = _daXam;
    c
      ..save()
      ..clipPath(than);
    if (da == null) {
      c.drawRect(khung, _but..color = m.da);
    } else {
      // Ảnh 384 điểm trải trên 96 đơn vị, phủ trọn bề ngang vách để không lộ trục đối xứng; khối trên lật ảnh lại để sáng vẫn từ phía trên xuống.
      const k = 0.25;
      final toi = Color.lerp(m.daToi, m.da, 0.15)!, sang = Color.lerp(m.daSang, Colors.white, 0.1)!;
      final mt = Matrix4.translationValues(-16 - r() * 12, r() * 400, 0)..scaleByDouble(k, laTren ? -k : k, 1, 1);
      c.drawRect(
        khung,
        Paint()
          ..shader = ui.ImageShader(da, TileMode.mirror, TileMode.mirror, mt.storage, filterQuality: FilterQuality.low)
          ..colorFilter = ColorFilter.matrix(<double>[
            sang.r - toi.r, 0, 0, 0, toi.r * 255, //
            sang.g - toi.g, 0, 0, 0, toi.g * 255,
            sang.b - toi.b, 0, 0, 0, toi.b * 255,
            0, 0, 0, 0, 255,
          ]),
      );
    }

    // Thớ ngang và khe nứt dọc: nét tối kèm nét hứng sáng ở cạnh dưới, gom thành hai đường để vẽ hai lần là xong.
    final nutToi = Path(), nutSang = Path();
    final lech = laTren ? -1.6 : 1.6;
    for (var y = 24 + r() * 16; y < cao; y += 26 + r() * 34) {
      final q = (r() - 0.5) * 10, n = (r() - 0.5) * 7;
      // Thớ không chạy hết bề ngang: chừa một đoạn ở một bên cho tự nhiên.
      final x0 = r() < 0.4 ? 8 + r() * 14 : -14.0, x1 = x0 < 0 && r() < 0.5 ? w - 20 + r() * 12 : w + 14;
      for (final (p, l) in [(nutToi, 0.0), (nutSang, lech)]) {
        p
          ..moveTo(x0, y + l)
          ..quadraticBezierTo(x0 + (x1 - x0) * 0.3, y + q + l, x0 + (x1 - x0) * 0.55, y + n + l)
          ..quadraticBezierTo(x0 + (x1 - x0) * 0.8, y + n - q * 0.5 + l, x1, y + q * 0.6 + l);
      }
      if (r() < 0.7) {
        final x = 8 + r() * (w - 16), d = 12 + r() * 22, g = (r() - 0.5) * 9;
        for (final (p, l) in [(nutToi, 0.0), (nutSang, 1.3)]) {
          p
            ..moveTo(x + l, y)
            ..quadraticBezierTo(x + g + l, y + d * 0.4, x + g * 0.3 + l, y + d * 0.65)
            ..quadraticBezierTo(x - g * 0.3 + l, y + d * 0.85, x + g * 0.5 + l, y + d);
        }
      }
    }
    Paint net(Color mau, double day) => Paint()
      ..color = mau
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = day;
    c
      ..drawPath(nutSang, net(m.daSang.withValues(alpha: 0.75), 1.1))
      ..drawPath(nutToi, net(Color.lerp(m.daToi, Colors.black, 0.35)!.withValues(alpha: 0.75), 1.6))
      // Khối tròn: trái hứng sáng, phải khuất; sát miệng khe tối đi vì có thảm cỏ che.
      ..drawRect(
          khung,
          Paint()
            ..shader = ui.Gradient.linear(const Offset(-12, 0), const Offset(w + 12, 0), [
              m.daSang.withValues(alpha: 0.5), m.daSang.withValues(alpha: 0), const Color(0x00000000), const Color(0x80101018), //
            ], const [0, 0.34, 0.55, 1]))
      ..drawRect(khung, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 30), const [Color(0x70100C08), Color(0x00100C08)]));

    // Mảng rêu bám mép.
    final reuNhat = Color.lerp(m.reu, m.daSang, 0.3)!, reuToi = Color.lerp(m.reu, Colors.black, 0.32)!;
    final mang = Path();
    for (var i = 0; i < 2 + h ~/ 70; i++) {
      final o = Offset(r() < 0.5 ? -3 + r() * 12 : w - 9 + r() * 12, 26 + r() * max(1.0, h - 26));
      for (var k = 0; k < 6; k++) {
        mang.addOval(Rect.fromCircle(center: o + Offset((r() - 0.5) * 13, (r() - 0.5) * 11), radius: 1.3 + r() * 2.6));
      }
    }
    c
      ..drawPath(mang, _but..color = m.reu.withValues(alpha: 0.85))
      ..restore();

    if (laTren) {
      // Dây leo bò trên thân đá, lá so le.
      final day = Path(), la = Path();
      for (final x0 in [5 + r() * 7, w * 0.5 + (r() - 0.5) * 12, w - 12 + r() * 7]) {
        final dai = min(h, 26 + r() * 44), q = (r() - 0.5) * 16;
        day
          ..moveTo(x0, 4)
          ..quadraticBezierTo(x0 + q, dai * 0.5, x0, dai);
        for (var y = 12.0, i = 0; y < dai; y += 5.5, i++) {
          final t = y / dai, x = x0 + q * 2 * t * (1 - t), g = i.isEven ? 1.0 : -1.0;
          la
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 2.5 * g, y + 4.5, x + 6.5 * g, y + 2)
            ..quadraticBezierTo(x + 5 * g, y - 2.5, x, y)
            ..close();
        }
      }
      c
        ..drawPath(day, net(reuToi, 1.5))
        ..drawPath(la, _but..color = m.reu);
    }

    // Thảm cỏ ở miệng khe: ba lớp, tua rủ về phía thân đá.
    for (final (mau, dy, k) in [(reuToi, 3.0, 1.0), (m.reu, 0.5, 0.75), (reuNhat, -0.5, 0.4)]) {
      final p = Path()
        ..moveTo(-1, dy)
        ..quadraticBezierTo(w / 2, dy - 3, w + 1, dy);
      var x = w + 1.5;
      while (x > -1) {
        final b = min(x + 1.5, 4.5 + r() * 4);
        p.quadraticBezierTo(x + 0.6, dy + (9 + r() * 10) * k, x - b, dy + 4 * k);
        x -= b;
      }
      c.drawPath(p..close(), _but..color = mau);
    }
    if (!laTren) {
      // Lá cỏ mảnh và hoa dại trên mặt đá dưới.
      final co = Path(), coNhat = Path();
      for (var i = 0; i < 13; i++) {
        final x = 2 + r() * (w - 4), l = 4 + r() * 6, q = (r() - 0.5) * 8;
        (i.isEven ? co : coNhat)
          ..moveTo(x - 1, 1)
          ..quadraticBezierTo(x, -l * 0.6, x + q, -l)
          ..quadraticBezierTo(x + 1.5, -l * 0.5, x + 1.2, 1)
          ..close();
      }
      final canh = Path(), nhuy = Path();
      for (var i = 0; i < 3; i++) {
        final o = Offset(6 + (w - 12) * (i + r()) / 3, r() * 5);
        for (var k = 0; k < 5; k++) {
          canh.addOval(Rect.fromCircle(center: o + Offset.fromDirection(k * 2 * pi / 5, 2.2), radius: 1.8));
        }
        nhuy.addOval(Rect.fromCircle(center: o, radius: 1.3));
      }
      c
        ..drawPath(co, _but..color = m.reu)
        ..drawPath(coNhat, _but..color = reuNhat)
        ..drawPath(canh, _but..color = m.hoa)
        ..drawPath(nhuy, _but..color = const Color(0xFFF6C234));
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

  static final _anhTrai = () {
    final g = ui.PictureRecorder();
    final c = Canvas(g);
    const r = TraiThotNot.r;
    c
      ..drawCircle(Offset.zero, r + 6, Paint()..shader = ui.Gradient.radial(Offset.zero, r + 6, const [Color(0xB3FFEB96), Color(0x00FFEB96)], const [0.5, 1]))
      ..drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.radial(const Offset(-2.4, -2), r * 1.7, const [Color(0xFF8A5A78), Color(0xFF4A2A44), Color(0xFF1F1020)], const [0, 0.45, 1]))
      // Ánh cam ở đáy trái, nơi vỏ chín.
      ..drawArc(Rect.fromCircle(center: Offset.zero, radius: r - 1.1), 0.5, 1.7, false, Paint()
        ..color = const Color(0x99E08A3C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round)
      ..drawOval(const Rect.fromLTWH(-4.6, -3.4, 3.2, 2), Paint()..color = const Color(0x99FFFFFF));
    // Đài: các thuỳ xếp lợp, cuống ngắn.
    for (final (g0, mau) in const [(-0.95, Color(0xFF5E7A28)), (0.95, Color(0xFF5E7A28)), (-0.42, Color(0xFF7C9A35)), (0.42, Color(0xFF7C9A35)), (0.0, Color(0xFF98B548))]) {
      c
        ..save()
        ..translate(0, -r + 0.4)
        ..rotate(g0)
        ..drawPath(
            Path()
              ..moveTo(-2.4, -0.6)
              ..quadraticBezierTo(-2.6, 3, 0, 4.4)
              ..quadraticBezierTo(2.6, 3, 2.4, -0.6)
              ..close(),
            Paint()..color = mau)
        ..restore();
    }
    c.drawLine(const Offset(0, -r + 0.2), const Offset(0.8, -r - 2.8), Paint()
      ..color = const Color(0xFF5E7A28)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round);
    return g.endRecording();
  }();

  void _veTrai(Canvas c, double x, double y) {
    c
      ..save()
      ..translate(x, y + sin(tg.thoiGian * 4 + x * 0.05) * 2)
      ..drawPicture(_anhTrai)
      ..restore();
  }

  void _veChim(Canvas c, Offset o, double goc) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(goc);
    // Chớp mắt mỗi 3,4 giây.
    veChimSao(c, co: coChim, pha: pha, bien: bien, vien: m.vienChim, nhamMat: tRoi > 0 || (tg.thoiGian + 1) % 3.4 < 0.11);
    c.restore();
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
