import 'dart:io';
import 'dart:ui' as ui;
import 'package:fitness_pro/core/routes/app_routes.dart';
import 'package:fitness_pro/data/models/exercise.dart';
import 'package:fitness_pro/data/models/challenge_artwork.dart';
import 'package:fitness_pro/data/models/challenge_poster.dart';
import 'package:fitness_pro/widgets/challenge_poster_card.dart';
import 'package:fitness_pro/data/models/training_challenges.dart';
import 'package:fitness_pro/data/models/user_profile.dart';
import 'package:fitness_pro/data/repositories/onboarding_repository.dart';
import 'package:fitness_pro/viewmodels/home_viewmodel.dart';
import 'package:fitness_pro/views/home/pages/challenge_page.dart';
import 'package:fitness_pro/views/home/pages/training_page.dart';
import 'package:fitness_pro/views/workouts/challenge_day_page.dart';
import 'package:fitness_pro/views/workouts/training_workout_page.dart';
import 'package:fitness_pro/widgets/training_feature_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = File('C:/Windows/Fonts/arial.ttf');
    if (font.existsSync()) {
      await (FontLoader('ChallengeTest')..addFont(
            Future.value(ByteData.sublistView(font.readAsBytesSync())),
          ))
          .load();
    }
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Widget app(Widget home, {double scale = 1}) => MaterialApp(
    theme: ThemeData(fontFamily: 'ChallengeTest'),
    onGenerateRoute: AppRoutes.onGenerateRoute,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: true, textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: home,
  );
  test(
    'All includes every explicit challenge once, including all featured cards',
    () {
      final all = TrainingChallenges.forProfile(null);
      expect(all.map((item) => item.workoutId).toSet(), hasLength(all.length));
      expect(
        all.map((item) => item.workoutId),
        containsAll([
          'intense_belly_fat_burn',
          'lose_weight_for_men',
          'lose_weight_for_women',
          ...TrainingChallenges.featured().map((item) => item.workoutId),
        ]),
      );
      for (final item in all) {
        expect(item.workout.exerciseIds, isNotEmpty);
      }
      expect(all.where((item) => item.referenceDay), hasLength(1));
    },
  );
  test('Goal badges use explicit goals rather than words in titles', () {
    final all = TrainingChallenges.catalog;
    expect(
      all
          .where((item) => item.matches('Build Muscle'))
          .map((item) => item.workoutId),
      contains('calisthenics_plan'),
    );
    expect(
      all
          .where((item) => item.matches('Lose Weight'))
          .map((item) => item.workoutId),
      containsAll([
        'calisthenics_plan',
        'lose_weight_for_men',
        'lose_weight_for_women',
      ]),
    );
    expect(
      all
          .where((item) => item.matches('Build Muscle'))
          .map((item) => item.workoutId),
      isNot(contains('lose_weight_for_men')),
    );
    expect(
      all
          .where((item) => item.matches('Dumbbell'))
          .every(
            (item) =>
                item.workout.equipment.contains(ExerciseEquipment.dumbbell),
          ),
      true,
    );
    expect(
      all
          .where((item) => item.matches('Abs'))
          .every((item) => item.workout.focus.contains(ExerciseFocus.abs)),
      true,
    );
    for (final badge in TrainingChallenges.filters) {
      expect(
        all.where((item) => item.matches(badge)),
        isNotEmpty,
        reason: badge,
      );
    }
  });
  test('Every catalog challenge has its own bundled workout artwork', () {
    final images = TrainingChallenges.catalog.map((item) => item.workout.image);
    expect(images.toSet(), hasLength(TrainingChallenges.catalog.length));
    for (final image in images) {
      expect(File(image).existsSync(), isTrue, reason: image);
      expect(image, startsWith('assets/images/workouts/'));
    }
  });
  test('male reference poster is a transparent athlete cutout', () async {
    final workout = TrainingChallenges.catalog
        .firstWhere((item) => item.workoutId == 'intense_belly_fat_burn')
        .workout;
    expect(
      challengePosterArtwork(workout, Gender.male),
      intenseBellyFatBurnMaleCutout,
    );
    expect(
      challengePosterArtwork(workout, null),
      intenseBellyFatBurnMaleCutout,
    );
    expect(
      challengePosterArtwork(workout, Gender.female),
      isNot(intenseBellyFatBurnMaleCutout),
    );
    final bytes = await File(intenseBellyFatBurnMaleCutout).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    int alphaAt(int x, int y) => rgba.getUint8((y * image.width + x) * 4 + 3);
    expect(alphaAt(0, 0), 0);
    expect(alphaAt(100, 600), 0);
    expect(alphaAt(600, 600), greaterThan(0));
    image.dispose();
    codec.dispose();
  });
  testWidgets('reference Challenge card displays the male cutout', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const Scaffold(body: ReferenceChallengeCard())),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChallengePosterCard>(find.byType(ChallengePosterCard))
          .image,
      intenseBellyFatBurnMaleCutout,
    );
  });
  test(
    'Every poster has unique bundled artwork for each profile selection',
    () {
      for (final gender in [Gender.male, Gender.female, null]) {
        final images = TrainingChallenges.catalog
            .map((item) => challengePosterArtwork(item.workout, gender))
            .toList();
        expect(images.toSet(), hasLength(TrainingChallenges.catalog.length));
        for (final image in images) {
          expect(File(image).existsSync(), isTrue, reason: image);
        }
      }
    },
  );
  test('Male artwork is unique, bundled and preserves other selections', () {
    final images = <String>{};
    for (final item in TrainingChallenges.catalog) {
      final image = challengeArtwork(item.workout, Gender.male);
      expect(File(image).existsSync(), isTrue, reason: image);
      images.add(image);
      if (maleChallengeArtworkIds.contains(item.workoutId)) {
        expect(image, endsWith('_male.webp'));
        expect(image, isNot(item.workout.image));
      }
      expect(challengeArtwork(item.workout, Gender.female), item.workout.image);
      expect(challengeArtwork(item.workout, null), item.workout.image);
    }
    expect(images, hasLength(TrainingChallenges.catalog.length));
  });
  test('Female profiles only receive cards with female poster artwork', () {
    final female = TrainingChallenges.forProfile(
      const UserProfile(gender: Gender.female),
    );
    expect(female, isNotEmpty);
    expect(female.map((item) => item.workoutId).toList(), [
      'female_full_body_challenge',
      'female_sculpted_body_challenge',
      'female_calisthenics_plan',
      'female_get_fit_with_dumbbell',
      'female_lose_weight_for_women',
      'female_lower_body_challenge',
      'female_flat_belly_six_pack',
      'female_kegel_pelvic_firming',
      'female_height_increase_challenge',
      'female_intense_belly_fat_blast',
    ]);
    expect(
      female.map((item) => item.workoutId),
      isNot(contains('lose_weight_for_men')),
    );
    expect(female.where((item) => item.referenceDay), isEmpty);
    final images = <String>{};
    for (final item in female) {
      final image = challengePosterArtwork(item.workout, Gender.female);
      images.add(image);
      expect(item.workout.exerciseIds, isNotEmpty);
      expect(hasFemaleChallengePoster(item.workoutId), isTrue);
      expect(image, contains('_female.webp'));
      expect(File(image).existsSync(), isTrue, reason: image);
    }
    expect(images, hasLength(female.length));
  });
  testWidgets('Female challenge screen hides male and Day 1 cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const ChallengePage(profile: UserProfile(gender: Gender.female))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ReferenceChallengeCard), findsNothing);
    final cards = tester.widgetList<TrainingChallengeCard>(
      find.byType(TrainingChallengeCard),
    );
    expect(cards, isNotEmpty);
    for (final card in cards) {
      expect(hasFemaleChallengePoster(card.workout.id), isTrue);
      expect(
        challengePosterArtwork(card.workout, Gender.female),
        contains('_female.webp'),
      );
    }
    expect(find.text('LOSE WEIGHT\nFOR MEN'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Female Training carousel uses only the ten female cards', (
    tester,
  ) async {
    final repository = OnboardingRepository();
    await repository.saveProfile(const UserProfile(gender: Gender.female));
    final vm = HomeViewModel(repository);
    await tester.runAsync(vm.load);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: vm, child: app(const TrainingPage())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ReferenceChallengeCard), findsNothing);
    final cards = tester.widgetList<TrainingChallengeCard>(
      find.byType(TrainingChallengeCard),
    );
    expect(
      cards.map((card) => card.workout.id).toList(),
      TrainingChallenges.femaleCatalog.map((item) => item.workoutId).toList(),
    );
    await tester.pumpWidget(const SizedBox());
    vm.dispose();
  });
  testWidgets('Female challenge opens its matching workout and image', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const ChallengePage(profile: UserProfile(gender: Gender.female))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('START WORKOUT').first);
    await tester.pumpAndSettle();
    final page = tester.widget<TrainingWorkoutPage>(
      find.byType(TrainingWorkoutPage),
    );
    expect(page.workout.id, 'female_full_body_challenge');
    expect(
      page.challengeImage,
      femaleChallengePosterAssets['female_full_body_challenge'],
    );
  });
  testWidgets('Male selection is used when rendering challenge thumbnails', (
    tester,
  ) async {
    final workout = TrainingChallenges.catalog
        .firstWhere((item) => item.workoutId == 'get_ripped_with_dumbbell')
        .workout;
    for (final gender in [Gender.male, Gender.female]) {
      await tester.pumpWidget(
        app(
          Scaffold(
            body: TrainingChallengeCard(workout: workout, gender: gender),
          ),
        ),
      );
      final image = tester.widget<Image>(
        find.descendant(
          of: find.byType(TrainingChallengeCard),
          matching: find.byType(Image),
        ),
      );
      expect(
        ((image.image as ResizeImage).imageProvider as AssetImage).assetName,
        challengePosterArtwork(workout, gender),
      );
    }
  });
  testWidgets('Customized cards show a large avatar matched to their workout', (
    tester,
  ) async {
    final workout = TrainingChallenges.catalog
        .firstWhere((item) => item.calisthenics)
        .workout;
    await tester.pumpWidget(
      app(
        Scaffold(
          body: TrainingChallengeCard(workout: workout, customized: true),
        ),
      ),
    );
    final poster = tester.widget<ChallengePosterCard>(
      find.byType(ChallengePosterCard),
    );
    expect(poster.image, challengePosterArtwork(workout, null));
    expect(poster.kicker, 'CUSTOMIZED FOR YOU');
    final avatar = tester.getRect(
      find.byKey(const ValueKey('challenge-poster-avatar')),
    );
    final surface = tester.getRect(
      find.byKey(const ValueKey('challenge-poster-surface')),
    );
    expect(avatar.top, lessThan(surface.top));
    expect(avatar.height, 190);
  });
  testWidgets(
    'Training Challenge arrow opens detailed cards and every badge filters the list',
    (tester) async {
      final vm = HomeViewModel(OnboardingRepository());
      await tester.runAsync(vm.load);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: vm,
          child: app(const TrainingPage()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('See all Challenge'));
      await tester.tap(find.byTooltip('See all Challenge'));
      await tester.pumpAndSettle();
      expect(find.byType(ChallengePage), findsOneWidget);
      for (final badge in TrainingChallenges.filters) {
        final chip = find.byKey(ValueKey('challenge-filter-$badge'));
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(tester.widget<ChoiceChip>(chip).selected, true);
        final expected = TrainingChallenges.catalog
            .where((item) => item.matches(badge))
            .length;
        expect(
          find.text('$expected ${expected == 1 ? 'challenge' : 'challenges'}'),
          findsOneWidget,
        );
        for (final card in tester.widgetList<TrainingChallengeCard>(
          find.byType(TrainingChallengeCard),
        )) {
          expect(
            TrainingChallenges.catalog
                .singleWhere((item) => item.workoutId == card.workout.id)
                .matches(badge),
            true,
          );
        }
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      vm.dispose();
    },
  );
  testWidgets('Every available card can be reached by scrolling All', (
    tester,
  ) async {
    await tester.pumpWidget(app(const ChallengePage()));
    await tester.pumpAndSettle();
    for (final item in TrainingChallenges.catalog) {
      final card = find.byKey(ValueKey('challenge-card-${item.workoutId}'));
      await tester.scrollUntilVisible(
        card,
        400,
        scrollable: find.byType(Scrollable).last,
      );
      expect(card, findsOneWidget);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'Reference card keeps Day 1 destination; other challenges open real workout details',
    (tester) async {
      await tester.pumpWidget(app(const ChallengePage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('START DAY 1'));
      await tester.pumpAndSettle();
      expect(find.byType(ChallengeDayPage), findsOneWidget);
      Navigator.of(tester.element(find.byType(ChallengeDayPage))).pop();
      await tester.pumpAndSettle();
      final chip = find.byKey(const ValueKey('challenge-filter-Calisthenics'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('START WORKOUT'));
      await tester.tap(find.text('START WORKOUT'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TrainingWorkoutPage>(find.byType(TrainingWorkoutPage))
            .workout
            .id,
        'calisthenics_plan',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  for (final config in [(320.0, 640.0, 2.0), (844.0, 390.0, 1.0)]) {
    testWidgets('Challenge cards and badges fit $config', (tester) async {
      tester.view.physicalSize = Size(config.$1, config.$2);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        app(
          const ChallengePage(
            profile: UserProfile(level: FitnessLevel.beginner),
          ),
          scale: config.$3,
        ),
      );
      await tester.pumpAndSettle();
      final chip = find.byKey(const ValueKey('challenge-filter-Build Muscle'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('START WORKOUT').first,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
