-- RANKING ONLINE — DESAFIO DAS CHAVES
-- Execute todo este arquivo no SQL Editor do Supabase.

create table if not exists public.game_leaderboard (
  id bigint generated always as identity primary key,
  submission_id text not null unique,
  name varchar(40) not null,
  win boolean not null default false,
  score integer not null,
  maps smallint not null,
  correct smallint not null,
  errors integer not null,
  keys smallint not null,
  used_ms integer not null,
  created_at timestamptz not null default now(),

  constraint leaderboard_submission_id_length
    check (char_length(submission_id) between 8 and 100),
  constraint leaderboard_name_length
    check (char_length(trim(name)) between 1 and 40),
  constraint leaderboard_score_range
    check (score between 0 and 100000),
  constraint leaderboard_maps_range
    check (maps between 0 and 4),
  constraint leaderboard_correct_range
    check (correct between 0 and 12),
  constraint leaderboard_errors_range
    check (errors between 0 and 500),
  constraint leaderboard_keys_range
    check (keys between 0 and 4),
  constraint leaderboard_used_range
    check (used_ms between 0 and 180000)
);

alter table public.game_leaderboard enable row level security;

revoke all on table public.game_leaderboard from anon, authenticated;
grant select, insert on table public.game_leaderboard to anon, authenticated;
grant usage, select on sequence public.game_leaderboard_id_seq to anon, authenticated;

drop policy if exists "ranking_public_read" on public.game_leaderboard;
create policy "ranking_public_read"
on public.game_leaderboard
for select
to anon, authenticated
using (true);

drop policy if exists "ranking_public_insert" on public.game_leaderboard;
create policy "ranking_public_insert"
on public.game_leaderboard
for insert
to anon, authenticated
with check (
  char_length(trim(name)) between 1 and 40
  and score between 0 and 100000
  and maps between 0 and 4
  and correct between 0 and 12
  and errors between 0 and 500
  and keys between 0 and 4
  and used_ms between 0 and 180000
);

create index if not exists game_leaderboard_ranking_idx
on public.game_leaderboard (
  win desc,
  score desc,
  keys desc,
  correct desc,
  errors asc,
  used_ms asc,
  created_at asc
);
