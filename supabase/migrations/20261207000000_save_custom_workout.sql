begin;

alter table public.custom_workouts
  add column if not exists local_id text,
  add column if not exists difficulty text
    check (difficulty in ('Beginner', 'Intermediate', 'Advanced'));

create unique index if not exists custom_workouts_owner_local_id_idx
  on public.custom_workouts (user_id, local_id);

create or replace function public.save_custom_workout(
  p_local_id text, p_title text, p_difficulty text, p_entries jsonb
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  owner_id uuid := auth.uid();
  saved_id uuid;
begin
  if owner_id is null then
    raise exception 'Sign-in required';
  end if;

  if nullif(btrim(p_local_id), '') is null
     or nullif(btrim(p_title), '') is null
     or p_difficulty is null
     or p_difficulty not in ('Beginner', 'Intermediate', 'Advanced')
     or jsonb_typeof(p_entries) is distinct from 'array' then
    raise exception 'Invalid custom workout';
  end if;
  if jsonb_array_length(p_entries) = 0 then
    raise exception 'At least one exercise is required';
  end if;

  insert into public.custom_workouts (user_id, local_id, title, difficulty)
  values (owner_id, p_local_id, p_title, p_difficulty)
  on conflict (user_id, local_id) do update
    set title = excluded.title, difficulty = excluded.difficulty
  returning id into saved_id;

  delete from public.custom_workout_exercises
  where custom_workout_id = saved_id;

  insert into public.custom_workout_exercises (
    custom_workout_id, exercise_id, position, target_reps,
    target_seconds, rest_seconds, timed_override
  )
  select saved_id, item->>'exercise_id', (ordinality - 1)::integer,
    case when not (item->>'timed')::boolean then (item->>'target')::integer end,
    case when (item->>'timed')::boolean then (item->>'target')::integer end,
    (item->>'rest_seconds')::integer, false
  from jsonb_array_elements(p_entries) with ordinality as entries(item, ordinality);
end;
$$;

grant select, insert, update on public.custom_workouts to authenticated;
grant select, insert, delete on public.custom_workout_exercises to authenticated;
revoke execute on function public.save_custom_workout(text, text, text, jsonb)
  from public, anon;
grant execute on function public.save_custom_workout(text, text, text, jsonb)
  to authenticated;

commit;
