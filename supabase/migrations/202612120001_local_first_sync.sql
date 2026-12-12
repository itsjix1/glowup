-- GlowUp account data only. Photos, notes, observations, and check-in entries
-- are intentionally excluded from this schema and remain on the device.

create table if not exists public.user_plans (
  user_id uuid primary key references auth.users (id) on delete cascade,
  duration_days integer not null default 30
    check (duration_days in (30, 60, 90)),
  goal text not null default 'Clearer skin'
    check (goal in (
      'Clearer skin',
      'Reduce morning puffiness',
      'Better posture',
      'Hair and style consistency'
    )),
  streak_days integer not null default 0 check (streak_days >= 0),
  reminder_time text,
  updated_at timestamptz not null default now()
);

alter table public.user_plans enable row level security;
revoke all on table public.user_plans from anon, public;
grant select, insert, update, delete on table public.user_plans to authenticated;

drop policy if exists "Users manage their own plan" on public.user_plans;
create policy "Users manage their own plan"
  on public.user_plans
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create table if not exists public.habit_logs (
  user_id uuid not null references auth.users (id) on delete cascade,
  period_type text not null check (period_type in ('daily', 'weekly')),
  period_start date not null,
  habit_id text not null check (length(habit_id) between 1 and 80),
  completed boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, period_type, period_start, habit_id),
  check (period_type <> 'weekly' or extract(isodow from period_start) = 1)
);

alter table public.habit_logs enable row level security;
revoke all on table public.habit_logs from anon, public;
grant select, insert, update, delete on table public.habit_logs to authenticated;

drop policy if exists "Users manage their own habit logs" on public.habit_logs;
create policy "Users manage their own habit logs"
  on public.habit_logs
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
