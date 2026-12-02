import 'exercise.dart';
import 'training_workout.dart';

class DiscoverWorkoutCard {
  const DiscoverWorkoutCard(this.workoutId, this.image);
  final String workoutId, image;
  TrainingWorkout get workout => DiscoverCatalog.workout(workoutId);
}

class DiscoverCollection {
  const DiscoverCollection(
    this.id,
    this.title, {
    this.workoutIds,
    this.focus,
    this.equipmentOnly = false,
  });
  final String id, title;
  final List<String>? workoutIds;
  final Set<ExerciseFocus>? focus;
  final bool equipmentOnly;
  List<TrainingWorkout> get workouts => workoutIds != null
      ? workoutIds!.map(DiscoverCatalog.workout).toList()
      : trainingWorkouts
            .where(
              (w) =>
                  (!equipmentOnly ||
                      w.equipment.any(
                        (e) =>
                            e != ExerciseEquipment.none &&
                            e != ExerciseEquipment.mat,
                      )) &&
                  (focus == null || w.focus.any(focus!.contains)),
            )
            .toList();
}

class DiscoverCatalog {
  static const heroWorkoutId = 'beginner_chest_workout';
  static TrainingWorkout workout(String id) => trainingWorkouts.firstWhere(
    (w) => w.id == id,
    orElse: () =>
        throw ArgumentError.value(id, 'id', 'Unknown Discover workout'),
  );
  static const collections = <DiscoverCollection>[
    DiscoverCollection(
      'stay_active',
      'Stay active, stay in shape',
      workoutIds: [
        'morning_warm_up',
        'before_workout_warm_up',
        'full_body_stretching',
        'back_stretching',
        'sleepy_time_stretching',
      ],
    ),
    DiscoverCollection('with_equipment', 'With Equipment', equipmentOnly: true),
    DiscoverCollection('focus_chest', 'Chest', focus: {ExerciseFocus.chest}),
    DiscoverCollection(
      'focus_arm_shoulder',
      'Arm & Shoulder',
      focus: {ExerciseFocus.arm, ExerciseFocus.shoulder},
    ),
    DiscoverCollection(
      'focus_glutes_leg',
      'Butt & Leg',
      focus: {ExerciseFocus.glutes, ExerciseFocus.leg},
    ),
    DiscoverCollection('focus_abs', 'Six pack', focus: {ExerciseFocus.abs}),
  ];
  static DiscoverCollection collection(String id) => collections.firstWhere(
    (c) => c.id == id,
    orElse: () =>
        throw ArgumentError.value(id, 'id', 'Unknown Discover collection'),
  );

  static const List<List<DiscoverWorkoutCard>> picks = [
    [
      DiscoverWorkoutCard(
        'beginner_chest_workout',
        'assets/images/workouts/hiit_fat_burning.webp',
      ),
      DiscoverWorkoutCard('abs_beginner', 'assets/images/workouts/abs.webp'),
    ],
    [
      DiscoverWorkoutCard(
        'build_wider_shoulders',
        'assets/images/workouts/shoulder_tension_relief.webp',
      ),
      DiscoverWorkoutCard(
        'belly_fat_burner_hiit_intermediate',
        'assets/images/workouts/squat.webp',
      ),
    ],
    [
      DiscoverWorkoutCard(
        'full_body_muscle_growth',
        'assets/images/workouts/full_body_muscle_growth.webp',
      ),
      DiscoverWorkoutCard(
        'abs_intermediate',
        'assets/images/workouts/dumbbell_abs_shaper.webp',
      ),
    ],
    [
      DiscoverWorkoutCard(
        'fat_burning_hiit',
        'assets/images/workouts/belly_fat_burn.webp',
      ),
    ],
  ];
  static const List<DiscoverWorkoutCard> beginners = [
    DiscoverWorkoutCard(
      'beginner_arm_routine',
      'assets/images/workouts/discover_arm_workout.webp',
    ),
    DiscoverWorkoutCard(
      'beginner_abs_shred',
      'assets/images/workouts/discover_abs_outdoor.webp',
    ),
    DiscoverWorkoutCard(
      'build_wider_shoulders',
      'assets/images/workouts/shoulder_tension_relief.webp',
    ),
    DiscoverWorkoutCard(
      'lose_fat_no_jumping',
      'assets/images/workouts/lower_body.webp',
    ),
    DiscoverWorkoutCard(
      'beginner_back_builder',
      'assets/images/workouts/beginner_back_builder.webp',
    ),
    DiscoverWorkoutCard(
      'beginner_chest_workout',
      'assets/images/workouts/beginner_chest_workout.webp',
    ),
    DiscoverWorkoutCard(
      'beginner_chest_sculpt',
      'assets/images/workouts/shredded_arms.webp',
    ),
    DiscoverWorkoutCard(
      'abs_beginner',
      'assets/images/workouts/discover_12min_classic.webp',
    ),
  ];
  static const List<List<DiscoverWorkoutCard>> fast = [
    [
      DiscoverWorkoutCard(
        'before_workout_warm_up',
        'assets/images/workouts/discover_warmup_lunge.webp',
      ),
      DiscoverWorkoutCard(
        'full_body_shred',
        'assets/images/workouts/discover_12min_classic.webp',
      ),
    ],
    [
      DiscoverWorkoutCard('6_min_tabata', 'assets/images/workouts/squat.webp'),
      DiscoverWorkoutCard(
        '3_exercises_lose_belly_fat',
        'assets/images/workouts/belly_fat_burn.webp',
      ),
    ],
    [
      DiscoverWorkoutCard(
        '7_min_hiit_fat_burning',
        'assets/images/workouts/hiit_fat_burning.webp',
      ),
      DiscoverWorkoutCard('abs_intermediate', 'assets/images/workouts/abs.webp'),
    ],
    [
      DiscoverWorkoutCard(
        '7_min_hiit_fat_burning',
        'assets/images/workouts/hiit_fat_burning.webp',
      ),
      DiscoverWorkoutCard('abs_beginner', 'assets/images/workouts/abs.webp'),
    ],
    [
      DiscoverWorkoutCard(
        'full_body_muscle_growth',
        'assets/images/workouts/full_body_muscle_growth.webp',
      ),
    ],
  ];
  static const List<DiscoverWorkoutCard> challenges = [
    DiscoverWorkoutCard(
      'abs_advanced',
      'assets/images/workouts/discover_killer_core.webp',
    ),
    DiscoverWorkoutCard(
      'full_body_challenge',
      'assets/images/workouts/discover_brutal_hiit.webp',
    ),
    DiscoverWorkoutCard(
      'build_wider_shoulders',
      'assets/images/workouts/shoulder_tension_relief.webp',
    ),
    DiscoverWorkoutCard('six_pack_challenge', 'assets/images/workouts/abs.webp'),
    DiscoverWorkoutCard(
      'killer_chest_routine',
      'assets/images/workouts/beginner_chest_workout.webp',
    ),
    DiscoverWorkoutCard(
      'massive_body_challenge',
      'assets/images/workouts/massive_body.webp',
    ),
    DiscoverWorkoutCard(
      '10_min_shredded_arms',
      'assets/images/workouts/discover_arm_workout.webp',
    ),
    DiscoverWorkoutCard(
      'belly_fat_burner_hiit_advanced',
      'assets/images/workouts/belly_fat_burn.webp',
    ),
    DiscoverWorkoutCard(
      'full_body_shred',
      'assets/images/workouts/full_body_muscle_growth.webp',
    ),
    DiscoverWorkoutCard(
      'fat_burning_hiit',
      'assets/images/workouts/discover_brutal_hiit.webp',
    ),
  ];
  static const List<List<DiscoverWorkoutCard>> stretch = [
    [
      DiscoverWorkoutCard(
        'neck_shoulder_tension_relief',
        'assets/images/workouts/neck_shoulder_tension_relief.webp',
      ),
      DiscoverWorkoutCard(
        'lower_body_stretching',
        'assets/images/workouts/knee_pain_relief.webp',
      ),
    ],
    [
      DiscoverWorkoutCard(
        'upper_body_stretching',
        'assets/images/workouts/upper_body_stretching.webp',
      ),
      DiscoverWorkoutCard(
        'back_stretching',
        'assets/images/workouts/stretch_sleepy.webp',
      ),
    ],
    [
      DiscoverWorkoutCard(
        'lower_body_stretching',
        'assets/images/workouts/lower_body.webp',
      ),
      DiscoverWorkoutCard(
        'back_stretching',
        'assets/images/workouts/back_builder.webp',
      ),
    ],
    [
      DiscoverWorkoutCard(
        'full_body_stretching',
        'assets/images/workouts/stretch_shoulder.webp',
      ),
      DiscoverWorkoutCard(
        'shoulder_tension_relief',
        'assets/images/workouts/shoulder_tension_relief.webp',
      ),
    ],
    [
      DiscoverWorkoutCard(
        'morning_warm_up',
        'assets/images/workouts/stretch_warmup.webp',
      ),
      DiscoverWorkoutCard(
        'sleepy_time_stretching',
        'assets/images/workouts/back_sb.webp',
      ),
    ],
  ];
  static List<DiscoverWorkoutCard> get workoutCards => [
    const DiscoverWorkoutCard(
      heroWorkoutId,
      'assets/images/workouts/hiit_fat_burning.webp',
    ),
    ...picks.expand((g) => g),
    ...beginners,
    ...fast.expand((g) => g),
    ...challenges,
    ...stretch.expand((g) => g),
  ];
}
