import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lib_smart/core/network/dio_client.dart';
import 'package:lib_smart/features/dashboard/data/models/dashboard_model.dart';
import 'package:lib_smart/features/dashboard/data/repositories/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(dioClientProvider)),
);

final dashboardProvider = FutureProvider<DashboardModel>(
  (ref) => ref.watch(dashboardRepositoryProvider).getDashboard(),
);
