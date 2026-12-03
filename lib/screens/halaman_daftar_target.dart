import 'package:flutter/material.dart';
import '../models/target_tabungan.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/dialog_konfirmasi_hapus.dart';
import '../widgets/target_progress_section.dart';
import 'halaman_detail_target.dart';
import 'halaman_form_target.dart';
import 'halaman_riwayat_setoran.dart';
import 'halaman_statistik.dart';

/// Halaman utama dengan navigasi 3 tab bersih: Target, Statistik, dan Riwayat.
class HalamanDaftarTarget extends StatefulWidget {
  final StorageService storageService;

  const HalamanDaftarTarget({
    super.key,
    required this.storageService,
  });

  @override
  State<HalamanDaftarTarget> createState() => _HalamanDaftarTargetState();
}

class _HalamanDaftarTargetState extends State<HalamanDaftarTarget> {
  List<TargetTabungan> _daftarTarget = [];
  bool _sedangMemuat = true;
  int _tabAktif = 0;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final data = await widget.storageService.muatSemuaTarget();
    if (!mounted) return;
    setState(() {
      _daftarTarget = data;
      _sedangMemuat = false;
    });
  }

  Future<void> _tambahTarget() async {
    final targetBaru = await Navigator.push<TargetTabungan>(
      context,
      MaterialPageRoute(
        builder: (_) => const HalamanFormTarget(),
      ),
    );

    if (targetBaru == null) return;

    final daftarBaru = [..._daftarTarget, targetBaru];
    await widget.storageService.simpanSemuaTarget(daftarBaru);

    if (!mounted) return;
    setState(() {
      _daftarTarget = daftarBaru;
      _tabAktif = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Target tabungan berhasil ditambahkan')),
    );
  }

  Future<void> _ubahTarget(TargetTabungan target) async {
    final targetDiubah = await Navigator.push<TargetTabungan>(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanFormTarget(target: target),
      ),
    );

    if (targetDiubah == null) return;

    final daftarBaru = _daftarTarget
        .map((item) => item.id == targetDiubah.id ? targetDiubah : item)
        .toList();
    await widget.storageService.simpanSemuaTarget(daftarBaru);

    if (!mounted) return;
    setState(() {
      _daftarTarget = daftarBaru;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Target tabungan berhasil diperbarui')),
    );
  }

  Future<void> _hapusTarget(TargetTabungan target) async {
    final dikonfirmasi = await tampilkanDialogKonfirmasiHapus(
      context: context,
      judul: 'Hapus Target',
      pesan: 'Apakah Anda yakin ingin menghapus target "${target.namaTarget}"?',
    );

    if (!dikonfirmasi) return;

    final daftarBaru =
        _daftarTarget.where((item) => item.id != target.id).toList();
    await widget.storageService.simpanSemuaTarget(daftarBaru);

    if (!mounted) return;
    setState(() {
      _daftarTarget = daftarBaru;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Target tabungan berhasil dihapus')),
    );
  }

  Future<void> _bukaDetailTarget(TargetTabungan target) async {
    final terhapus = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanDetailTarget(
          target: target,
          storageService: widget.storageService,
        ),
      ),
    );

    await _muatData();

    if (terhapus == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target tabungan berhasil dihapus')),
      );
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Belum ada data',
                style: AppTheme.jakarta(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Belum ada target tabungan yang dicatat.\nTekan tombol Target Baru untuk mulai menabung.',
                textAlign: TextAlign.center,
                style: AppTheme.jakarta(
                  color: AppColors.textMuted,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    final totalTerkumpul = _daftarTarget.fold<int>(
      0,
      (total, item) => total + item.totalTerkumpul,
    );
    final totalTarget = _daftarTarget.fold<int>(
      0,
      (total, item) => total + item.nominalTarget,
    );
    final jumlahTercapai =
        _daftarTarget.where((item) => item.sudahTercapai).length;
    final progressTotal =
        totalTarget > 0 ? (totalTerkumpul / totalTarget).clamp(0.0, 1.0) : 0.0;
    final persentaseTotal =
        totalTarget > 0 ? (totalTerkumpul / totalTarget) * 100 : 0.0;

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Tabungan',
                  style: AppTheme.jakarta(
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '$jumlahTercapai/${_daftarTarget.length} Tercapai',
                  style: AppTheme.jakarta(
                    color: AppColors.mossDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    tabular: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              AppFormatters.formatRupiah(totalTerkumpul),
              style: AppTheme.jakarta(
                fontWeight: FontWeight.w800,
                color: AppColors.darkGreen,
                fontSize: 26,
                letterSpacing: -0.5,
                tabular: true,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progressTotal,
                    minHeight: 6,
                    backgroundColor: AppColors.card.withValues(alpha: 0.8),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                AppFormatters.formatPersentase(persentaseTotal),
                style: AppTheme.jakarta(
                  color: AppColors.mossDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  tabular: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard(BuildContext context, TargetTabungan target) {
    final indicatorColor =
        target.sudahTercapai ? AppColors.mossDark : AppColors.primaryLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: target.sudahTercapai
              ? AppColors.mossDark.withValues(alpha: 0.25)
              : AppColors.borderSoft,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _bukaDetailTarget(target),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        target.namaTarget,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.jakarta(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (target.sudahTercapai)
                      const BadgeTercapai()
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sageSurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          AppFormatters.formatPersentase(target.persentase),
                          style: AppTheme.jakarta(
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                            color: AppColors.darkGreen,
                            tabular: true,
                          ),
                        ),
                      ),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                      onSelected: (aksi) {
                        if (aksi == 'ubah') {
                          _ubahTarget(target);
                        } else if (aksi == 'hapus') {
                          _hapusTarget(target);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'ubah',
                          child: Text('Ubah'),
                        ),
                        PopupMenuItem(
                          value: 'hapus',
                          child: Text(
                            'Hapus',
                            style: TextStyle(color: AppColors.danger),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: target.progressValue,
                          minHeight: 6,
                          backgroundColor: AppColors.sageSurface,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            indicatorColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: AppFormatters.formatRupiah(
                                      target.totalTerkumpul,
                                    ),
                                    style: AppTheme.jakarta(
                                      color: AppColors.darkGreen,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                      tabular: true,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' / ${AppFormatters.formatRupiah(target.nominalTarget)}',
                                    style: AppTheme.jakarta(
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 11.5,
                                      tabular: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            '${target.daftarSetoran.length} setoran',
                            style: AppTheme.jakarta(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                              fontSize: 11.5,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDaftarTargetTab(BuildContext context) {
    if (_daftarTarget.isEmpty) {
      return _buildEmptyState(context);
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeroCard(context),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daftar Target',
                      style: AppTheme.jakarta(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${_daftarTarget.length} target',
                      style: AppTheme.jakarta(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
          sliver: SliverList.builder(
            itemCount: _daftarTarget.length,
            itemBuilder: (context, index) =>
                _buildTargetCard(context, _daftarTarget[index]),
          ),
        ),
      ],
    );
  }

  String get _judulAppBar {
    switch (_tabAktif) {
      case 1:
        return 'Statistik Tabungan';
      case 2:
        return 'Riwayat Setoran';
      default:
        return 'Target Tabungan';
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_sedangMemuat) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    } else if (_tabAktif == 1) {
      body = StatistikView(daftarTarget: _daftarTarget);
    } else if (_tabAktif == 2) {
      body = RiwayatSetoranView(
        daftarTarget: _daftarTarget,
        storageService: widget.storageService,
        onDataChanged: _muatData,
      );
    } else {
      body = _buildDaftarTargetTab(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_judulAppBar),
      ),
      body: body,
      floatingActionButton: _tabAktif == 0
          ? FloatingActionButton.extended(
              onPressed: _tambahTarget,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Target Baru'),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(
            top: BorderSide(color: AppColors.borderSoft, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _tabAktif,
          onTap: (index) => setState(() => _tabAktif = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.card,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textMuted,
          selectedLabelStyle: AppTheme.jakarta(
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          unselectedLabelStyle: AppTheme.jakarta(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Target',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Statistik',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
    );
  }
}
