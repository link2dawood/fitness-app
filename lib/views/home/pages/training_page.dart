import '../../../data/models/training_challenges.dart';
import '../../../core/widgets/date_rollover_builder.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/exercise.dart';
import '../../../data/models/training_recommendations.dart';
import '../../../data/models/training_calendar.dart';
import '../../../data/models/training_workout.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/models/female_body_focus_artwork.dart';
import '../../../data/models/female_search_artwork.dart';
import '../../../data/models/popular_goal_artwork.dart';
import '../../../data/repositories/training_history_repository.dart';
import '../../../viewmodels/home_viewmodel.dart';
import '../../search/search_view.dart';
import '../../workouts/training_goal_sheet.dart';
import '../../workouts/training_history_sheet.dart';
import '../../settings/feature_suggestions_sheet.dart';
import 'training_collection_page.dart';
import '../../../widgets/rate_collection_dialog.dart';
import '../../../widgets/training_feature_cards.dart';
import '../../../widgets/pro_button.dart';
import '../../workouts/training_workout_page.dart';
import '../../workouts/challenge_day_page.dart';

class TrainingPage extends StatefulWidget {
  const TrainingPage({super.key, this.now});
  final DateTime Function()? now;
  @override
  State<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends State<TrainingPage> {
  String area = 'Abs';
  String goal = 'Burn Fat';
  static const areas = [
    'Abs',
    'Arm',
    'Forearm',
    'Chest',
    'Leg',
    'Butt',
    'Shoulder & Back',
  ];
  void _streak() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => AnimatedBuilder(
        animation: TrainingHistoryRepository.instance,
        builder: (ctx, child) => DateRolloverBuilder(
          now: widget.now,
          builder: (ctx) {
            final count = TrainingHistoryRepository.instance.streak(
              widget.now?.call() ?? DateTime.now(),
            );
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 52)),
                    Text(
                      '$count Day Streak!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      count == 0
                          ? 'Complete your first workout to begin a streak.'
                          : 'Complete a workout today to keep your streak going.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('KEEP GOING'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _section(String title, {String? route}) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
        ),
        if (route != null)
          IconButton(
            tooltip: 'See all $title',
            onPressed: () => Navigator.pushNamed(
              context,
              route,
              arguments: context.read<HomeViewModel>().profile,
            ),
            icon: const Icon(Icons.arrow_forward),
          ),
      ],
    ),
  );
  Widget _routines(
    Iterable<TrainingWorkout> workouts, {
    bool femaleBodyFocus = false,
    bool useRecommendationArtwork = false,
    Gender? gender,
  }) => Column(
    children: [
      for (final workout in workouts)
        TrainingWorkoutTile(
          workout: workout,
          gender: gender,
          largeThumbnail: femaleBodyFocus,
          imagePath: femaleBodyFocus
              ? femaleBodyFocusArtwork[workout.id]
              : gender != Gender.female
              ? null
              : useRecommendationArtwork
              ? femaleRecommendationArtwork(workout)
              : femaleSearchArtwork(workout),
          onOpen: femaleBodyFocus
              ? () => openTrainingWorkout(
                  context,
                  workout,
                  challengeImage: femaleBodyFocusArtwork[workout.id],
                )
              : null,
        ),
    ],
  );
  void _search([String? query]) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => SearchView(initialQuery: query ?? ''),
    ),
  );
  @override
  Widget build(BuildContext context) =>
      DateRolloverBuilder(now: widget.now, builder: _buildTraining);

  Widget _buildTraining(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final history = TrainingHistoryRepository.instance;
    final now = widget.now?.call() ?? DateTime.now();
    final firstDay = vm.profile?.firstDayOfWeek ?? 'SUNDAY';
    final today = TrainingHistoryRepository.day(now);
    final dates = TrainingCalendar.week(now, firstDay);
    final completed = history.entries
        .map((e) => TrainingHistoryRepository.day(e.finishedAt))
        .toSet();
    final recommended = TrainingRecommendations.forProfile(vm.profile);
    final femaleProfile = vm.profile?.gender == Gender.female;
    final goalArtwork = popularGoalArtwork(goal, vm.profile?.gender);
    final challenges =
        (femaleProfile
                ? TrainingChallenges.femaleCatalog
                : TrainingChallenges.featured())
            .map((item) => item.workout);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'HOME WORKOUT',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Training streak',
                        onPressed: vm.isLoading || vm.historyError != null
                            ? null
                            : _streak,
                        icon: const Text(
                          '🔥',
                          style: TextStyle(fontSize: 24, height: 1),
                        ),
                      ),
                      ProButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.pro),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _search,
                  icon: const Icon(Icons.search),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Search workouts, plans…'),
                  ),
                ),
              ),
              if (vm.historyError != null) ...[
                Text(vm.historyError!),
                TextButton(
                  onPressed: vm.load,
                  child: const Text('Retry history'),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 8,
                              children: [
                                const Text(
                                  'Weekly Goal',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  vm.isLoading
                                      ? 'Loading…'
                                      : vm.historyError != null
                                      ? 'History unavailable'
                                      : '${history.weeklyDays(now, firstDay: firstDay)}/${vm.profile?.workoutDaysPerWeek ?? 4}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            tooltip: 'Edit weekly goal',
                            onPressed: vm.isLoading
                                ? null
                                : () => editTrainingGoal(context, vm),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final date in dates)
                            Expanded(
                              child: Semantics(
                                label: '${date.year}/${date.month}/${date.day}',
                                selected: date == today,
                                child: InkWell(
                                  key: ValueKey(
                                    'training-day-${date.year}-${date.month}-${date.day}',
                                  ),
                                  onTap: vm.isLoading || vm.historyError != null
                                      ? null
                                      : () => showTrainingHistory(
                                          context,
                                          date,
                                          firstDay: firstDay,
                                          now: widget.now,
                                        ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Column(
                                      children: [
                                        FittedBox(
                                          child: Text(
                                            [
                                              'Mon',
                                              'Tue',
                                              'Wed',
                                              'Thu',
                                              'Fri',
                                              'Sat',
                                              'Sun',
                                            ][date.weekday - 1],
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: date == today
                                                ? AppColors.primary
                                                : null,
                                          ),
                                          child: Text(
                                            '${date.day}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: date == today
                                                  ? Colors.white
                                                  : Colors.black,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          completed.contains(date)
                                              ? Icons.check_circle
                                              : Icons.circle_outlined,
                                          size: 12,
                                          color: completed.contains(date)
                                              ? AppColors.primary
                                              : Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.black,
                          ),
                          onPressed: vm.isLoading || vm.historyError != null
                              ? null
                              : () => showTrainingHistory(
                                  context,
                                  today,
                                  firstDay: firstDay,
                                  now: widget.now,
                                ),
                          icon: const Icon(Icons.history),
                          label: const Text('Workout history'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _section('Challenge', route: AppRoutes.challenge),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!femaleProfile)
                          Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: SizedBox(
                              width: (MediaQuery.sizeOf(context).width - 48)
                                  .clamp(248.0, 400.0),
                              child: const ReferenceChallengeCard(),
                            ),
                          ),
                        if (!femaleProfile && recommended.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: SizedBox(
                              width: (MediaQuery.sizeOf(context).width - 48)
                                  .clamp(248.0, 400.0),
                              child: TrainingChallengeCard(
                                workout: recommended.first,
                                gender: vm.profile?.gender,
                                customized: true,
                              ),
                            ),
                          ),
                        for (final (index, workout) in challenges.indexed)
                          Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: SizedBox(
                              width: (MediaQuery.sizeOf(context).width - 48)
                                  .clamp(248.0, 400.0),
                              child: TrainingChallengeCard(
                                workout: workout,
                                gender: vm.profile?.gender,
                                color: [
                                  const Color(0xFF00ACC1),
                                  const Color(0xFF7E22CE),
                                  trainingCardBlue,
                                ][index % 3],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              _section('Body Focus'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final value in areas)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(value),
                          selected: area == value,
                          onSelected: (_) => setState(() => area = value),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _routines(
                [
                  for (final level in ['Beginner', 'Intermediate', 'Advanced'])
                    ...trainingWorkouts.where((w) => w.title == '$area $level'),
                ],
                femaleBodyFocus: femaleProfile,
                gender: vm.profile?.gender,
              ),
              _section('Workout Types'),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final label in [
                      'Build Muscle',
                      'Stretch',
                      'Burn Fat',
                      'Keep Fit',
                      'Beginner',
                      'With Equipment',
                      'Warm-Up',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(label),
                          onPressed: () => _search(label),
                        ),
                      ),
                  ],
                ),
              ),
              _section('Custom Workout'),
              TrainingCustomCard(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.customWorkout),
              ),
              _section('Recommended'),
              if (vm.isLoading)
                const CircularProgressIndicator()
              else if (recommended.isEmpty)
                const Text(
                  'Complete your fitness profile to see personalized workouts.',
                ),
              if (recommended.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  child: TrainingPhotoCard(
                    title: recommended.first.title.toUpperCase(),
                    image: femaleProfile
                        ? femaleSearchArtwork(recommended.first)
                        : recommended.first.image,
                    subtitle:
                        '${recommended.first.summary}\nPersonalized for your training profile',
                    recommended: true,
                    actionLabel: 'VIEW WORKOUT',
                    onTap: () => openTrainingWorkout(
                      context,
                      recommended.first,
                      imageOverride: femaleProfile
                          ? femaleSearchArtwork(recommended.first)
                          : null,
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: TrainingPhotoCard(
                    title: 'Find your next workout',
                    image: 'assets/images/ui/recommended_height.webp',
                    subtitle: 'Browse animated workout routines',
                    actionLabel: 'EXPLORE',
                    onTap: _search,
                  ),
                ),
              _section('Just For You', route: AppRoutes.justForYou),
              _routines(
                recommended.skip(1).take(2),
                useRecommendationArtwork: true,
                gender: vm.profile?.gender,
              ),
              _section('Stretch & Warm Up', route: AppRoutes.stretchWarmUp),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, workout)
                          in trainingWorkouts
                              .where((w) => w.type != ExerciseType.training)
                              .take(4)
                              .indexed)
                        Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: SizedBox(
                            width:
                                MediaQuery.textScalerOf(context).scale(16) > 22
                                ? (MediaQuery.sizeOf(context).width - 48).clamp(
                                    240.0,
                                    320.0,
                                  )
                                : 190,
                            child: TrainingPhotoCard(
                              title: workout.title,
                              image: femaleProfile
                                  ? femaleSearchArtwork(workout)
                                  : index.isEven
                                  ? 'assets/images/workouts/stretch_warmup.webp'
                                  : 'assets/images/workouts/stretch_sleepy.webp',
                              subtitle: workout.summary,
                              onTap: () => openTrainingWorkout(
                                context,
                                workout,
                                imageOverride: femaleProfile
                                    ? femaleSearchArtwork(workout)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              _section('Popular Goals'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final value in ['Burn Fat', 'Build Muscle', 'Keep Fit'])
                    ChoiceChip(
                      label: Text(value),
                      selected: goal == value,
                      onSelected: (_) => setState(() => goal = value),
                    ),
                ],
              ),
              Column(
                children: [
                  for (final (index, workout) in goalWorkouts(
                    goal,
                  ).take(3).indexed)
                    TrainingWorkoutTile(
                      key: ValueKey('popular-goal-${workout.id}'),
                      workout: workout,
                      gender: vm.profile?.gender,
                      imagePath: goalArtwork[index],
                      onOpen: () => openTrainingWorkout(
                        context,
                        workout,
                        imageOverride: goalArtwork[index],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: TrainingPhotoCard(
                  title: 'Explore more\nworkouts',
                  image: 'assets/images/workouts/hiit_fat_burning.webp',
                  subtitle: 'Discover more ways to train',
                  collage: true,
                  collageImages: goalArtwork,
                  actionLabel: 'Go',
                  onTap: () => vm.setTab(1),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Opacity(
                  opacity: 0.6,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          goal == 'Burn Fat'
                              ? AppRoutes.burnFatMore
                              : goal == 'Build Muscle'
                              ? AppRoutes.buildMuscleMore
                              : AppRoutes.keepFitMore,
                        ),
                        child: Text('More $goal workouts'),
                      ),
                      TextButton.icon(
                        onPressed: () => showRateCollectionDialog(context),
                        icon: const Icon(Icons.star_outline_rounded),
                        label: const Text('Rate us'),
                      ),
                      TextButton.icon(
                        onPressed: () => showFeatureSuggestions(context),
                        icon: const Icon(Icons.feedback_outlined),
                        label: const Text('Tell us what you need'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
