import 'dart:async';

import 'package:fitness_pro/core/ads/ad_consent.dart';
import 'package:fitness_pro/core/analytics/app_analytics.dart';
import 'package:fitness_pro/views/settings/privacy_choices.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestConsent extends AdConsent {
  final form = Completer<void>();
  bool eligible = true;
  int calls = 0;

  @override
  Future<void> collect(bool review) {
    calls++;
    return form.future;
  }

  @override
  Future<bool> canRequest() async => eligible;
}

void main() {
  testWidgets('ad checks block early requests, duplicates and revoked access', (
    tester,
  ) async {
    final ads = _TestConsent();
    final check = ads.refresh();
    await ads.refresh();
    expect(ads.calls, 1);
    expect(ads.allowed, isFalse);
    ads.form.complete();
    await check;
    expect(ads.allowed, isTrue);
    ads.eligible = false;
    final review = ads.refresh(review: true);
    expect(ads.allowed, isFalse);
    await review;
    expect(ads.allowed, isFalse);
  });

  testWidgets('form failure keeps ads disabled', (tester) async {
    final ads = _TestConsent();
    final check = ads.refresh();
    ads.form.completeError(StateError('offline'));
    await check;
    expect(ads.allowed, isFalse);
    expect(ads.failed, isTrue);
    expect(ads.busy, isFalse);
  });

  testWidgets('analytics refusal persists and preferences can reopen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    final prompt = chooseAnalytics(context, firstRun: true);
    await tester.pumpAndSettle();
    expect(find.text('Allow analytics'), findsOneWidget);
    await tester.tap(find.text('No thanks'));
    await tester.pumpAndSettle();
    await prompt;
    expect(await AppAnalytics.choice(), isFalse);
    await chooseAnalytics(context, firstRun: true);
    expect(find.byType(AlertDialog), findsNothing);
    final review = chooseAnalytics(context);
    await tester.pumpAndSettle();
    expect(find.text('Analytics is off.'), findsOneWidget);
    await tester.tap(find.text('No thanks'));
    await tester.pumpAndSettle();
    await review;
  });
}
