import 'package:flutter/material.dart';
import '../models/setoran.dart';
import '../models/target_tabungan.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'halaman_detail_target.dart';

class _ItemRiwayatSetoran {
  final TargetTabungan target;
  final Setoran setoran;

  const _ItemRiwayatSetoran({
    required this.target,
    required this.setoran,
  });
}

/// Halaman gabungan seluruh riwayat setoran dari semua target tabungan.
class HalamanRiwayatSetoran extends StatelessWidget {
  final List<TargetTabungan> daftarTarget;
  final StorageService storageService;

  const HalamanRiwayatSetoran({
    super.key,
    required this.daftarTarget,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Setoran')),
      body: RiwayatSetoranView(
        daftarTarget: daftarTarget,
        storageService: storageService,
      ),
    );
  }
}

/// Konten riwayat setoran yang bersih, rapi, dan selaras dengan tema hijau segar.
class RiwayatSetoranView extends StatefulWidget {
  final List<TargetTabungan> daftarTarget;
  final StorageService storageService;
  final Future<void> Function()? onDataChanged;

  const RiwayatSetoranView({
    super.key,
    required this.daftarTarget,
    required this.storageService,
    this.onDataChanged,
  });

  @override
  State<RiwayatSetoranView> createState() => _RiwayatSetoranViewState();
}

class _RiwayatSetoranViewState extends State<RiwayatSetoranView> {
  late List<TargetTabungan> _daftarTarget;
  String? _filterTargetId;

  @override
  void initState() {
    super.initState();
    _daftarTarget = widget.daftarTarget;
  }

  @override
  void didUpdateWidget(covariant RiwayatSetoranView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.daftarTarget != widget.daftarTarget) {
      _daftarTarget = widget.daftarTarget;
      if (_filterTargetId != null &&
          !_daftarTarget.any((t) => t.id == _filterTargetId)) {
        _filterTargetId = null;
      }
    }
  }

  Future<void> _muatUlang() async {
    final terbaru = await widget.storageService.muatSemuaTarget();
    if (!mounted) return;
    setState(() {
      _daftarTarget = terbaru;
      if (_filterTargetId != null &&
          !_daftarTarget.any((t) => t.id == _filterTargetId)) {
        _filterTargetId = null;
      }
    });
    if (widget.onDataChanged != null) {
      await widget.onDataChanged!();
    }
  }

  List<_ItemRiwayatSetoran> get _semuaRiwayat {
    final items = <_ItemRiwayatSetoran>[
      for (final target in _daftarTarget)
        if (_filterTargetId == null || target.id == _filterTargetId)
          for (final setoran in target.daftarSetoran)
            _ItemRiwayatSetoran(target: target, setoran: setoran),
    ];
    items.sort((a, b) => b.setoran.tanggal.compareTo(a.setoran.tanggal));
    return items;
  }

  Future<void> _bukaDetailTarget(TargetTabungan target) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanDetailTarget(
          target: target,
          storageService: widget.storageService,
        ),
      ),
    );
    await _muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    final riwayat = _semuaRiwayat;
    final totalTerfilter = riwayat.fold<int>(
      0,
      (sum, item) => sum + item.setoran.jumlah,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_daftarTarget.isNotEmpty)
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                _FilterChipEmerald(
                  label: 'Semua',
                  terpilih: _filterTargetId == null,
                  onTap: () => setState(() => _filterTargetId = null),
                ),
                for (final target in _daftarTarget) ...[
                  const SizedBox(width: 8),
                  _FilterChipEmerald(
                    label: target.namaTarget,
                    terpilih: _filterTargetId == target.id,
                    onTap: () => setState(() => _filterTargetId = target.id),
                  ),
                ],
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEAF9F1),
                  AppColors.sageSurface,
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Setoran',
                      style: AppTheme.jakarta(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppFormatters.formatRupiah(totalTerfilter),
                      style: AppTheme.jakarta(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 21,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${riwayat.length} transaksi',
                    style: AppTheme.jakarta(
                      color: AppColors.mossDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      tabular: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: riwayat.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Belum ada riwayat setoran',
                          style: AppTheme.jakarta(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Setoran yang ditambahkan di halaman detail akan tampil di sini.',
                          textAlign: TextAlign.center,
                          style: AppTheme.jakarta(
                            color: AppColors.textMuted,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: riwayat.length,
                  itemBuilder: (context, index) {
                    final item = riwayat[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderSoft),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        onTap: () => _bukaDetailTarget(item.target),
                        title: Text(
                          AppFormatters.formatRupiah(item.setoran.jumlah),
                          style: AppTheme.jakarta(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            tabular: true,
                          ),
                        ),
                        subtitle: Text(
                          item.target.namaTarget,
                          style: AppTheme.jakarta(
                            color: AppColors.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                        trailing: Text(
                          AppFormatters.formatTanggal(item.setoran.tanggal),
                          style: AppTheme.jakarta(
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChipEmerald extends StatelessWidget {
  final String label;
  final bool terpilih;
  final VoidCallback onTap;

  const _FilterChipEmerald({
    required this.label,
    required this.terpilih,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: terpilih ? AppColors.primary : AppColors.sageSurface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTheme.jakarta(
            color: terpilih ? AppColors.card : AppColors.darkGreen,
            fontWeight: terpilih ? FontWeight.w700 : FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
