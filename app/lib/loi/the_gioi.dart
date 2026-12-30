/// Thế giới Chú Chim Vỗ Cánh - Dart thuần, không phụ thuộc Flutter.
///
/// Giữ đúng số liệu bản web (`web/game/main.js` LEVEL_FLOW, `systems.js`, `entities.js`): đơn vị là điểm ảnh logic và
/// "khung" 1/60 giây. Chiều cao thế giới cố định 480; chiều rộng theo tỉ lệ màn (tối thiểu 320) để màn điện thoại dài
/// thấy xa hơn mà độ khó (khoảng cách, khe) không đổi.
library;

import 'dart:math';

class Chang {
  const Chang({
    required this.ten,
    required this.tuCot,
    required this.trongLuc,
    required this.lucVo,
    required this.tocDo,
    required this.msSinh,
    required this.khe,
  });

  final String ten;

  /// Số vách đã vượt để vào chặng này.
  final int tuCot;
  final double trongLuc;
  final double lucVo;
  final double tocDo;
  final int msSinh;
  final double khe;
}

/// Sáu chặng của bản web, tăng tốc và thu hẹp khe.
const dsChang = <Chang>[
  Chang(ten: 'Chân núi', tuCot: 0, trongLuc: 0.22, lucVo: -5.1, tocDo: 1.25, msSinh: 1850, khe: 156),
  Chang(ten: 'Hồ Thủy Liêm', tuCot: 4, trongLuc: 0.23, lucVo: -5.15, tocDo: 1.55, msSinh: 1720, khe: 146),
  Chang(ten: 'Rừng thốt nốt', tuCot: 9, trongLuc: 0.24, lucVo: -5.2, tocDo: 1.9, msSinh: 1580, khe: 132),
  Chang(ten: 'Vách đá', tuCot: 15, trongLuc: 0.25, lucVo: -5.25, tocDo: 2.25, msSinh: 1450, khe: 118),
  Chang(ten: 'Mây mù', tuCot: 22, trongLuc: 0.26, lucVo: -5.35, tocDo: 2.55, msSinh: 1320, khe: 106),
  Chang(ten: 'Vồ Bồ Hong', tuCot: 31, trongLuc: 0.27, lucVo: -5.45, tocDo: 2.85, msSinh: 1200, khe: 96),
];

int changTheoCot(int cot) {
  var i = 0;
  for (var k = 0; k < dsChang.length; k++) {
    if (cot >= dsChang[k].tuCot) i = k;
  }
  return i;
}

/// Sao của một lượt bay: qua chặng 1 (≥ 4 vách) một sao, tới Vách đá (≥ 15) hai sao, tới Vồ Bồ Hong (≥ 31) ba sao.
int saoTheoCot(int cot) => cot >= 31 ? 3 : (cot >= 15 ? 2 : (cot >= 4 ? 1 : 0));

class TraiThotNot {
  TraiThotNot({required this.dx, required this.y});

  /// Lệch ngang so với mép trái vách.
  final double dx;
  final double y;
  static const r = 7.0;
  bool nhat = false;
}

class VachDa {
  VachDa({required this.x, required this.caoTren, required this.khe, required this.hat, required this.soThuTu, this.trai});

  double x;
  final double caoTren;
  final double khe;
  final int hat;
  final int soThuTu;
  final TraiThotNot? trai;
  bool daQua = false;

  static const rong = 52.0;
  double get dinhDuoi => caoTren + khe;
}

enum TrangThai { cho, bay, roi }

enum LoaiSuKien { quaVach, nhatTrai, doiChang, va }

class SuKien {
  const SuKien(this.loai, {this.chang});
  final LoaiSuKien loai;
  final int? chang;
}

class TheGioi {
  TheGioi({double rong = 320, int? hatGiong, this.changDau = 0})
      : rong = max(320, rong),
        _r = Random(hatGiong) {
    chang = changDau;
    cot = dsChang[changDau].tuCot;
    chimY = cao / 2;
  }

  static const cao = 480.0;
  static const matDat = 40.0;
  static const banKinhChim = 10.0;

  /// Biên tha lỗi khi va vách (bản web: 4 px).
  static const thaLoi = 4.0;
  static const _buoc = 1 / 120;

  final double rong;

  /// Chặng bắt đầu; khác 0 là bay tập, không tính kỷ lục.
  final int changDau;
  final Random _r;

  double get chimX => rong * 0.3;
  late double chimY;
  double vanToc = 0;
  TrangThai trangThai = TrangThai.cho;
  final List<VachDa> vach = [];
  int cot = 0;
  int trai = 0;
  int chang = 0;

  /// Quãng nền đã cuộn (điểm ảnh) - cho các lớp thị sai.
  double cuon = 0;

  /// Thời gian đã trôi (giây) - cho hoạt ảnh vỗ cánh, trái nhấp nhô.
  double thoiGian = 0;
  double _msChoSinh = 0;
  int _soThuTuKe = 1;
  double _du = 0;

  /// Số vách vượt được trong lượt này (bay tập không tính các vách của chặng trước).
  int get cotDaQua => cot - dsChang[changDau].tuCot;
  int get diem => cotDaQua + trai * 2;
  Chang get c => dsChang[chang];
  bool get dangBay => trangThai == TrangThai.bay;

  /// Góc nghiêng của chim theo vận tốc (bản web: -0,9 tới 1,2 rad).
  double get gocChim => (vanToc * 0.06).clamp(-0.9, 1.2);

  /// Chạm màn: bắt đầu nếu đang chờ, vỗ cánh nếu đang bay.
  void vo() {
    if (trangThai == TrangThai.roi) return;
    trangThai = TrangThai.bay;
    vanToc = c.lucVo;
  }

  /// Tiến thời gian `giay` (đã chia bước cố định bên trong). Trả về các sự kiện xảy ra.
  List<SuKien> tien(double giay) {
    final sk = <SuKien>[];
    _du += min(giay, 0.1); // máy giật mạnh (vào nền) không làm chim xuyên vách
    while (_du >= _buoc) {
      _du -= _buoc;
      _buocMot(_buoc, sk);
      if (trangThai == TrangThai.roi) {
        _du = 0;
        break;
      }
    }
    return sk;
  }

  void _buocMot(double dt, List<SuKien> sk) {
    thoiGian += dt;
    final f = dt * 60;
    if (trangThai == TrangThai.cho) {
      cuon += 0.4 * f;
      chimY = cao / 2 + sin(thoiGian * 3) * 6;
      return;
    }
    if (trangThai == TrangThai.roi) return;
    cuon += c.tocDo * f;
    _msChoSinh += dt * 1000;
    if (_msChoSinh >= c.msSinh) {
      _msChoSinh = 0;
      _sinhVach();
    }
    for (final v in vach) {
      v.x -= c.tocDo * f;
    }
    vach.removeWhere((v) => v.x + VachDa.rong < -50);
    vanToc += c.trongLuc * f;
    chimY += vanToc * f;
    if (chimY < -50) {
      chimY = -50;
      vanToc = 0;
    }
    for (final v in vach) {
      if (!v.daQua && v.x + VachDa.rong < chimX) {
        v.daQua = true;
        cot++;
        sk.add(const SuKien(LoaiSuKien.quaVach));
        final moi = changTheoCot(cot);
        if (moi != chang) {
          chang = moi;
          sk.add(SuKien(LoaiSuKien.doiChang, chang: moi));
        }
      }
      final t = v.trai;
      if (t != null && !t.nhat) {
        final dx = chimX - (v.x + t.dx), dy = chimY - t.y;
        const rr = banKinhChim + TraiThotNot.r;
        if (dx * dx + dy * dy <= rr * rr) {
          t.nhat = true;
          trai++;
          sk.add(const SuKien(LoaiSuKien.nhatTrai));
        }
      }
    }
    if (_va()) {
      trangThai = TrangThai.roi;
      sk.add(const SuKien(LoaiSuKien.va));
    }
  }

  void _sinhVach() {
    final khe = c.khe;
    const tren = 20.0;
    final duoi = max(80.0, cao - matDat - khe - 20);
    final caoTren = (tren + _r.nextInt((duoi - tren).toInt() + 1)).toDouble();
    final soThuTu = _soThuTuKe++;
    TraiThotNot? t;
    if (soThuTu >= 3 && _r.nextDouble() < 0.45) {
      final khoangCach = c.tocDo * 60 * c.msSinh / 1000;
      final y = (caoTren + khe / 2 + (_r.nextDouble() - 0.5) * 80).clamp(40.0, cao - matDat - 40);
      t = TraiThotNot(dx: VachDa.rong + max(20, (khoangCach - VachDa.rong) / 2), y: y);
    }
    vach.add(VachDa(x: rong + 20, caoTren: caoTren, khe: khe, hat: _r.nextInt(1 << 30), soThuTu: soThuTu, trai: t));
  }

  static bool vaTronChuNhat(double cx, double cy, double r, double x, double y, double w, double h) {
    final x0 = x + thaLoi, y0 = y + thaLoi, w0 = max(0.0, w - thaLoi * 2), h0 = max(0.0, h - thaLoi * 2);
    final gx = cx.clamp(x0, x0 + w0), gy = cy.clamp(y0, y0 + h0);
    final dx = cx - gx, dy = cy - gy;
    return dx * dx + dy * dy <= r * r;
  }

  bool _va() {
    if (chimY + banKinhChim >= cao - matDat) return true;
    for (final v in vach) {
      // Vách trên kéo dài lên quá mép trên (trần -50): chim không bay vòng qua phía trên vách được (lỗ hổng của bản web,
      // ở đó bị khung vẽ che khuất).
      if (vaTronChuNhat(chimX, chimY, banKinhChim, v.x, -200, VachDa.rong, v.caoTren + 200)) return true;
      final hDuoi = max(40.0, cao - v.dinhDuoi - matDat);
      if (vaTronChuNhat(chimX, chimY, banKinhChim, v.x, v.dinhDuoi, VachDa.rong, hDuoi)) return true;
    }
    return false;
  }
}
