import 'package:flutter_test/flutter_test.dart';
import 'package:chu_chim_vo_canh/loi/the_gioi.dart';

/// Bay tự động: vỗ cánh khi chim xuống dưới tâm khe của vách gần nhất phía trước (chiến lược đơn giản, đủ qua chặng đầu).
List<SuKien> bayTuDong(TheGioi tg, double giay) {
  final sk = <SuKien>[];
  for (var t = 0.0; t < giay && tg.trangThai != TrangThai.roi; t += 1 / 60) {
    final truoc = tg.vach.where((v) => v.x + VachDa.rong >= tg.chimX - TheGioi.banKinhChim).firstOrNull;
    final dich = truoc == null ? TheGioi.cao / 2 : truoc.caoTren + truoc.khe * 0.62;
    if (tg.chimY > dich && tg.vanToc > -1) tg.vo();
    sk.addAll(tg.tien(1 / 60));
  }
  return sk;
}

void main() {
  test('chờ: chim nhấp nhô quanh giữa, không rơi, không sinh vách', () {
    final tg = TheGioi(hatGiong: 1)..tien(5);
    expect(tg.trangThai, TrangThai.cho);
    expect((tg.chimY - TheGioi.cao / 2).abs(), lessThanOrEqualTo(6.01));
    expect(tg.vach, isEmpty);
  });

  test('không vỗ thì rơi chạm ruộng: kết thúc, 0 điểm', () {
    final tg = TheGioi(hatGiong: 1)..vo();
    final sk = tg.tien(0.1);
    var tong = [...sk];
    for (var i = 0; i < 100 && tg.trangThai != TrangThai.roi; i++) {
      tong += tg.tien(0.1);
    }
    expect(tg.trangThai, TrangThai.roi);
    expect(tong.where((s) => s.loai == LoaiSuKien.va), hasLength(1));
    expect(tg.diem, 0);
    expect(tg.chimY + TheGioi.banKinhChim, greaterThanOrEqualTo(TheGioi.cao - TheGioi.matDat));
  });

  test('vỗ cánh đặt vận tốc lên theo chặng; trần -50', () {
    final tg = TheGioi(hatGiong: 1)..vo();
    expect(tg.vanToc, dsChang[0].lucVo);
    for (var i = 0; i < 200; i++) {
      tg
        ..vo()
        ..tien(1 / 60);
    }
    expect(tg.chimY, greaterThanOrEqualTo(-50));
  });

  test('vách sinh theo nhịp chặng và trôi sang trái', () {
    final tg = TheGioi(hatGiong: 2)..vo();
    // Giữ chim lơ lửng trong lúc chờ vách đầu tiên.
    for (var t = 0.0; t < dsChang[0].msSinh / 1000 + 0.02; t += 1 / 60) {
      if (tg.chimY > TheGioi.cao / 2) tg.vo();
      tg.tien(1 / 60);
    }
    expect(tg.vach, hasLength(1));
    final x0 = tg.vach.first.x;
    tg.tien(0.05);
    expect(tg.vach.first.x, lessThan(x0));
    expect(tg.vach.first.khe, dsChang[0].khe);
  });

  test('bay tự động qua nhiều vách: cột tăng, đổi chặng, điểm = cột + 2 x trái', () {
    final tg = TheGioi(hatGiong: 3, rong: 360)..vo();
    final sk = bayTuDong(tg, 60);
    expect(tg.cot, greaterThanOrEqualTo(5), reason: 'chiến lược tự động phải qua chặng 1');
    expect(sk.where((s) => s.loai == LoaiSuKien.quaVach), hasLength(tg.cot));
    expect(sk.any((s) => s.loai == LoaiSuKien.doiChang && s.chang == 1), isTrue);
    expect(tg.chang, changTheoCot(tg.cot));
    expect(tg.diem, tg.cot + tg.trai * 2);
  });

  test('bước cố định: kết quả không phụ thuộc cỡ khung hình', () {
    final a = TheGioi(hatGiong: 9)..vo();
    final b = TheGioi(hatGiong: 9)..vo();
    for (var i = 0; i < 120; i++) {
      a.tien(1 / 120);
    }
    for (var i = 0; i < 60; i++) {
      b.tien(1 / 60);
    }
    expect(a.chimY, closeTo(b.chimY, 1e-9));
    expect(a.cuon, closeTo(b.cuon, 1e-9));
  });

  test('khung giật dài bị cắt 0,1 giây: chim không xuyên vách', () {
    final tg = TheGioi(hatGiong: 1)..vo();
    final y0 = tg.chimY;
    tg.tien(5);
    expect(tg.thoiGian, closeTo(0.1, 1e-6));
    // 0,1 giây sau một nhịp vỗ: chim đã bay lên, chưa tới đỉnh nhịp.
    expect(tg.chimY, lessThan(y0));
    expect(tg.vanToc, lessThan(0));
  });

  test('va chạm tròn - chữ nhật có biên tha lỗi 4 px', () {
    // Chạm mép trái chữ nhật đúng 1 px: nằm trong vùng tha lỗi -> không va.
    expect(TheGioi.vaTronChuNhat(-9, 50, 10, 0, 0, 52, 100), isFalse);
    expect(TheGioi.vaTronChuNhat(-5, 50, 10, 0, 0, 52, 100), isTrue);
    expect(TheGioi.vaTronChuNhat(26, 50, 10, 0, 0, 52, 100), isTrue);
  });

  test('chặng và sao theo số vách', () {
    expect([0, 3, 4, 9, 15, 22, 31, 99].map(changTheoCot), [0, 0, 1, 2, 3, 4, 5, 5]);
    expect([0, 3, 4, 14, 15, 30, 31].map(saoTheoCot), [0, 0, 1, 1, 2, 2, 3]);
  });

  test('màn rộng: thế giới rộng hơn, tối thiểu 320', () {
    expect(TheGioi(rong: 200).rong, 320);
    expect(TheGioi(rong: 1000).rong, 1000);
  });

  test('không bay vòng qua phía trên vách trên', () {
    final tg = TheGioi(hatGiong: 1)..vo();
    tg.vach.add(VachDa(x: tg.chimX - 10, caoTren: 100, khe: 120, hat: 1, soThuTu: 1));
    tg
      ..chimY = -40
      ..vanToc = 0;
    final sk = tg.tien(1 / 60);
    expect(sk.any((s) => s.loai == LoaiSuKien.va), isTrue);
  });

  test('bay tập: vào thẳng chặng, điểm bắt đầu từ 0, vẫn lên chặng kế', () {
    final tg = TheGioi(hatGiong: 2, changDau: 3);
    expect(tg.chang, 3);
    expect(tg.diem, 0);
    expect(tg.c.khe, dsChang[3].khe);
    tg.cot = dsChang[4].tuCot;
    expect(tg.cotDaQua, dsChang[4].tuCot - dsChang[3].tuCot);
  });
}
