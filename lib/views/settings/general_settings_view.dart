import 'package:flutter/material.dart';

import '../../core/settings/general_settings.dart';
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
                const Text(
                  'Metric & Imperial Units',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 24),
                const Text('Weight'),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('kg')),
                    ButtonSegment(value: true, label: Text('lbs')),
                  ],
                  selected: {weight},
                  onSelectionChanged: (value) =>
                      update(() => weight = value.single),
                ),
                const SizedBox(height: 24),
                const Text('Height'),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('cm')),
                    ButtonSegment(value: true, label: Text('ft / in')),
                  ],
                  selected: {height},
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
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Text(
                'Appearance',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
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
                title: Text(option.$2),
                secondary: Icon(option.$3),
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

  void _privacy() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(title: const Text('Privacy Policy')),
          body: const SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fitness Pro Privacy Policy',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 16),
                Text(
                  'Last updated: December 2026\n\n'
                  'Fitness Pro provides guided fitness workouts, progress tracking, reminders, and related features. We collect information you enter, such as height, weight, gender preference, goals, measurements, workout history, custom workouts, and reminder settings.\n\n'
                  'The app may also process device and app information, usage and diagnostics, advertising information, and selected workout or measurement records when cloud synchronization is enabled. Fitness Pro may use Google Firebase Analytics, Sentry, Microsoft Clarity, Google AdMob, and Supabase.\n\n'
                  'Information is used to provide workouts, save progress, synchronize supported data, deliver reminders, improve reliability, understand feature usage, show and measure ads, and respond to support requests. Some information is stored locally on your device.\n\n'
                  'Local data remains on your device until you remove it, clear app storage, or uninstall the app. For cloud-data deletion requests or privacy questions, contact Forgenutritions@gmail.com.\n\n'
                  'Fitness Pro is not directed to children under 13. It is a workout and tracking tool, not medical advice.\n\n'
                  'The full policy is available at:\n'
                  'https://sites.google.com/view/fitnesspro-privacy-policy/privacy-policy',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          title: const Text(
            'General Settings',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(
              height: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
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
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 28,
              ),
              title: const Text(
                'Keep the screen on',
                style: TextStyle(fontSize: 17),
              ),
              value: settings.keepScreenOn,
              activeTrackColor: AppColors.primary,
              onChanged: _busy
                  ? null
                  : (value) => _perform(() => settings.setKeepScreenOn(value)),
            ),
            Divider(
              height: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            _row(Icons.visibility_outlined, 'Privacy Policy', _privacy),
          ],
        ),
      ),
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
        title: Text(title, style: const TextStyle(fontSize: 17)),
        onTap: _busy ? null : onTap,
      ),
      Divider(
        height: 1,
        color: Theme.of(context).colorScheme.outlineVariant,
      ),
    ],
  );
}
