import 'package:flutter/material.dart';

import '../../core/settings/general_settings.dart';
import '../../core/ads/ad_consent.dart';
import '../../core/ads/ad_helper.dart';
import 'privacy_choices.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';

class GeneralSettingsView extends StatefulWidget {
  const GeneralSettingsView({super.key});
  @override
  State<GeneralSettingsView> createState() => _GeneralSettingsViewState();
}

class _GeneralSettingsViewState extends State<GeneralSettingsView> {
  final settings = GeneralSettings.instance;
  bool _busy = false;

  Future<void> _perform(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This action could not be completed on this device. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reminder() {
    Navigator.of(context).pushNamed(AppRoutes.reminders);
  }

  Future<void> _units() async {
    var weight = settings.weightImperial;
    var height = settings.heightImperial;
    final save = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Metric & Imperial Units',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(ctx).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Weight',
                  style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface),
                ),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('kg')),
                    ButtonSegment(value: true, label: Text('lbs')),
                  ],
                  selected: {weight},
                  style: ButtonStyle(
                    foregroundColor: WidgetStatePropertyAll(
                      Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                  onSelectionChanged: (value) =>
                      update(() => weight = value.single),
                ),
                const SizedBox(height: 24),
                Text(
                  'Height',
                  style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface),
                ),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('cm')),
                    ButtonSegment(value: true, label: Text('ft / in')),
                  ],
                  selected: {height},
                  style: ButtonStyle(
                    foregroundColor: WidgetStatePropertyAll(
                      Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                  onSelectionChanged: (value) =>
                      update(() => height = value.single),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || save != true) return;
    await _perform(() => settings.setUnits(weight: weight, height: height));
  }

  Future<void> _theme() async {
    final selected = await showModalBottomSheet<ThemeMode>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(ctx).colorScheme.onSurface,
                ),
              ),
            ),
            for (final option in const [
              (ThemeMode.light, 'Light', Icons.light_mode_outlined),
              (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
              (ThemeMode.system, 'Use device setting', Icons.settings_outlined),
            ])
              RadioListTile<ThemeMode>(
                value: option.$1,
                groupValue: settings.themeMode,
                title: Text(
                  option.$2,
                  style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface),
                ),
                secondary: Icon(
                  option.$3,
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
                onChanged: (value) => Navigator.of(ctx).pop(value),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (!mounted || selected == null) return;
    await _perform(() => settings.setThemeMode(selected));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        return Scaffold(
        backgroundColor: colors.surface,
        appBar: AppBar(
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          foregroundColor: colors.onSurface,
          title: Text(
            'General Settings',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(
              height: 1,
              color: colors.outlineVariant,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _row(
              Icons.alarm_outlined,
              'Remind me to work out every day',
              _reminder,
            ),
            _row(Icons.straighten_outlined, 'Metric & Imperial Units', _units),
            _row(Icons.palette_outlined, 'Theme', _theme),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 14,
              ),
              secondary: Icon(
                Icons.stay_current_portrait,
                color: colors.onSurfaceVariant,
                size: 28,
              ),
              title: Text(
                'Keep the screen on',
                style: TextStyle(
                  fontSize: 17,
                  color: colors.onSurface,
                ),
              ),
              value: settings.keepScreenOn,
              activeTrackColor: AppColors.primary,
              onChanged: _busy
                  ? null
                  : (value) => _perform(() => settings.setKeepScreenOn(value)),
            ),
            Divider(
              height: 1,
              color: colors.outlineVariant,
            ),
            _row(Icons.visibility_outlined, 'Privacy Policy', () => openPrivacyPolicy(context)),
            if (AdHelper.isSupportedPlatform || kIsWeb)
              _row(Icons.insights_outlined, 'Analytics preferences',
                  () => _perform(() => chooseAnalytics(context))),
            if (AdHelper.isSupportedPlatform)
              ListenableBuilder(
                listenable: AdConsent.instance,
                builder: (_, _) {
                  final ads = AdConsent.instance;
                  if (ads.busy) return const LinearProgressIndicator();
                  if (!ads.optionsRequired && !ads.failed) return const SizedBox.shrink();
                  return _row(Icons.privacy_tip_outlined,
                      ads.failed ? 'Retry ad privacy check' : 'Ad privacy options',
                      () => ads.refresh(review: !ads.failed));
                },
              ),
          ],
        ),
        );
      },
    );
  }

  Widget _row(IconData icon, String title, VoidCallback onTap) => Column(
    children: [
      ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        leading: Icon(
          icon,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          size: 28,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 17,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        onTap: _busy ? null : onTap,
      ),
      Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    ],
  );
}
