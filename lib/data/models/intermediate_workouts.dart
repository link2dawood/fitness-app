import 'training_workout.dart';

/// Explicit reference order; stable IDs retain progress across collections.
const intermediateWorkoutIds = [
  'abs_intermediate',
  'arm_intermediate',
  'chest_intermediate',
  'leg_intermediate',
  'shoulder_back_intermediate',
  '6_min_tabata',
  'arm_building_circuit',
  'arm_workout_no_push_ups',
  'athletes_choice_at_home',
  'belly_fat_burner_hiit_intermediate',
  'bubble_butt_workout',
  'build_wider_shoulders_intermediate',
  'burn_100_calories',
  'shred_your_quads',
  'butt_blaster_challenge',
  'defined_arms_with_dumbbells',
  'dumbbell_abs_shaper',
  'dumbbell_workout_at_home',
  'fat_burning_hiit',
  'man_boobs_hiit_intermediate',
  'hiit_intermediate',
  'intense_leg_power_challenge',
  'killer_chest_routine',
  'killer_core_hiit_intermediate',
  'last_longer_in_bed',
  'lower_body_strength',
  'lose_fat_no_jumping',
  'plank_challenge',
  'quick_bigger_chest_building',
  'ripped_v_cut_abs_intermediate',
  'rounder_booty_shaping',
  'sculpted_arms_workout',
];

const intermediateArtwork = <String, String>{
  'abs_intermediate': 'assets/images/workouts/beginner_abs_beginner.webp',
  'arm_intermediate': 'assets/images/workouts/beginner_arm_beginner.webp',
  'chest_intermediate': 'assets/images/workouts/beginner_chest_beginner.webp',
  'leg_intermediate': 'assets/images/workouts/beginner_leg_beginner.webp',
  'shoulder_back_intermediate':
      'assets/images/workouts/beginner_shoulder_back_beginner.webp',
  '6_min_tabata':
      'assets/images/workouts/beginner_belly_fat_burner_hiit_beginner.webp',
  'arm_building_circuit':
      'assets/images/workouts/beginner_beginner_arm_routine.webp',
  'arm_workout_no_push_ups':
      'assets/images/workouts/beginner_7_min_strong_arms.webp',
  'athletes_choice_at_home':
      'assets/images/workouts/intermediate_athletes_choice_at_home.webp',
  'belly_fat_burner_hiit_intermediate':
      'assets/images/workouts/beginner_killer_core_hiit_beginner.webp',
  'bubble_butt_workout':
      'assets/images/workouts/beginner_shape_and_tighten_butt.webp',
  'build_wider_shoulders_intermediate':
      'assets/images/workouts/beginner_build_wider_shoulders.webp',
  'burn_100_calories':
      'assets/images/workouts/beginner_immunity_booster_at_home.webp',
  'shred_your_quads':
      'assets/images/workouts/beginner_bigger_strong_quads_leg_workout.webp',
  'butt_blaster_challenge':
      'assets/images/workouts/intermediate_butt_blaster_challenge.webp',
  'defined_arms_with_dumbbells':
      'assets/images/workouts/beginner_easy_arm_workout_with_dumbbells.webp',
  'dumbbell_abs_shaper': 'assets/images/workouts/dumbbell_abs_shaper.webp',
  'dumbbell_workout_at_home':
      'assets/images/workouts/intermediate_dumbbell_workout_at_home.webp',
  'fat_burning_hiit':
      'assets/images/workouts/beginner_7_min_hiit_fat_burning.webp',
  'man_boobs_hiit_intermediate':
      'assets/images/workouts/beginner_man_boobs_hiit_beginner.webp',
  'hiit_intermediate':
      'assets/images/workouts/beginner_before_workout_warm_up.webp',
  'intense_leg_power_challenge':
      'assets/images/workouts/intermediate_intense_leg_power_challenge.webp',
  'killer_chest_routine':
      'assets/images/workouts/beginner_beginner_push_up.webp',
  'killer_core_hiit_intermediate':
      'assets/images/workouts/beginner_10_min_abs_workout.webp',
  'last_longer_in_bed':
      'assets/images/workouts/intermediate_last_longer_in_bed.webp',
  'lower_body_strength':
      'assets/images/workouts/intermediate_lower_body_strength.webp',
  'lose_fat_no_jumping':
      'assets/images/workouts/beginner_abs_workout_no_crunch.webp',
  'plank_challenge': 'assets/images/workouts/beginner_12_min_classic.webp',
  'quick_bigger_chest_building':
      'assets/images/workouts/beginner_beginner_chest_workout.webp',
  'ripped_v_cut_abs_intermediate':
      'assets/images/workouts/beginner_ripped_v_cut_abs_beginner.webp',
  'rounder_booty_shaping':
      'assets/images/workouts/beginner_butt_lift_rounder_booty.webp',
  'sculpted_arms_workout':
      'assets/images/workouts/beginner_morning_warm_up.webp',
};

List<TrainingWorkout> get intermediateWorkouts => [
  for (final id in intermediateWorkoutIds)
    _intermediatePresentation(trainingWorkouts.singleWhere((w) => w.id == id)),
];

TrainingWorkout _intermediatePresentation(TrainingWorkout workout) =>
    TrainingWorkout(
      id: workout.id,
      title: workout.title,
      difficulty: workout.difficulty,
      type: workout.type,
      image: intermediateArtwork[workout.id]!,
      exerciseIds: workout.exerciseIds,
      targets: workout.targets,
      restSeconds: workout.restSeconds,
      planVersion: workout.planVersion,
    );
