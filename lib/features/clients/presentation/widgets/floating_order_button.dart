import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

class FloatingOrderButton extends StatelessWidget {
  final String clientId;

  const FloatingOrderButton({super.key, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: AppConstants.bottomNavHeight + AppConstants.lg,
      left: AppConstants.xl,
      right: AppConstants.xl,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          context.push('/orders/new', extra: {'clientId': clientId});
        },
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(50),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_shopping_cart_rounded,
                color: Colors.white,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Créer une commande',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
