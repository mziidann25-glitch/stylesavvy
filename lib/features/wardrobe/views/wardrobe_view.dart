import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/wardrobe_viewmodel.dart';
import '../widgets/fashion_item_card.dart';
import '../widgets/category_filter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/error_state_widget.dart';

class WardrobeView extends ConsumerStatefulWidget {
  const WardrobeView({super.key});

  @override
  ConsumerState<WardrobeView> createState() => _WardrobeViewState();
}

class _WardrobeViewState extends ConsumerState<WardrobeView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wardrobeState = ref.watch(wardrobeViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Wardrobe'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Text(
                '${wardrobeState.filteredItems.length} items',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/fashion-add');
          if (context.mounted) {
            ref.read(wardrobeViewModelProvider.notifier).refresh();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 8),
          CategoryFilter(
            selectedCategory: wardrobeState.selectedCategory,
            onCategorySelected: (category) {
              ref
                  .read(wardrobeViewModelProvider.notifier)
                  .filterByCategory(category);
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _buildBody(wardrobeState),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          ref.read(wardrobeViewModelProvider.notifier).search(value);
        },
        decoration: InputDecoration(
          hintText: 'Search by name or brand...',
          prefixIcon: const Icon(Icons.search, color: AppColors.primary),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(wardrobeViewModelProvider.notifier).search('');
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(WardrobeState state) {
    if (state.isLoading) {
      return const LoadingWidget(message: 'Loading wardrobe...');
    }

    if (state.errorMessage != null) {
      return ErrorStateWidget(
        message: state.errorMessage!,
        onRetry: () =>
            ref.read(wardrobeViewModelProvider.notifier).refresh(),
      );
    }

    if (state.allItems.isEmpty) {
      return EmptyStateWidget(
        title: 'Your wardrobe is empty',
        subtitle: 'Start adding your fashion items',
        icon: Icons.checkroom_outlined,
        buttonText: 'Add First Item',
        onButtonPressed: () async {
          await context.push('/fashion-add');
          if (context.mounted) {
            ref.read(wardrobeViewModelProvider.notifier).refresh();
          }
        },
      );
    }

    if (state.filteredItems.isEmpty) {
      return EmptyStateWidget(
        title: 'No items found',
        subtitle: 'Try a different search or category',
        icon: Icons.search_off,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          ref.read(wardrobeViewModelProvider.notifier).refresh(),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: state.filteredItems.length,
        itemBuilder: (context, index) {
          final item = state.filteredItems[index];
          return FashionItemCard(
            item: item,
            onTap: () async {
              await context.push('/fashion-detail/${item.id}');
              if (context.mounted) {
                ref.read(wardrobeViewModelProvider.notifier).refresh();
              }
            },
          );
        },
      ),
    );
  }
}