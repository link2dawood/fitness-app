import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/analytics/app_analytics.dart';
import '../../core/ads/ad_helper.dart';

Future<void> openPrivacyPolicy(BuildContext context) async {
  final uri = Uri.parse(
    'https://forge-fitness-pro-website.vercel.app/privacy-policy/',
  );
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Keep the choices available even when there is no browser.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the Privacy Policy link.')),
    );
  }
}

Future<void> chooseAnalytics(
  BuildContext context, {
  bool firstRun = false,
}) async {
  final previous = await AppAnalytics.choice();
  if (firstRun && previous != null) {
    if (previous) await AppAnalytics.restore();
    return;
  }
  if (!context.mounted) return;
  final answer = await showDialog<bool>(
    context: context,
    barrierDismissible: !firstRun,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.privacy_tip_outlined),
      title: const Text('Your privacy choices'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Allow Fitness Pro to use Google Firebase Analytics to measure app opens and usage on this device?',
          ),
          const SizedBox(height: 12),
          const Text(
            'Analytics is optional. You can change your choice in General Settings.',
          ),
          if (AdHelper.isSupportedPlatform) ...[
            const SizedBox(height: 12),
            const Text(
              'Ad preferences are handled separately by Google where required.',
            ),
          ],
          if (previous != null) ...[
            const SizedBox(height: 12),
            Text(previous ? 'Analytics is on.' : 'Analytics is off.'),
          ],
          TextButton(
            onPressed: () => openPrivacyPolicy(context),
            child: const Text('Privacy Policy'),
          ),
        ],
      ),
      actions: [
        for (final allow in [false, true])
          OutlinedButton(
            onPressed: () => Navigator.pop(context, allow),
            child: Text(allow ? 'Allow analytics' : 'No thanks'),
          ),
      ],
    ),
  );
  if (answer != null) await AppAnalytics.save(answer);
}
