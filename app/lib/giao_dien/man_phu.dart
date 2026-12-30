import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/the_gioi.dart';
import 'canh.dart';
import 'man_choi.dart';
import 'tuy_chon.dart';

class ManChinh extends StatefulWidget {
  const ManChinh({super.key});

  @override
  State<ManChinh> createState() => _ManChinhState();
}

class _ManChinhState extends State<ManChinh> with SingleTickerProviderStateMixin {
  late final _mo = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));

  /// Cảnh nền: một vách đá thấp bên phải để thấy ngay luật chơi.
  final _tg = TheGioi()..vach.add(VachDa(x: 238, caoTren: -1000, khe: 1318, hat: 21, soThuTu: 1, trai: TraiThotNot(dx: 26, y: 270)));
  bool _daChay = false;

  static const _muc = Color(0xFF1D2430);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_daChay) return;
    _daChay = true;
    final giam = DichVuGame.cua(context).caiDat.giamChuyenDong || MediaQuery.of(context).disableAnimations;
    giam ? _mo.value = 1 : _mo.forward();
  }

  @override
  void dispose() {
    _mo.dispose();
    super.dispose();
  }

  Future<void> _sang(Widget man) async {
    DichVuGame.cua(context).phanHoi.cham();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => man));
    if (mounted) setState(() {});
  }

  /// Chim bay từ mép trái vào, lượn lên rồi giữ dáng dang cánh.
  Widget _canh(BangMau m) => ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _mo,
            builder: (context, _) {
              final t = _mo.value, e = Curves.easeOutCubic.transform(t);
        // Dừng ở chỗ tượng Phật trên Vồ Bồ Hong hiện trọn bên phải chim, không bị che.
              _tg.cuon = -640 + 150 * e;
              return CustomPaint(
                painter: VeTheGioi(
                  tg: _tg,
                  m: m,
                  lanVe: (t * 10000).round(),
                  chim: Offset(-40 + 158 * e, 262 - 26 * sin(e * pi * 1.5)),
                  coChim: 2.3,
                  gocThem: -0.12 - 0.2 * cos(e * pi * 1.5),
                  // Vỗ 7 nhịp, chậm dần, dừng ở tư thế sải cánh.
                  pha: Curves.easeOut.transform(t) * 14 * pi + 0.55,
                  bien: 1,
                ),
              );
            },
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final tot = dv.kyLuc.tot(0);
    final m = TuyChon.cua(dv.noi).bangMau(DateTime.now());
    final chuTroi = m.sao ? Colors.white : _muc;
    final noiDung = Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        for (final (nhan, bt, ham) in <(String, IconData, VoidCallback)>[
          ('Cách chơi', Icons.help_rounded, () => moHuongDan(context)),
          ('Cài đặt', Icons.settings_rounded, () => _sang(ManCaiDat(khiXoaTienDo: dv.kyLuc.xoaHet))),
          ('Giới thiệu', Icons.info_rounded, () => _sang(const ManGioiThieu())),
        ])
          IconButton(tooltip: nhan, onPressed: ham, icon: Icon(bt), color: chuTroi, constraints: const BoxConstraints(minWidth: 48, minHeight: 48)),
      ]),
      Semantics(
        header: true,
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: CustomPaint(
            painter: _VeMayTen(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(46, 26, 46, 30),
              child: Text(
                'Chú Chim\nVỗ Cánh',
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: TextStyle(fontSize: 38, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: _muc),
              ),
            ),
          ),
        ),
      ),
      const Spacer(),
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: Column(children: [
          if (tot != null) ...[
            DecoratedBox(
              decoration: BoxDecoration(color: const Color(0xD91D2430), borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text('Kỷ lục: ${tot.diem} điểm · ${tot.luot} vách đá', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 10),
          ],
          FilledButton.icon(
            onPressed: () => _sang(const ManChoi()),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF6C234),
              foregroundColor: _muc,
              minimumSize: const Size.fromHeight(66),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: _muc, width: 3)),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 34),
            label: const Text('Bay ngay', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: BienGo(nhan: 'Bay tập', bieuTuong: Icons.flag_rounded, khiCham: () => _sang(const ManBayTap()))),
            const SizedBox(width: 8),
            Expanded(child: BienGo(nhan: 'Cảnh sắc', bieuTuong: Icons.landscape_rounded, khiCham: () => _sang(const ManCanhSac()))),
            const SizedBox(width: 8),
            Expanded(child: BienGo(nhan: 'Kỷ lục', bieuTuong: Icons.emoji_events_rounded, khiCham: () => _sang(const ManKyLuc()))),
          ]),
        ]),
      ),
    ]);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (m.sao ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: m.troiTren,
        body: Stack(fit: StackFit.expand, children: [
          _canh(m),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, k) => CustomScrollView(slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: k.maxWidth > k.maxHeight ? Alignment.centerRight : Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 16), child: noiDung),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Đám mây đỡ tên game: luôn trắng để chữ đậm đọc được ở cả ba cảnh trời.
class _VeMayTen extends CustomPainter {
  const _VeMayTen();

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    var p = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.04, h * 0.3, w * 0.92, h * 0.62), Radius.circular(h * 0.31)));
    for (final (x, y, r) in const [(0.28, 0.4, 0.33), (0.55, 0.34, 0.34), (0.78, 0.46, 0.27)]) {
      p = Path.combine(PathOperation.union, p, Path()..addOval(Rect.fromCircle(center: Offset(w * x, h * y), radius: h * r)));
    }
    canvas
      ..drawPath(p.shift(const Offset(0, 5)), Paint()..color = const Color(0x331D2430))
      ..drawPath(p, Paint()..color = const Color(0xFFFDFEFF));
  }

  @override
  bool shouldRepaint(_VeMayTen old) => false;
}

/// Biển gỗ có vân: nút phụ.
class BienGo extends StatelessWidget {
  const BienGo({super.key, required this.nhan, required this.bieuTuong, required this.khiCham});
  final String nhan;
  final IconData bieuTuong;
  final VoidCallback khiCham;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF7A4B26), // chữ trắng 7:1
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFF4A2B12), width: 3)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: khiCham,
          child: CustomPaint(
            painter: const _VeVanGo(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(bieuTuong, color: Colors.white),
                      const SizedBox(height: 2),
                      Text(nhan, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _VeVanGo extends CustomPainter {
  const _VeVanGo();

  @override
  void paint(Canvas canvas, Size s) {
    final but = Paint()
      ..color = const Color(0x384A2B12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 1; i < 4; i++) {
      final y = s.height * i / 4;
      canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(s.width * 0.3, y + 6, s.width * 0.55, y)
            ..quadraticBezierTo(s.width * 0.8, y - 5, s.width, y + 2),
          but);
    }
  }

  @override
  bool shouldRepaint(_VeVanGo old) => false;
}

/// Bay tập: vào thẳng một chặng đã từng bay tới để luyện, không tính kỷ lục.
class ManBayTap extends StatelessWidget {
  const ManBayTap({super.key});

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final xaNhat = dv.kyLuc.top(0).fold(0, (m, k) => max(m, k.luot));
    final den = changTheoCot(xaNhat);
    final b = TuyChon.cua(dv.noi).bangMau(DateTime.now());
    final mau = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Bay tập')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: LayoutBuilder(builder: (context, k) {
              final cao = ((k.maxHeight - 24 - 10 * (dsChang.length - 1)) / dsChang.length).clamp(96.0, 150.0);
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: dsChang.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final c = dsChang[i];
                  final mo = i <= den;
                  final phu = mo ? (i == 0 ? 'Khởi động ở chân núi' : 'Nhanh ${(c.tocDo / dsChang[0].tocDo).toStringAsFixed(1).replaceAll('.', ',')} lần chặng đầu') : 'Bay qua ${c.tuCot} vách để mở';
                  final tg = TheGioi(rong: 900)
                    ..cuon = i * 260.0 - 300
                    ..vach.add(VachDa(x: 700, caoTren: 330 - c.khe, khe: c.khe, hat: 5 + i, soThuTu: 1));
                  return Semantics(
                    button: mo,
                    label: 'Chặng ${i + 1}, ${c.ten}. $phu',
                    excludeSemantics: true,
                    onTap: () => _cham(context, i, mo),
                    child: GestureDetector(
                      onTap: () => _cham(context, i, mo),
                      child: Container(
                        height: cao,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
                        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: mau.outline, width: 1.5)),
                        child: Stack(fit: StackFit.expand, children: [
                          FittedBox(
                            fit: BoxFit.cover,
                            alignment: const Alignment(1, 0.8),
                            child: SizedBox(
                              width: 900,
                              height: 480,
                              child: CustomPaint(painter: VeTheGioi(tg: tg, m: b, lanVe: 0, coChim: 2.4, chim: const Offset(590, 280), nuoc: i == 1 ? 1 : 0, suong: i == 4 ? 1 : 0)),
                            ),
                          ),
                          if (!mo) const ColoredBox(color: Color(0x8C1D2430)),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.all(10),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(color: const Color(0xD91D2430), borderRadius: BorderRadius.circular(12)),
                              child: MediaQuery.withClampedTextScaling(
                                maxScaleFactor: 1.2,
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(mo ? Icons.play_arrow_rounded : Icons.lock_rounded, color: mo ? const Color(0xFFF6C234) : Colors.white, size: 28),
                                  const SizedBox(width: 8),
                                  Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('${i + 1} · ${c.ten}', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                                    Text(phu, style: const TextStyle(color: Colors.white, fontSize: 13)),
                                  ]),
                                ]),
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  void _cham(BuildContext context, int i, bool mo) {
    if (!mo) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Bay qua ${dsChang[i].tuCot} vách trong một lượt để mở chặng này')));
      return;
    }
    DichVuGame.cua(context).phanHoi.cham();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManChoi(changDau: i)));
  }
}

class ManCanhSac extends StatefulWidget {
  const ManCanhSac({super.key});

  @override
  State<ManCanhSac> createState() => _ManCanhSacState();
}

class _ManCanhSacState extends State<ManCanhSac> {
  final _tg = TheGioi(rong: 420)
    ..cuon = -490
    ..vach.add(VachDa(x: 300, caoTren: 110, khe: 150, hat: 5, soThuTu: 1));

  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final tc = TuyChon.cua(dv.noi);
    final lucNay = bangMauTheoGio(DateTime.now());
    final ds = [
      (TuyChon.theoGio, 'Theo giờ', 'Lúc này: ${lucNay.ten}', lucNay),
      for (final b in dsBangMau) (b.id, b.ten, '', b),
    ];
    final mau = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Cảnh sắc')),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, k) {
          final soCot = k.maxWidth > k.maxHeight ? 4 : (k.maxWidth >= 600 ? 2 : 1);
          final soHang = ds.length ~/ soCot;
          final cao = ((k.maxHeight - 24 - 12 * (soHang - 1)) / soHang).clamp(140.0, 420.0);
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: soCot, mainAxisExtent: cao, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemCount: ds.length,
            itemBuilder: (context, i) {
              final (id, ten, phu, b) = ds[i];
              final chon = tc.canhSac == id;
              return Semantics(
                button: true,
                selected: chon,
                label: phu.isEmpty ? ten : '$ten. $phu',
                excludeSemantics: true,
                onTap: () => setState(() => tc.canhSac = id),
                child: GestureDetector(
                  onTap: () {
                    dv.phanHoi.cham();
                    setState(() => tc.canhSac = id);
                  },
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: chon ? const Color(0xFFF6C234) : mau.outline, width: chon ? 6 : 1.5)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(fit: StackFit.expand, children: [
                        FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(width: 420, height: 480, child: CustomPaint(painter: VeTheGioi(tg: _tg, m: b, lanVe: 0, coChim: 1.9))),
                        ),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Container(
                            margin: const EdgeInsets.all(14),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: const Color(0xD91D2430), borderRadius: BorderRadius.circular(12)),
                            child: MediaQuery.withClampedTextScaling(
                              maxScaleFactor: 1.3,
                              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(ten, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                                if (phu.isNotEmpty) Text(phu, style: const TextStyle(color: Colors.white, fontSize: 13)),
                              ]),
                            ),
                          ),
                        ),
                        if (chon)
                          const Positioned(top: 14, right: 14, child: CircleAvatar(backgroundColor: Color(0xFFF6C234), child: Icon(Icons.check_rounded, color: Color(0xFF1D2430)))),
                      ]),
                    ),
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class ManKyLuc extends StatefulWidget {
  const ManKyLuc({super.key});

  @override
  State<ManKyLuc> createState() => _ManKyLucState();
}

class _ManKyLucState extends State<ManKyLuc> {
  @override
  Widget build(BuildContext context) {
    final kl = DichVuGame.cua(context).kyLuc;
    final top = kl.top(0);
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kỷ lục'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManCaiDat(khiXoaTienDo: kl.xoaHet)));
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: top.isEmpty
          ? Center(child: Text('Chưa có lượt bay nào', style: tt.bodyLarge))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _DuongNui(xaNhat: top.map((r) => r.luot).reduce(max)),
                const SizedBox(height: 12),
                for (final (k, r) in top.indexed)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('${k + 1}')),
                      title: Text('${r.diem} điểm', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${r.luot} vách đá · chặng ${changTheoCot(r.luot) + 1} · '
                        '${r.ngay.day.toString().padLeft(2, '0')}/${r.ngay.month.toString().padLeft(2, '0')}/${r.ngay.year}',
                      ),
                      trailing: HangSao(sao: r.sao, co: 18),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Đường lên Vồ Bồ Hong: sáu trạm theo số vách, trạm đã tới có cờ vàng; sao ở trạm được tính sao.
class _DuongNui extends StatelessWidget {
  const _DuongNui({required this.xaNhat});
  final int xaNhat;

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme;
    final chang = changTheoCot(xaNhat);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Xa nhất: ${dsChang[chang].ten} · $xaNhat vách', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final (i, c) in dsChang.indexed.toList().reversed)
          Padding(
            // Càng lên cao càng lùi phải: thành sườn núi.
            padding: EdgeInsets.only(left: i * 14.0, bottom: 4),
            child: Row(children: [
              Icon(i <= chang ? Icons.flag_rounded : Icons.outlined_flag_rounded, color: i <= chang ? const Color(0xFFE09A00) : mau.onSurfaceVariant),
              const SizedBox(width: 8),
              Flexible(
                child: Text('${c.ten}${c.tuCot == 0 ? '' : ' · ${c.tuCot} vách'}',
                    style: TextStyle(color: mau.onSurface, fontSize: 15, fontWeight: i == chang ? FontWeight.w800 : FontWeight.w500)),
              ),
              if (saoTheoCot(c.tuCot) > (i == 0 ? 0 : saoTheoCot(dsChang[i - 1].tuCot))) ...[const SizedBox(width: 8), HangSao(sao: saoTheoCot(c.tuCot), co: 15)],
            ]),
          ),
      ]),
    );
  }
}
