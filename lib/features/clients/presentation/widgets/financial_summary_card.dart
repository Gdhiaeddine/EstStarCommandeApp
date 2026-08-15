import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/client.dart';

class FinancialSummaryCard extends StatelessWidget {
  final Client client;

  const FinancialSummaryCard({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final usagePercent = client.creditUsagePercent.clamp(0, 100) / 100;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withAlpha(50)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.success.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: AppColors.success, size: 15),
              ),
              const SizedBox(width: 8),
              const Text(
                'Résumé financier',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Three columns
          Row(
            children: [
              Expanded(
                child: _FinanceColumn(
                  label: 'Crédit dispo.',
                  value: _format(client.availableCredit),
                  color: AppColors.success,
                ),
              ),
              Expanded(
                child: _FinanceColumn(
                  label: 'Solde dû',
                  value: _format(client.outstandingBalance),
                  color: AppColors.warning,
                ),
              ),
              Expanded(
                child: _FinanceColumn(
                  label: 'Limite crédit',
                  value: _format(client.creditLimit),
                  color: AppColors.info,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Utilisation du crédit',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${(usagePercent * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: usagePercent > 0.8
                          ? AppColors.danger
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              LinearPercentIndicator(
                padding: EdgeInsets.zero,
                lineHeight: 8,
                percent: usagePercent,
                backgroundColor: AppColors.border.withAlpha(80),
                linearGradient: LinearGradient(
                  colors: usagePercent > 0.8
                      ? [AppColors.danger, AppColors.danger]
                      : usagePercent > 0.5
                          ? [AppColors.warning, AppColors.warning]
                          : [AppColors.success, AppColors.success],
                ),
                barRadius: const Radius.circular(5),
                animation: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _format(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }
}

class _FinanceColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _FinanceColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '${value.substring(0, 1)}M',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTypography.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
