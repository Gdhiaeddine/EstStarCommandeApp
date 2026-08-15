import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../widgets/notifications_header.dart';
import '../widgets/notification_statistics.dart';
import '../widgets/notification_filters.dart';
import '../widgets/notification_list.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: true,
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // Header
              const NotificationsHeader(),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.xxl)),

              // Statistics
              const NotificationStatistics(),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.xl)),

              // Filters
              const NotificationFilters(),

              const SliverToBoxAdapter(
                  child: SizedBox(height: AppConstants.lg)),

              // Notification list
              const NotificationList(),

              // Bottom spacing
              const SliverToBoxAdapter(
                child: SizedBox(
                  height: AppConstants.bottomNavHeight + AppConstants.xxl,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
