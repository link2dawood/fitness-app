import 'package:fitness_pro/data/models/user_profile.dart';
import 'package:fitness_pro/views/home/pages/just_for_you_page.dart';
import 'package:fitness_pro/views/home/pages/training_collection_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final gender in [Gender.male, Gender.female]) {
    testWidgets('Just For You shows rounded-square photos for ${gender.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: JustForYouPage(
            profile: UserProfile(
              gender: gender,
              level: FitnessLevel.beginner,
              focusAreas: const {FocusArea.fullBody},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final page = tester.widget<TrainingCollectionPage>(
        find.byType(TrainingCollectionPage),
      );
      expect(page.workouts, hasLength(12));
      for (final workout in page.workouts) {
        final row = find.byWidgetPredicate(
          (w) => w is TrainingWorkoutTile && w.workout == workout,
        );
        await tester.scrollUntilVisible(row, 100);
        final frame = find.descendant(
          of: row,
          matching: find.byType(ClipRRect),
        );
        expect(tester.getSize(frame), const Size.square(56));
        expect(tester.widget<ClipRRect>(frame).borderRadius, BorderRadius.circular(12));
        final photo = tester.widget<Image>(
          find.descendant(of: frame, matching: find.byType(Image)),
        );
        final asset = (photo.image as ResizeImage).imageProvider as AssetImage;
        expect(asset.assetName, startsWith('assets/images/workouts/'));
      }
    });
  }
}
