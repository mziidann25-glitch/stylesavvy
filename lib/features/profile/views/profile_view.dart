import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/seed_data.dart';
import '../../../app/providers.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);

    if (profileState.isLoading) {
      return const Scaffold(body: LoadingWidget());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(profileViewModelProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, ref, profileState),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildStatsCard(profileState),
                    const SizedBox(height: 20),
                    _buildInfoCard(profileState),
                    const SizedBox(height: 20),
                    _buildAppInfoCard(),
                    const SizedBox(height: 20),
                    _buildSeedButton(context, ref),
                    const SizedBox(height: 20),
                    _buildSignOutButton(context, ref, profileState),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(
      BuildContext context, WidgetRef ref, ProfileState state) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              _buildAvatar(state),
              const SizedBox(height: 12),
              Text(
                state.user?.name ?? 'User',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                state.user?.email ?? '',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(ProfileState state) {
    final name = state.user?.name ?? 'U';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'U';

    if (state.user?.photoUrl.isNotEmpty == true) {
      return CircleAvatar(
        radius: 44,
        backgroundColor: Colors.white,
        backgroundImage: NetworkImage(state.user!.photoUrl),
      );
    }

    return CircleAvatar(
      radius: 44,
      backgroundColor: Colors.white,
      child: Text(
        initials,
        style: AppTextStyles.headlineLarge.copyWith(
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildStatsCard(ProfileState state) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              Text(
                '${state.itemCount}',
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text('Total Collection', style: AppTextStyles.labelMedium),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(ProfileState state) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Text('Account Info', style: AppTextStyles.titleLarge),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.person_outlined,
            'Name',
            state.user?.name ?? '-',
          ),
          const Divider(height: 20),
          _buildInfoRow(
            Icons.email_outlined,
            'Email',
            state.user?.email ?? '-',
          ),
          const Divider(height: 20),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            'Member Since',
            state.user?.createdAt != null
                ? DateFormatter.format(state.user!.createdAt)
                : '-',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelSmall),
              Text(
                value,
                style: AppTextStyles.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Text('App Info', style: AppTextStyles.titleLarge),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.checkroom,
            'StyleSavvy',
            'Your Digital Wardrobe',
          ),
          const Divider(height: 20),
          _buildInfoRow(Icons.info_outline, 'Version', '1.0.0'),
        ],
      ),
    );
  }

  Widget _buildSeedButton(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          Text('Developer Tools', style: AppTextStyles.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final authState = ref.read(authStateProvider);
                final uid = authState.when(
                  data: (user) => user?.uid ?? '',
                  loading: () => '',
                  error: (e, s) => '',
                );
                if (uid.isEmpty) return;
                try {
                  await SeedData.seedFashionItems(
                    ownerId: uid,
                    firestore: ref.read(firestoreProvider),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sample data added successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    ref
                        .read(profileViewModelProvider.notifier)
                        .refresh();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed: $e')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.download_outlined),
              label: const Text('Load Sample Data (10 Items)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryLight,
                side: const BorderSide(color: AppColors.primaryLight),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignOutButton(
      BuildContext context, WidgetRef ref, ProfileState state) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: state.isSigningOut
            ? null
            : () async {
                final confirmed = await ConfirmationDialog.show(
                  context: context,
                  title: 'Sign Out',
                  message: 'Are you sure you want to sign out?',
                  confirmText: 'Sign Out',
                  isDangerous: true,
                );
                if (confirmed == true && context.mounted) {
                  final success = await ref
                      .read(profileViewModelProvider.notifier)
                      .signOut();
                  if (success && context.mounted) {
                    context.go('/sign-in');
                  }
                }
              },
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: state.isSigningOut
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.error,
                ),
              )
            : const Icon(Icons.logout),
        label: Text(
          state.isSigningOut ? 'Signing out...' : 'Sign Out',
          style: AppTextStyles.labelLarge.copyWith(color: AppColors.error),
        ),
      ),
    );
  }
}