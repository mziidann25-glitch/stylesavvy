import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../viewmodels/wardrobe_viewmodel.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/error_state_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/fashion_item_model.dart';
import '../../../app/providers.dart';

final _fashionDetailProvider =
    FutureProvider.family<FashionItem?, String>((ref, itemId) async {
  return ref.read(fashionRepositoryProvider).getFashionItem(itemId);
});

class FashionDetailView extends ConsumerWidget {
  final String itemId;

  const FashionDetailView({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(_fashionDetailProvider(itemId));

    return itemAsync.when(
      loading: () => const Scaffold(body: LoadingWidget()),
      error: (e, s) => Scaffold(
        body: ErrorStateWidget(message: e.toString()),
      ),
      data: (item) {
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const ErrorStateWidget(message: 'Item not found.'),
          );
        }
        return _buildDetail(context, ref, item);
      },
    );
  }

  Widget _buildDetail(
      BuildContext context, WidgetRef ref, FashionItem item) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, ref, item),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildNameSection(item),
                  const SizedBox(height: 20),
                  _buildDetailsCard(item),
                  const SizedBox(height: 20),
                  _buildDescriptionCard(item),
                  const SizedBox(height: 20),
                  _buildDateCard(item),
                  const SizedBox(height: 20),
                  _buildActionButtons(context, ref, item),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(
      BuildContext context, WidgetRef ref, FashionItem item) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: item.imageUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildImagePlaceholder(),
                errorWidget: (context, url, error) =>
                    _buildImagePlaceholder(),
              )
            : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.surfaceVariant,
      child: const Center(
        child: Icon(Icons.checkroom, size: 80, color: AppColors.primary),
      ),
    );
  }

  Widget _buildNameSection(FashionItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(item.name, style: AppTextStyles.headlineLarge),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item.category,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          item.brand,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          CurrencyFormatter.format(item.price),
          style: AppTextStyles.headlineMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsCard(FashionItem item) {
    return _buildCard(
      title: 'Details',
      child: Column(
        children: [
          _buildDetailRow(Icons.palette_outlined, 'Color', item.color),
          const Divider(height: 20),
          _buildDetailRow(
              Icons.straighten_outlined, 'Size', item.size),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(FashionItem item) {
    return _buildCard(
      title: 'Description',
      child: Text(item.description, style: AppTextStyles.bodyMedium),
    );
  }

  Widget _buildDateCard(FashionItem item) {
    return _buildCard(
      title: 'Timeline',
      child: Column(
        children: [
          _buildDetailRow(
            Icons.calendar_today_outlined,
            'Added on',
            DateFormatter.format(item.createdAt),
          ),
          const Divider(height: 20),
          _buildDetailRow(
            Icons.update_outlined,
            'Updated on',
            DateFormatter.format(item.updatedAt),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleLarge),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.labelSmall),
            Text(value, style: AppTextStyles.bodyMedium),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons(
      BuildContext context, WidgetRef ref, FashionItem item) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              await context.push('/fashion-edit/${item.id}');
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              final confirmed = await ConfirmationDialog.show(
                context: context,
                title: 'Delete Item',
                message:
                    'Are you sure you want to delete "${item.name}"? This action cannot be undone.',
                confirmText: 'Delete',
                isDangerous: true,
              );
              if (confirmed == true && context.mounted) {
                final success = await ref
                    .read(wardrobeViewModelProvider.notifier)
                    .deleteItem(item.id, imageUrl: item.imageUrl);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Item deleted successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  context.pop();
                }
              }
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}