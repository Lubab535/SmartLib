import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/features/catalog/providers/catalog_provider.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';
import 'package:lib_smart/shared/widgets/empty_view.dart';
import 'package:lib_smart/shared/widgets/error_view.dart';
import 'package:lib_smart/shared/widgets/responsive_body.dart';
import 'package:lib_smart/shared/widgets/skeleton_box.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Buku')),
      body: ResponsiveBody(
        child: AnimatedContent(
          stateKey: categories.isLoading
              ? 'loading'
              : categories.hasError
              ? 'error'
              : 'data',
          child: categories.when(
            loading: () => const SkeletonList(),
            error: (error, stackTrace) => ErrorView(
              message: error is ApiException ? error.message : 'Kategori belum dapat dimuat. Periksa koneksi lalu coba lagi.',
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const EmptyView(message: 'Belum ada kategori buku.');
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  vertical: AppTheme.spacingMedium,
                ),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppTheme.spacingSmall),
                itemBuilder: (context, index) {
                  final category = items[index];
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.category_outlined),
                      ),
                      title: Text(category.name),
                      subtitle: category.description == null
                          ? null
                          : Text(category.description!),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          context.go('/catalog?category_id=${category.id}'),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
