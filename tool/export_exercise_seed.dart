import '../lib/data/models/exercise.dart';

String sql(String value) => "'${value.replaceAll("'", "''")}'";

String names(Iterable<Enum> values) =>
    "array[${values.map((value) => sql(value.name)).join(', ')}]::text[]";

void main() {
  final ids = exerciseCatalog.map((exercise) => exercise.id).toSet();
  if (ids.length != exerciseCatalog.length) {
    throw StateError('Duplicate exercise IDs in the catalog');
  }
  print('begin;\n'
      'insert into public.exercises (id, name, motion, area, focus_areas, '
      'difficulty, exercise_type, equipment, timed, default_target, '
      'recommended, description) values');
  print(exerciseCatalog.map((exercise) => '  (${[
    sql(exercise.id), sql(exercise.name), sql(exercise.motion.name),
    sql(exercise.area.name), names(exercise.focus), sql(exercise.difficulty.name),
    sql(exercise.type.name), names(exercise.equipment), exercise.timed,
    exercise.target, exercise.recommended, sql(exercise.description),
  ].join(', ')})').join(',\n'));
  print('on conflict (id) do nothing;\ncommit;');
}
