import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';
import 'package:lib_smart/features/dashboard/presentation/widgets/dashboard_hero_card.dart';
import 'package:lib_smart/features/dashboard/presentation/widgets/dashboard_quick_actions.dart';
import 'package:lib_smart/features/dashboard/presentation/widgets/dashboard_stats_grid.dart';
import 'package:lib_smart/features/dashboard/presentation/widgets/upcoming_loans_section.dart';
import 'package:lib_smart/features/dashboard/providers/dashboard_provider.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/loading_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/section_header.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final user = ref.watch(authProvider).asData?.value;
    final isAdmin = user?.isAdmin == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: ResponsiveBody(
        child: AnimatedContent(
          stateKey: dashboard.isLoading
              ? 'loading'
              : dashboard.hasError
              ? 'error'
              : 'data',
          child: dashboard.when(
            loading: () => const LoadingView(message: 'Memuat ringkasan...'),
            error: (error, stackTrace) => ErrorView(
              message: error is ApiException ? error.message : 'Dashboard belum dapat dimuat. Periksa koneksi lalu coba lagi.',
              onRetry: () => ref.invalidate(dashboardProvider),
            ),
            data: (summary) => RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(dashboardProvider);
                await ref.read(dashboardProvider.future);
              },
              child: _DashboardContent(
                name: user?.name ?? '',
                isAdmin: isAdmin,
                summary: summary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({
    required this.name,
    required this.isAdmin,
    required this.summary,
  });

  final String name;
  final bool isAdmin;
  final DashboardModel summary;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingMedium),
      children: [
        DashboardHeroCard(name: name, isAdmin: isAdmin, summary: summary),
        const SizedBox(height: AppTheme.spacingLarge),
        DashboardStatsGrid(summary: summary, isAdmin: isAdmin),
        const SizedBox(height: AppTheme.spacingLarge),
        const SectionHeader(title: 'Aksi cepat'),
        const SizedBox(height: AppTheme.spacingSmall),
        DashboardQuickActions(isAdmin: isAdmin),
        if (!isAdmin) ...[
          const SizedBox(height: AppTheme.spacingLarge),
          const UpcomingLoansSection(),
        ],
        const SizedBox(height: AppTheme.spacingMedium),
      ],
    );
  }
}
