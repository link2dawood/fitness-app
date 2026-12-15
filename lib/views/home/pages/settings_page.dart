import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/analytics/app_analytics.dart';
import '../../../core/analytics/crash_analytics.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/supabase/cloud_sync.dart';
import '../../../viewmodels/home_viewmodel.dart';
import '../../../widgets/rate_collection_dialog.dart';
import '../../../widgets/pro_button.dart';
import '../../settings/feature_suggestions_sheet.dart';
import '../../settings/language_options_dialog.dart';
import '../../../core/settings/general_settings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  void _showUnavailable(String feature, String reason) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(feature),
        content: Text(reason),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showBackupAndRestoreModal(BuildContext context) {
    final status = CloudSync.status.value;
    _showUnavailable(
      'Backup & Restore',
      '${_syncStatusLabel(status)}. ${CloudSync.accountLabel}.',
    );
  }

  String _syncStatusLabel(CloudSyncStatus status) => switch (status) {
    CloudSyncStatus.synced => 'Your changes are synced',
    CloudSyncStatus.syncing => 'Syncing your changes',
    CloudSyncStatus.pending => 'Sync pending; your changes are saved on this device',
    CloudSyncStatus.offline => 'You appear to be offline; your changes are saved on this device',
    CloudSyncStatus.signInRequired =>
      'Cloud sign-in is required; your changes are saved on this device',
  };

  IconData _syncStatusIcon(CloudSyncStatus status) => switch (status) {
    CloudSyncStatus.synced => Icons.cloud_done_rounded,
    CloudSyncStatus.syncing => Icons.cloud_sync_rounded,
    CloudSyncStatus.pending => Icons.cloud_upload_rounded,
    CloudSyncStatus.offline => Icons.cloud_off_rounded,
    CloudSyncStatus.signInRequired => Icons.cloud_queue_rounded,
  };

  Color _syncStatusColor(CloudSyncStatus status) => switch (status) {
    CloudSyncStatus.synced => const Color(0xFF16A34A),
    CloudSyncStatus.syncing => const Color(0xFF2563EB),
    CloudSyncStatus.pending => const Color(0xFFD97706),
    CloudSyncStatus.offline => const Color(0xFFDC2626),
    CloudSyncStatus.signInRequired => const Color(0xFF6B7280),
  };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          'SETTINGS',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
            color: Color(0xFF111827),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // ── 1. Main Settings Card ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<CloudSyncStatus>(
                  valueListenable: CloudSync.status,
                  builder: (context, status, _) {
                    final color = _syncStatusColor(status);
                    final canRetry = status != CloudSyncStatus.syncing &&
                        status != CloudSyncStatus.synced;
                    return GestureDetector(
                      onTap: () => _showBackupAndRestoreModal(context),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(_syncStatusIcon(status), color: color, size: 22),
                              const SizedBox(width: 8),
                              const Text(
                                'Backup & Restore',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const Spacer(),
                              if (canRetry)
                                TextButton(
                                  onPressed: () => CloudSync.retry(),
                                  child: const Text('Retry'),
                                ),
                            ],
                          ),
                          Text(
                            _syncStatusLabel(status),
                            style: TextStyle(
                              fontSize: 13,
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            CloudSync.accountLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 18),

                // GO PREMIUM Button
                _buildGoPremiumButton(context),

                const SizedBox(height: 16),
                const Divider(color: Color(0xFFF3F4F6), height: 1),
                const SizedBox(height: 8),

                // Menu items inside Card 1
                _buildSettingTile(
                  iconBgColor: const Color(0xFF4CAF50),
                  icon: Icons.water_drop_rounded,
                  title: 'Workout Settings',
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    await Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.workoutSettings);
                    if (!context.mounted) return;
                    await vm.load();
                  },
                ),
                const Divider(color: Color(0xFFF9FAFB), height: 1),
                _buildSettingTile(
                  iconBgColor: const Color(0xFF2196F3),
                  icon: Icons.settings_rounded,
                  title: 'General Settings',
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.generalSettings),
                ),
                const Divider(color: Color(0xFFF9FAFB), height: 1),
                _buildSettingTile(
                  iconBgColor: const Color(0xFFFFA000),
                  icon: Icons.mic_rounded,
                  title: 'Voice Options (TTS)',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.voiceOptions),
                ),
                const Divider(color: Color(0xFFF9FAFB), height: 1),
                _buildSettingTile(
                  iconBgColor: const Color(0xFF00BCD4),
                  icon: Icons.chat_bubble_rounded,
                  title: 'Suggest Other Features',
                  onTap: () => showFeatureSuggestions(context),
                ),
                const Divider(color: Color(0xFFF9FAFB), height: 1),
                ListenableBuilder(
                  listenable: GeneralSettings.instance,
                  builder: (context, _) => _buildSettingTile(
                    iconBgColor: const Color(0xFF7E57C2),
                    icon: Icons.public_rounded,
                    title: 'Language Options',
                    subtitle: GeneralSettings.instance.language.label,
                    onTap: () => showLanguageOptions(context),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── 2. Social & App Info Card ──────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSettingTile(
                  iconBgColor: const Color(0xFF607D8B),
                  icon: Icons.share_rounded,
                  title: 'Share with friends',
                  onTap: () => _showUnavailable(
                    'Share with friends',
                    'Sharing requires a published app store link.',
                  ),
                ),
                const Divider(color: Color(0xFFF9FAFB), height: 1),
                _buildSettingTile(
                  iconBgColor: const Color(0xFF607D8B),
                  icon: Icons.star_rounded,
                  title: 'Rate us',
                  onTap: () => showRateCollectionDialog(context),
                ),
                const Divider(color: Color(0xFFF9FAFB), height: 1),
                _buildSettingTile(
                  iconBgColor: const Color(0xFF607D8B),
                  icon: Icons.edit_rounded,
                  title: 'Feedback',
                  onTap: () => _showUnavailable(
                    'Feedback',
                    'Feedback requires a configured support contact.',
                  ),
                ),
                const Divider(color: Color(0xFFF9FAFB), height: 1),
                _buildSettingTile(
                  iconBgColor: const Color(0xFF607D8B),
                  icon: Icons.block_rounded,
                  title: 'Remove Ads',
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.pro);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // App Version Text
          Center(
            child: FutureBuilder<PackageInfo>(
              future: _packageInfo,
              builder: (context, snapshot) {
                final info = snapshot.data;
                final label = info != null && info.version.isNotEmpty
                    ? 'Version ${info.version}${info.buildNumber.isEmpty ? '' : ' (build ${info.buildNumber})'}'
                    : snapshot.connectionState == ConnectionState.done
                    ? 'Version unavailable'
                    : 'Loading version…';
                return Text(
                  label,
                  key: const ValueKey('settings-app-version'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF9CA3AF),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // Reset Onboarding Option
          Center(
            child: TextButton.icon(
              onPressed: () async {
                try {
                  await vm.resetOnboarding();
                  if (!context.mounted) return;
                  Navigator.of(context).pushReplacementNamed(AppRoutes.splash);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Could not reset your profile. Please retry.',
                        ),
                      ),
                    );
                  }
                }
              },
              icon: const Icon(
                Icons.restart_alt_rounded,
                color: Colors.redAccent,
                size: 18,
              ),
              label: const Text(
                'Reset Onboarding Data',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          if (kDebugMode) ...[
            ElevatedButton(
              onPressed: () async {
                await CrashAnalytics.captureException(
                  StateError('Sentry test exception'),
                  StackTrace.current,
                  context: 'settings_test_button',
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      CrashAnalytics.isConfigured
                          ? 'Test exception sent to Sentry.'
                          : 'Sentry is disabled for this build.',
                    ),
                  ),
                );
              },
              child: const Text('Send Sentry Test Exception'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await AppAnalytics.logTestEvent();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppAnalytics.isAvailable
                          ? 'Analytics test event sent.'
                          : 'Analytics is unavailable on this platform.',
                    ),
                  ),
                );
              },
              child: const Text('Verify Firebase Analytics'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                try {
                  final rows = await SupabaseService.testConnection();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Supabase connected. Rows returned: ${rows.length}',
                      ),
                    ),
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Supabase error: $error')),
                  );
                }
              },
              child: const Text('Verify Supabase Connection'),
            ),
            ElevatedButton(
              onPressed: () async {
                String message;
                try {
                  final userId = await SupabaseService.requireUserId();
                  message = 'Supabase user ID: $userId';
                } catch (_) {
                  message =
                      'Sign-in failed. Check Supabase configuration and '
                      'Anonymous Sign-Ins, then retry.';
                }
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(message)));
              },
              child: const Text('Verify Supabase Sign-In'),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildGoPremiumButton(BuildContext context) {
    return ProButton(
      expanded: true,
      onPressed: () {
        HapticFeedback.selectionClick();
        Navigator.of(context).pushNamed(AppRoutes.pro);
      },
    );
  }

  Widget _buildSettingTile({
    required Color iconBgColor,
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11.0),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFD1D5DB),
                  size: 22,
                ),
          ],
        ),
      ),
    );
  }
}
