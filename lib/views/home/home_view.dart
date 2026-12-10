import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../../data/models/user_profile.dart';
import '../../core/ads/banner_ad.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/storage_recovery_view.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/rate_collection_dialog.dart';
import 'pages/discover_page.dart';
import 'pages/report_page.dart';
import 'pages/settings_page.dart';
import 'pages/training_page.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key, this.showRateCardOnOpen = false});

  final bool showRateCardOnOpen;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    if (vm.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (vm.profileError != null) {
      return StorageRecoveryView(
        title: 'Could not load your profile',
        message: vm.profileError!,
        onRetry: vm.load,
        resetLabel: 'Reset profile',
        resetDescription:
            'Remove your saved profile and onboarding status to start again? Saved workouts, workout history, weight logs and reminders will be kept.',
        onReset: () async {
          await vm.resetOnboarding();
          if (context.mounted) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil(AppRoutes.onboarding, (_) => false);
          }
        },
      );
    }

    final needsGenderSelection = vm.profile?.gender == Gender.other;
    final pages = [
      needsGenderSelection ? const SizedBox.shrink() : const TrainingPage(),
      needsGenderSelection ? const SizedBox.shrink() : const DiscoverPage(),
      const ReportPage(),
      const SettingsPage(),
    ];

    final content = needsGenderSelection && vm.currentTab < 2
        ? SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Choose a workout profile',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your saved Other profile is currently unavailable. Choose Male or Female to browse workouts.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () async {
                        await Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.genderSettings);
                        await vm.load();
                      },
                      child: const Text('Choose profile'),
                    ),
                  ],
                ),
              ),
            ),
          )
        : IndexedStack(index: vm.currentTab, children: pages);

    return Scaffold(
      backgroundColor: Colors.white,
      body: showRateCardOnOpen
          ? _RateCardOnOpenTrigger(child: content)
          : content,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(child: BannerAdView()),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                top: BorderSide(color: Color(0xFFF1F3F7), width: 1.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      icon: Icons.timer_rounded,
                      label: 'Training',
                      isSelected: vm.currentTab == 0,
                      onTap: () => vm.setTab(0),
                    ),
                    _buildNavItem(
                      icon: Icons.explore_rounded,
                      label: 'Discover',
                      isSelected: vm.currentTab == 1,
                      onTap: () => vm.setTab(1),
                    ),
                    _buildNavItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Report',
                      isSelected: vm.currentTab == 2,
                      onTap: () => vm.setTab(2),
                    ),
                    _buildNavItem(
                      icon: Icons.person_rounded,
                      label: 'Settings',
                      isSelected: vm.currentTab == 3,
                      onTap: () => vm.setTab(3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const activeAccent = AppColors.primary;
    const inactiveGrey = AppColors.textSecondary;

    void activate() {
      HapticFeedback.selectionClick();
      onTap();
    }

    return Expanded(
      child: Semantics(
        container: true,
        button: true,
        selected: isSelected,
        label: '$label tab',
        onTap: activate,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: InkWell(
              onTap: activate,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 24,
                      color: isSelected ? activeAccent : inactiveGrey,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isSelected ? activeAccent : inactiveGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RateCardOnOpenTrigger extends StatefulWidget {
  const _RateCardOnOpenTrigger({required this.child});

  final Widget child;

  @override
  State<_RateCardOnOpenTrigger> createState() => _RateCardOnOpenTriggerState();
}

class _RateCardOnOpenTriggerState extends State<_RateCardOnOpenTrigger> {
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_shown) {
      _shown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showRateCollectionDialog(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
