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

class _ManChinhState extends State<ManChinh> {
  Future<void> _mo(Widget man) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => man));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tot = DichVuGame.cua(context).kyLuc.tot(0);
    return ManMoDau(
      nutChinh: 'Bay ngay',
      khiChoi: () => _mo(const ManChoi()),
      dongTrangThai: tot == null ? null : 'Kỷ lục: ${tot.diem} điểm · ${tot.luot} vách đá',
      nutPhu: [
        ('Cảnh sắc', Icons.landscape_outlined, () => _mo(const ManCanhSac())),
        ('Kỷ lục', Icons.emoji_events_outlined, () => _mo(const ManKyLuc())),
      ],
    );
  }
}

class ManCanhSac extends StatefulWidget {
  const ManCanhSac({super.key});

  @override
  State<ManCanhSac> createState() => _ManCanhSacState();
}

class _ManCanhSacState extends State<ManCanhSac> {
  @override
  Widget build(BuildContext context) {
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    final ds = [
      (TuyChon.theoGio, 'Theo giờ trong ngày', bangMauTheoGio(DateTime.now())),
      for (final b in dsBangMau) (b.id, b.ten, b),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Cảnh sắc')),
      body: RadioGroup<String>(
        groupValue: tc.canhSac,
        onChanged: (v) => setState(() => tc.canhSac = v ?? TuyChon.theoGio),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final (id, ten, b) in ds)
              RadioListTile<String>(
                value: id,
                title: Text(ten),
                subtitle: id == TuyChon.theoGio ? Text('Lúc này: ${b.ten}') : null,
                secondary: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 96,
                    height: 64,
                    child: CustomPaint(painter: VeTheGioi(tg: TheGioi(), m: b, khungCanh: 0, lanVe: 0)),
                  ),
                ),
              ),
          ],
        ),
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
                Text('Sao: qua chặng 1 (4 vách) · tới Vách đá (15) · tới Vồ Bồ Hong (31)', style: tt.bodySmall),
                const SizedBox(height: 8),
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
