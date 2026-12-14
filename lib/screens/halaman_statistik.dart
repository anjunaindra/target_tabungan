import 'package:flutter/material.dart';
import '../models/setoran.dart';
import '../models/target_tabungan.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/donut_chart_painter.dart';
import '../widgets/target_progress_section.dart';

/// Halaman statistik agregat progres seluruh target tabungan.
class HalamanStatistik extends StatelessWidget {
  final List<TargetTabungan> daftarTarget;

  const HalamanStatistik({
    super.key,
    required this.daftarTarget,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Tabungan')),
      body: StatistikView(daftarTarget: daftarTarget),
    );
  }
}

/// Konten statistik ringkas, bersih, dan lega dengan hijau lumut tua & hijau muda.
class StatistikView extends StatefulWidget {
  final List<TargetTabungan> daftarTarget;

  const StatistikView({
    super.key,
    required this.daftarTarget,
  });

  @override
  State<StatistikView> createState() => _StatistikViewState();
}

class _StatistikViewState extends State<StatistikView> {
  int _filterIndex = 0; // 0: Semua, 1: Aktif, 2: Tercapai

  List<TargetTabungan> get _filteredTargets {
    switch (_filterIndex) {
      case 1:
        return widget.daftarTarget.where((t) => !t.sudahTercapai).toList();
      case 2:
        return widget.daftarTarget.where((t) => t.sudahTercapai).toList();
      default:
        return widget.daftarTarget;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.daftarTarget.isEmpty) {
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
                  'Belum ada data statistik',
                  style: AppTheme.jakarta(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tambahkan target dan setoran untuk melihat ringkasan progres tabungan Anda.',
                  textAlign: TextAlign.center,
                  style: AppTheme.jakarta(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final targets = _filteredTargets;
    final semuaSetoran = <Setoran>[
      for (final target in targets) ...target.daftarSetoran,
    ];
    final totalTerkumpul = targets.fold<int>(
      0,
      (sum, item) => sum + item.totalTerkumpul,
    );
    final totalNominalTarget = targets.fold<int>(
      0,
      (sum, item) => sum + item.nominalTarget,
    );
    final jumlahTercapai = targets.where((t) => t.sudahTercapai).length;
    final persentaseTotal = totalNominalTarget > 0
        ? (totalTerkumpul / totalNominalTarget) * 100
        : 0.0;

    final targetTerurut = List<TargetTabungan>.from(targets)
      ..sort((a, b) => b.persentase.compareTo(a.persentase));

    var achievedIdx = 0;
    var activeIdx = 0;
    final donutSegments = <DonutSegment>[
      for (final target in targetTerurut)
        DonutSegment(
          value: target.totalTerkumpul.toDouble(),
          color: target.sudahTercapai
              ? kAchievedDonutPalette[
                  achievedIdx++ % kAchievedDonutPalette.length]
              : kActiveDonutPalette[activeIdx++ % kActiveDonutPalette.length],
        ),
    ];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _SegmentPill(
                      label: 'Semua',
                      selected: _filterIndex == 0,
                      onTap: () => setState(() => _filterIndex = 0),
                    ),
                    const SizedBox(width: 8),
                    _SegmentPill(
                      label: 'Aktif',
                      selected: _filterIndex == 1,
                      onTap: () => setState(() => _filterIndex = 1),
                    ),
                    const SizedBox(width: 8),
                    _SegmentPill(
                      label: 'Tercapai',
                      selected: _filterIndex == 2,
                      onTap: () => setState(() => _filterIndex = 2),
                    ),
                  ],
                ),
                if (_filterIndex == 0) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.card,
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
                                'Progres Keseluruhan',
                                style: AppTheme.jakarta(
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const _ChartDotLabel(
                              color: AppColors.mossDark,
                              label: 'Tercapai',
                            ),
                            const SizedBox(width: 10),
                            const _ChartDotLabel(
                              color: AppColors.primaryLight,
                              label: 'Aktif',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            DonutChart(
                              size: 88,
                              strokeWidth: 10,
                              segments: donutSegments,
                              centerTitle: AppFormatters.formatPersentase(
                                persentaseTotal,
                              ),
                              centerSubtitle: 'Total',
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      AppFormatters.formatRupiah(
                                        totalTerkumpul,
                                      ),
                                      style: AppTheme.jakarta(
                                        color: AppColors.darkGreen,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 22,
                                        letterSpacing: -0.5,
                                        tabular: true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'dari ${AppFormatters.formatRupiah(totalNominalTarget)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.jakarta(
                                      color: AppColors.textMuted,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12,
                                      tabular: true,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.sageSurface,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$jumlahTercapai/${targets.length} tercapai • ${semuaSetoran.length} setoran',
                                      style: AppTheme.jakarta(
                                        color: AppColors.mossDark,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11.5,
                                        tabular: true,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ] else
                  const SizedBox(height: 16),
                Text(
                  'Progres per Target',
                  style: AppTheme.jakarta(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
        if (targetTerurut.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Belum ada target pada kategori ini.',
                  style: AppTheme.jakarta(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.builder(
              itemCount: targetTerurut.length,
              itemBuilder: (context, index) {
                final target = targetTerurut[index];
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
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              target.namaTarget,
                              style: AppTheme.jakarta(
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (target.sudahTercapai) ...[
                            const SizedBox(width: 8),
                            const BadgeTercapai(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      TargetProgressSection(
                        target: target,
                        barHeight: 6,
                        tampilkanPersentase: !target.sudahTercapai,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ChartDotLabel extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartDotLabel({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTheme.jakarta(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.sageSurface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTheme.jakarta(
            color: selected ? AppColors.card : AppColors.darkGreen,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
