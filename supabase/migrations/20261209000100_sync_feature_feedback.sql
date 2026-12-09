begin;
alter table public.feature_feedback add column if not exists local_id text;
create unique index if not exists feature_feedback_owner_local_id_idx
  on public.feature_feedback (user_id, local_id);

revoke insert, update on public.feature_feedback from anon, authenticated;
grant insert (user_id, local_id, message, category)
  on public.feature_feedback to authenticated;
commit;
