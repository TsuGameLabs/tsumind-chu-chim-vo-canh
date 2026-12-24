import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import 'canh.dart';

/// Tuỳ chọn riêng của Chú Chim Vỗ Cánh: cảnh sắc (theo giờ máy hoặc cố định).
class TuyChon {
  TuyChon._(this._kho) {
    final d = _kho.doc();
    _canhSac = d['canh_sac'] as String? ?? theoGio;
  }

  static const theoGio = 'theo-gio';
  static final _bo = Expando<TuyChon>();

  static TuyChon cua(NoiLuu noi) => _bo[noi] ??= TuyChon._(KhoLuu(noi: noi, tienTo: 'chu-chim-vo-canh.tuy-chon', phienBan: 1));

  final KhoLuu _kho;
  late String _canhSac;

  String get canhSac => _canhSac;

  set canhSac(String v) {
    _canhSac = v;
    _kho.ghi({'canh_sac': v});
  }

  BangMau bangMau(DateTime bayGio) =>
      _canhSac == theoGio ? bangMauTheoGio(bayGio) : dsBangMau.firstWhere((b) => b.id == _canhSac, orElse: () => dsBangMau.first);
}
