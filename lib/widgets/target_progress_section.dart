import 'package:flutter/material.dart';
import '../models/target_tabungan.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Lencana hijau lumut tua "Tercapai" yang segar dan modern.
class BadgeTercapai extends StatelessWidget {
  const BadgeTercapai({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.mossDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 14,
            color: AppColors.primarySoft,
          ),
          const SizedBox(width: 5),
          Text(
            'Tercapai',
            style: AppTheme.jakarta(
              color: AppColors.card,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget progres tabungan modern: bar progres hijau lumut tua (Tercapai) / hijau muda (Aktif).
class TargetProgressSection extends StatelessWidget {
  final TargetTabungan target;
  final double barHeight;
  final bool tampilkanPersentase;

  const TargetProgressSection({
    super.key,
    required this.target,
    this.barHeight = 7,
    this.tampilkanPersentase = true,
  });

  @override
  Widget build(BuildContext context) {
    final indicatorColor =
        target.sudahTercapai ? AppColors.mossDark : AppColors.primaryLight;
    final badgeBg =
        target.sudahTercapai ? AppColors.mossSoft : AppColors.sageSurface;
    final badgeTextColor =
        target.sudahTercapai ? AppColors.mossDark : AppColors.darkGreen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(barHeight),
          child: LinearProgressIndicator(
            value: target.progressValue,
            minHeight: barHeight,
            backgroundColor: AppColors.sageSurface,
            valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: AppFormatters.formatRupiah(target.totalTerkumpul),
                      style: AppTheme.jakarta(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        tabular: true,
                      ),
                    ),
                    TextSpan(
                      text:
                          '  /  ${AppFormatters.formatRupiah(target.nominalTarget)}',
                      style: AppTheme.jakarta(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (tampilkanPersentase)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppFormatters.formatPersentase(target.persentase),
                  style: AppTheme.jakarta(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: badgeTextColor,
                    tabular: true,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
