import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/the_gioi.dart';
import 'canh.dart';
import 'tuy_chon.dart';

/// Màn bay: toàn màn hình, chạm bất kỳ đâu để vỗ cánh. Vòng lặp bằng `Ticker` (đồng bộ vsync 60/90/120 Hz), vật lý bước
/// cố định trong `TheGioi`, vẽ một `CustomPainter` - không widget nào dựng lại theo khung ngoài lớp vẽ và điểm số.
class ManChoi extends StatefulWidget {
  const ManChoi({super.key, this.hatGiong, this.changDau = 0});

  /// Bay tập từ chặng này (0: bay bình thường từ chân núi).
  final int changDau;

  /// Cho test: cố định chuỗi vách đá.
  final int? hatGiong;

  @override
  State<ManChoi> createState() => _ManChoiState();
}

class _ManChoiState extends State<ManChoi> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tic);
  TheGioi? _tg;
  double _rongTheGioi = 320;
  Duration _lanTruoc = Duration.zero;
  final _lanVe = ValueNotifier<int>(0);
  bool _tamDung = false;

  /// Đếm ngược 3-2-1 trước khi bay tiếp để người chơi kịp đặt tay; 0 là không đếm.
  int _demNguoc = 0;
  Timer? _henDem;
  bool _dangMoHop = false;

  /// Lượt ghi kỷ lục của ván này; `null` là chưa ghi.
  Future<bool>? _luotGhi;
  late BangMau _mau;
  String? _bangChang;
  int _maBang = 0;
  final Map<TraiThotNot, double> _lucNhat = {};

  /// Pha vỗ cánh (radian), giây từ lúc va, độ hiện mặt hồ và sương.
  double _pha = 0, _bien = 0.7, _tRoi = 0, _nuoc = 0, _suong = 0;

  @override
  void initState() {
    super.initState();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mau = TuyChon.cua(DichVuGame.cua(context).noi).bangMau(DateTime.now());
  }

  @override
  void dispose() {
    _henDem?.cancel();
    _ticker.dispose();
    _lanVe.dispose();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void _moi() {
    _tg = TheGioi(rong: _rongTheGioi, hatGiong: widget.hatGiong, changDau: widget.changDau);
    _luotGhi = null;
    _tamDung = false;
    _bangChang = null;
    _lucNhat.clear();
    _pha = _tRoi = _nuoc = _suong = 0;
    _bien = 0.7;
    _chay();
  }

  /// Vòng lặp chỉ chạy khi cần vẽ: dừng hẳn lúc tạm dừng/mở hộp thoại để không tốn pin.
  void _chay() {
    _lanTruoc = Duration.zero;
    if (!_ticker.isActive) unawaited(_ticker.start());
  }

  void _dung() {
    if (_ticker.isActive) _ticker.stop();
  }

  void _tic(Duration bayGio) {
    final tg = _tg;
    if (tg == null) return;
    final dt = _lanTruoc == Duration.zero ? 0.0 : (bayGio - _lanTruoc).inMicroseconds / 1e6;
    _lanTruoc = bayGio;
    if (tg.trangThai == TrangThai.roi) {
      // Vừa va: chim rơi xoay một nhịp trước khi hiện kết quả.
      _tRoi += dt;
      _lanVe.value++;
      return;
    }
    if (_tamDung || _dangMoHop) return;
    // Vỗ nhanh, sải rộng lúc bay lên; dang cánh lượn lúc rơi.
    final len = tg.dangBay && tg.vanToc < 0.5;
    _bien += ((len ? 1 : (tg.dangBay ? 0.25 : 0.8)) - _bien) * min(1, dt * 14);
    _pha += dt * (len ? 30 : (tg.dangBay ? 8 : 13));
    double toi(double a, double b) => a + (b - a) * min(1, dt * 1.6);
    _nuoc = toi(_nuoc, tg.chang == 1 ? 1 : 0);
    _suong = toi(_suong, const [0.0, 0.0, 0.0, 0.25, 1.0, 0.4][tg.chang]);
    final cotTruoc = tg.cot, traiTruoc = tg.trai;
    final sk = tg.tien(dt);
    _lanVe.value++;
    if (sk.isEmpty) return;
    final dv = DichVuGame.cua(context);
    for (final s in sk) {
      switch (s.loai) {
        case LoaiSuKien.nhatTrai:
          if (dv.caiDat.rung) unawaited(HapticFeedback.lightImpact());
          dv.phanHoi.tieng(Tieng.nhat);
          for (final v in tg.vach) {
            if (v.trai case final t? when t.nhat) _lucNhat.putIfAbsent(t, () => tg.thoiGian);
          }
        case LoaiSuKien.doiChang:
          _bangChang = 'Chặng ${s.chang! + 1} · ${dsChang[s.chang!].ten}';
          _maBang++;
        case LoaiSuKien.va:
          if (dv.caiDat.rung) unawaited(HapticFeedback.mediumImpact());
          dv.phanHoi.tieng(Tieng.va);
          unawaited(_ketThuc());
        case LoaiSuKien.quaVach:
          dv.phanHoi.tieng(Tieng.cham);
      }
    }
    if (tg.cot != cotTruoc || tg.trai != traiTruoc || _bangChang != null) setState(() {});
  }

  void _cham() {
    final tg = _tg;
    if (tg == null || _tamDung || _dangMoHop || tg.trangThai == TrangThai.roi) return;
    final batDau = tg.trangThai == TrangThai.cho;
    tg.vo();
    DichVuGame.cua(context).phanHoi.tieng(Tieng.canh);
    _pha = 0.4; // mỗi chạm là một nhịp đập xuống mới
    if (batDau) setState(() {});
  }

  KetQuaLuot _ketQua(TheGioi tg) =>
      KetQuaLuot(diem: tg.diem, sao: saoTheoCot(tg.cot), giay: tg.thoiGian.round(), luot: tg.cot, ngay: DateTime.now());

  /// Ghi kỷ lục của lượt bay này, mỗi lượt đúng một lần.
  Future<bool> _ghiKyLuc(TheGioi tg) => _luotGhi ??= DichVuGame.cua(context).kyLuc.ghi(0, _ketQua(tg));

  /// Màn khoá cập nhật sắp hiện giữa lúc bay: điểm đang có được tính. Bay tập thì không.
  Future<void> _ghiTruocKhoa() async {
    final tg = _tg;
    if (tg != null && tg.trangThai != TrangThai.cho && widget.changDau == 0) await _ghiKyLuc(tg);
  }

  Future<void> _ketThuc() async {
    final tg = _tg!;
    final dv = DichVuGame.cua(context);
    _dangMoHop = true;
    await Future<void>.delayed(dv.caiDat.thoiLuong(const Duration(milliseconds: 650), heThongGiam: MediaQuery.of(context).disableAnimations));
    _dung();
    if (!mounted) return;
    if (widget.changDau > 0) {
      final chon = await moKetQua(
        context,
        tieuDe: 'Bay tập · ${dsChang[widget.changDau].ten}',
        sao: null,
        soLieu: [
          ('Vách đá vượt qua', '${tg.cotDaQua}'),
          ('Trái thốt nốt', '${tg.trai}'),
          ('Chặng xa nhất', '${tg.chang + 1} · ${tg.c.ten}'),
          ('Kỷ lục', 'không tính khi bay tập'),
        ],
      );
      _dangMoHop = false;
      if (!mounted) return;
      chon == LuaChonKetQua.veManChinh ? Navigator.of(context).pop() : setState(_moi);
      return;
    }
    if (saoTheoCot(tg.cot) > 0) dv.phanHoi.thang();
    final kq = _ketQua(tg);
    final moi = await _ghiKyLuc(tg);
    if (!mounted) return;
    final chon = await moKetQua(
      context,
      tieuDe: 'Chim sáo đã va vách đá!',
      sao: kq.sao,
      kyLucMoi: moi,
      coCapTiep: false,
      soLieu: [
        ('Điểm', '${tg.diem}'),
        ('Vách đá vượt qua', '${tg.cot}'),
        ('Trái thốt nốt (+2)', '${tg.trai}'),
        ('Chặng xa nhất', '${tg.chang + 1} · ${tg.c.ten}'),
        if (dv.kyLuc.tot(0) case final t?) ('Kỷ lục', '${t.diem} điểm'),
      ],
    );
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonKetQua.choiLai:
      case LuaChonKetQua.capTiep:
        setState(_moi);
      case LuaChonKetQua.veManChinh:
        Navigator.of(context).pop();
    }
  }

  /// Đếm 3-2-1 rồi mới cho chim bay tiếp; rời app giữa lúc đếm thì quay lại tạm dừng.
  void _bayTiep() {
    setState(() => _demNguoc = 3);
    DichVuGame.cua(context).phanHoi.tieng(Tieng.cham);
    _henDem?.cancel();
    _henDem = Timer.periodic(const Duration(milliseconds: 650), (h) {
      if (!mounted) return h.cancel();
      setState(() => _demNguoc--);
      if (_demNguoc > 0) {
        DichVuGame.cua(context).phanHoi.tieng(Tieng.cham);
        return;
      }
      h.cancel();
      _tamDung = false;
      _tg?.vo(); // mở đầu bằng một nhịp vỗ, chim không rơi hẫng
      _pha = 0.4;
      _chay();
    });
  }

  Future<void> _moTamDung() async {
    final tg = _tg;
    if (tg == null || _dangMoHop || !tg.dangBay) return;
    _henDem?.cancel();
    setState(() {
      _tamDung = true;
      _demNguoc = 0;
    });
    _dangMoHop = true;
    _dung();
    final chon = await moTamDung(context);
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonTamDung.tiepTuc:
        _bayTiep();
      case LuaChonTamDung.choiLai:
        setState(_moi);
      case LuaChonTamDung.veManChinh:
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tg = _tg;
    final dangBay = tg?.dangBay ?? false;
    return GiuVan(
      ban: tg != null && tg.trangThai != TrangThai.cho,
      ghi: _ghiTruocKhoa,
      child: TuTamDung(
        khiAn: () {
          if (dangBay && (!_tamDung || _demNguoc > 0) && !_dangMoHop) unawaited(_moTamDung());
        },
        child: PopScope(
          canPop: !dangBay,
          onPopInvokedWithResult: (daPop, _) {
            if (!daPop) unawaited(_moTamDung());
          },
          child: Scaffold(
            backgroundColor: _mau.troiTren,
            body: LayoutBuilder(builder: (context, k) {
              final rong = TheGioi.cao * k.maxWidth / k.maxHeight;
              if (_tg == null || (rong - _rongTheGioi).abs() > 1 && _tg!.trangThai == TrangThai.cho) {
                _rongTheGioi = rong;
                _moi();
              }
              return Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => _cham(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Semantics(
                      label: 'Bầu trời Núi Cấm. Chạm màn hình để chim sáo vỗ cánh',
                      child: RepaintBoundary(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _lanVe,
                          builder: (context, lan, _) => CustomPaint(
                            painter: VeTheGioi(
                              tg: _tg!,
                              m: _mau,
                              pha: _pha,
                              bien: _bien,
                              nuoc: _nuoc,
                              suong: _suong,
                              lucNhat: _lucNhat,
                              tRoi: _tRoi,
                              lanVe: lan,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SafeArea(child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.4, child: Builder(builder: (_) => _hud(_tg!)))),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _hud(TheGioi tg) {
    final tt = Theme.of(context).textTheme;
    const bong = [Shadow(color: Color(0x99000000), blurRadius: 6, offset: Offset(0, 2))];
    return Stack(
      children: [
        Positioned(
          left: 12,
          top: 8,
          child: _The(
            child: Semantics(
              label: 'Chặng ${tg.chang + 1} trên ${dsChang.length}, ${tg.c.ten}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(tg.c.ten, style: tt.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  SizedBox(width: 124, height: 14, child: CustomPaint(painter: VeDuongLenNui(tg.cot))),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 4,
          top: 0,
          child: IconButton(
            tooltip: 'Tạm dừng',
            onPressed: tg.dangBay ? _moTamDung : null,
            icon: const Icon(Icons.pause_circle_filled_rounded, size: 36, color: Colors.white, shadows: bong),
          ),
        ),
        Align(
          alignment: const Alignment(0, -0.78),
          child: Semantics(
            liveRegion: true,
            label: '${tg.diem} điểm',
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Chữ trắng viền đen: đọc được trên mọi cảnh trời.
                  Stack(children: [
                    for (final vien in const [true, false])
                      Text(
                        '${tg.diem}',
                        style: TextStyle(
                          fontSize: 60,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          foreground: Paint()
                            ..color = vien ? const Color(0xFF1D2430) : Colors.white
                            ..style = vien ? PaintingStyle.stroke : PaintingStyle.fill
                            ..strokeWidth = 8
                            ..strokeJoin = StrokeJoin.round,
                        ),
                      ),
                  ]),
                  if (tg.trai > 0)
                    _The(child: Text('${tg.cotDaQua} vách · ${tg.trai} trái thốt nốt', style: tt.labelLarge?.copyWith(color: Colors.white))),
                ],
              ),
            ),
          ),
        ),
        if (tg.trangThai == TrangThai.cho)
          Align(
            alignment: const Alignment(0, 0.45),
            child: IgnorePointer(
              child: _The(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.touch_app_rounded, color: Colors.white, size: 36),
                    const SizedBox(height: 6),
                    Text('Chạm để bay', style: tt.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                    Text(widget.changDau > 0 ? 'Bay tập · ${tg.c.ten}' : 'Mỗi chạm là một nhịp vỗ cánh', style: tt.bodyMedium?.copyWith(color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        if (_demNguoc > 0)
          Align(
            alignment: const Alignment(0, -0.2),
            child: IgnorePointer(
              child: Semantics(
                liveRegion: true,
                label: 'Bay tiếp sau $_demNguoc',
                excludeSemantics: true,
                child: Container(
                  width: 132,
                  height: 132,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: const Color(0xD91D2430), shape: BoxShape.circle, border: Border.all(color: const Color(0xFFF6C234), width: 5)),
                  child: Text('$_demNguoc', textScaler: TextScaler.noScaling, style: const TextStyle(color: Colors.white, fontSize: 76, height: 1.1, fontWeight: FontWeight.w900)),
                ),
              ),
            ),
          ),
        if (_bangChang case final b?)
          Align(
            alignment: const Alignment(0, -0.35),
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                key: ValueKey(_maBang),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1800),
                onEnd: () {
                  if (mounted) setState(() => _bangChang = null);
                },
                builder: (context, t, child) => Opacity(opacity: t < 0.15 ? t / 0.15 : (t > 0.8 ? (1 - t) / 0.2 : 1), child: child),
                child: _The(
                  child: Text(b, style: tt.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Đường lên núi sáu chặng: chấm vàng là chặng đã tới, đoạn vàng là phần đã bay.
class VeDuongLenNui extends CustomPainter {
  VeDuongLenNui(this.cot);
  final int cot;

  @override
  void paint(Canvas canvas, Size s) {
    const vang = Color(0xFFF6C234), mo = Color(0x80FFFFFF);
    final n = dsChang.length, chang = changTheoCot(cot), buoc = (s.width - 12) / (n - 1), y = s.height / 2;
    final ke = chang + 1 < n ? (cot - dsChang[chang].tuCot) / (dsChang[chang + 1].tuCot - dsChang[chang].tuCot) : 0.0;
    final but = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(6, y), Offset(s.width - 6, y), but..color = mo)
      ..drawLine(Offset(6, y), Offset(6 + buoc * (chang + ke), y), but..color = vang);
    for (var i = 0; i < n; i++) {
      canvas.drawCircle(Offset(6 + i * buoc, y), i == chang ? 7 : 5, Paint()..color = i <= chang ? vang : const Color(0xFFC9CED6));
    }
  }

  @override
  bool shouldRepaint(VeDuongLenNui old) => old.cot != cot;
}

class _The extends StatelessWidget {
  const _The({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xB31D2430), borderRadius: BorderRadius.circular(14)),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: child),
      );
}
