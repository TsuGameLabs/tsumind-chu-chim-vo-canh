import 'dart:async';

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
  const ManChoi({super.key, this.hatGiong});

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
  bool _dangMoHop = false;
  late BangMau _mau;
  String? _bangChang;
  int _maBang = 0;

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
    _ticker.dispose();
    _lanVe.dispose();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  void _moi() {
    _tg = TheGioi(rong: _rongTheGioi, hatGiong: widget.hatGiong);
    _tamDung = false;
    _bangChang = null;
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
    if (_tamDung || _dangMoHop) return;
    final cotTruoc = tg.cot, traiTruoc = tg.trai;
    final sk = tg.tien(dt);
    _lanVe.value++;
    if (sk.isEmpty) return;
    final dv = DichVuGame.cua(context);
    for (final s in sk) {
      switch (s.loai) {
        case LoaiSuKien.nhatTrai:
          dv.phanHoi.dung();
        case LoaiSuKien.doiChang:
          _bangChang = 'Chặng ${s.chang! + 1} · ${dsChang[s.chang!].ten}';
          _maBang++;
        case LoaiSuKien.va:
          dv.phanHoi.sai();
          unawaited(_ketThuc());
        case LoaiSuKien.quaVach:
          break;
      }
    }
    if (tg.cot != cotTruoc || tg.trai != traiTruoc || _bangChang != null) setState(() {});
  }

  void _cham() {
    final tg = _tg;
    if (tg == null || _tamDung || _dangMoHop || tg.trangThai == TrangThai.roi) return;
    final batDau = tg.trangThai == TrangThai.cho;
    tg.vo();
    if (batDau) setState(() {});
  }

  Future<void> _ketThuc() async {
    final tg = _tg!;
    final dv = DichVuGame.cua(context);
    _dangMoHop = true;
    _dung();
    await Future<void>.delayed(dv.caiDat.thoiLuong(const Duration(milliseconds: 650), heThongGiam: MediaQuery.of(context).disableAnimations));
    if (!mounted) return;
    final kq = KetQuaLuot(diem: tg.diem, sao: saoTheoCot(tg.cot), giay: tg.thoiGian.round(), luot: tg.cot, ngay: DateTime.now());
    final moi = await dv.kyLuc.ghi(0, kq);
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

  Future<void> _moTamDung() async {
    final tg = _tg;
    if (tg == null || _dangMoHop || !tg.dangBay) return;
    setState(() => _tamDung = true);
    _dangMoHop = true;
    _dung();
    final chon = await moTamDung(context);
    _dangMoHop = false;
    if (!mounted) return;
    switch (chon) {
      case LuaChonTamDung.tiepTuc:
        setState(() => _tamDung = false);
        _chay();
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
    return TuTamDung(
      khiAn: () {
        if (dangBay && !_tamDung && !_dangMoHop) unawaited(_moTamDung());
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
                            khungCanh: _tg!.trangThai == TrangThai.bay ? (_tg!.thoiGian / 0.12).floor() : (_tg!.thoiGian / 0.2).floor(),
                            lanVe: lan,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SafeArea(child: _hud(_tg!)),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _hud(TheGioi tg) {
    final tt = Theme.of(context).textTheme;
    const bong = [Shadow(color: Color(0x99000000), blurRadius: 6, offset: Offset(0, 2))];
    final c = tg.c;
    final tiepTheo = tg.chang + 1 < dsChang.length ? dsChang[tg.chang + 1].tuCot : null;
    final tienDo = tiepTheo == null ? 1.0 : (tg.cot - c.tuCot) / (tiepTheo - c.tuCot);
    return Stack(
      children: [
        Positioned(
          left: 12,
          top: 8,
          child: _The(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Chặng ${tg.chang + 1} · ${c.ten}', style: tt.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: tienDo.clamp(0, 1),
                      minHeight: 5,
                      color: const Color(0xFFF6C234),
                      backgroundColor: Colors.white24,
                      semanticsLabel: 'Tiến độ chặng',
                      semanticsValue: '${(tienDo.clamp(0, 1) * 100).round()}',
                    ),
                  ),
                ),
              ],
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
                  Text(
                    '${tg.diem}',
                    style: tt.displayMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w900, shadows: bong, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                  if (tg.trai > 0)
                    Text('${tg.cot} vách · ${tg.trai} trái thốt nốt', style: tt.labelLarge?.copyWith(color: Colors.white, shadows: bong)),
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
                    Text('Mỗi chạm là một nhịp vỗ cánh', style: tt.bodySmall?.copyWith(color: Colors.white70)),
                  ],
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

class _The extends StatelessWidget {
  const _The({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: const Color(0x66000000), borderRadius: BorderRadius.circular(14)),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: child),
      );
}
