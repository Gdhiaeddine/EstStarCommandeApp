import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/profile_provider.dart';

class PerformanceCard extends ConsumerWidget {
  const PerformanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perf = ref.watch(performanceProvider);

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border.withAlpha(50)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(15),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.insights_rounded,
                      color: AppColors.success, size: 17),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Performance Commerciale',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    perf.performanceLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Circular progress + stats
            Row(
              children: [
                CircularPercentIndicator(
                  radius: 42,
                  lineWidth: 7,
                  percent: perf.performancePercent / 100,
                  animation: true,
                  animationDuration: 1000,
                  center: Text(
                    '${perf.performancePercent.toInt()}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  progressColor: AppColors.success,
                  backgroundColor: AppColors.successLight,
                  circularStrokeCap: CircularStrokeCap.round,
                ),
                const SizedBox(width: 16),

                // Right side stats
                Expanded(
                  child: Column(
                    children: [
                      _PerfStat(
                        label: 'Aujourd\'hui',
                        value: '${perf.todayOrders} commandes',
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.info,
                      ),
                      const SizedBox(height: 8),
                      _PerfStat(
                        label: 'Commissions',
                        value:
                            '${(perf.commissions / 1000).toStringAsFixed(1)}K DA',
                        icon: Icons.payments_rounded,
                        color: AppColors.success,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Monthly target
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Objectif mensuel',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${(perf.monthlyAchieved / 1000000).toStringAsFixed(1)}M / ${(perf.monthlyTarget / 1000000).toStringAsFixed(0)}M DA',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: perf.monthlyAchieved / perf.monthlyTarget,
                    minHeight: 6,
                    backgroundColor: AppColors.primaryLight.withAlpha(30),
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${((perf.monthlyAchieved / perf.monthlyTarget) * 100).toStringAsFixed(0)}% atteint',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PerfStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _PerfStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withAlpha(10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
