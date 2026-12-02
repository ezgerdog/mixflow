-- Mix Flow: weekly leaderboard schema (Supabase / Postgres)
-- Run once in the Supabase SQL editor (or apply as a migration).

create table if not exists public.scores (
  id          bigint generated always as identity primary key,
  player      text        not null check (char_length(player) between 6 and 40),
  name        text        not null check (char_length(btrim(name)) between 2 and 16 and name !~ '[<>]'),
  score       integer     not null check (score >= 0),
  level       integer     not null check (level between 1 and 300),
  -- ISO week in Istanbul time, e.g. 2026-W49. Set by the server, so clients can't pick a week.
  week        text        not null default to_char(now() at time zone 'Europe/Istanbul', 'IYYY-"W"IW'),
  created_at  timestamptz not null default now(),
  -- upper bound on what the scoring rules can produce for a given level (basic anti-cheat)
  constraint score_plausible check (score <= 350 * level * (level + 1) + 800 * level)
);

create index if not exists scores_week_score_idx on public.scores (week, score desc, level desc);
create index if not exists scores_player_created_idx on public.scores (player, created_at desc);

alter table public.scores enable row level security;

-- Anyone can read the leaderboard.
drop policy if exists "scores are public" on public.scores;
create policy "scores are public" on public.scores
  for select to anon, authenticated using (true);

-- Anyone can submit a score, but only into the current week.
drop policy if exists "submit current week" on public.scores;
create policy "submit current week" on public.scores
  for insert to anon, authenticated
  with check (week = to_char(now() at time zone 'Europe/Istanbul', 'IYYY-"W"IW'));

-- No update / delete policies: submitted scores can't be edited or removed by clients.

-- Rate limit: one submission per player every 15 seconds.
create or replace function public.scores_rate_limit()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (
    select 1 from public.scores
    where player = new.player and created_at > now() - interval '15 seconds'
  ) then
    raise exception 'too many submissions';
  end if;
  return new;
end;
$$;

revoke execute on function public.scores_rate_limit() from public, anon, authenticated;

drop trigger if exists scores_rate_limit on public.scores;
create trigger scores_rate_limit
  before insert on public.scores
  for each row execute function public.scores_rate_limit();
