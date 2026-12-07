begin;
alter table public.workout_sessions
  add column local_id text,
  add column workout_title text,
  add column source_workout_id text,
  add unique (user_id, local_id);
alter table public.user_measurements
  add column local_id text,
  add unique (user_id, local_id);
alter table public.reminders
  add column local_id text,
  add unique (user_id, local_id);
grant select, insert, update on public.workout_sessions, public.user_measurements
  to authenticated;
grant select, insert, update, delete on public.reminders to authenticated;
commit;
