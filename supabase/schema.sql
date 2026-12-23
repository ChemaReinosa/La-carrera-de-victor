-- Rosana, mi amor, voy a por ti: ranking online
-- Ejecutar en Supabase: SQL Editor -> New query -> pegar y Run.

create table if not exists public.records (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  nick text not null check (char_length(nick) between 1 and 10),
  mode text not null check (mode in ('IDA', 'VUELTA', 'EVACUACION')),
  score integer not null check (score >= 0 and score <= 100000),
  time_seconds numeric(8,2) check (time_seconds is null or (time_seconds >= 0 and time_seconds <= 3600)),
  crashes integer check (crashes is null or (crashes >= 0 and crashes <= 999)),
  delays integer check (delays is null or (delays >= 0 and delays <= 999)),
  best_streak integer check (best_streak is null or (best_streak >= 0 and best_streak <= 9999)),
  lost boolean not null default false,
  pct integer check (pct is null or (pct >= 0 and pct <= 100)),
  precision_pct integer check (precision_pct is null or (precision_pct >= 0 and precision_pct <= 100)),
  misses integer check (misses is null or (misses >= 0 and misses <= 9999)),
  won boolean
);

create index if not exists records_mode_score_idx
  on public.records (mode, score desc, created_at asc);

alter table public.records enable row level security;

-- Cualquiera puede leer el ranking.
drop policy if exists "records_read" on public.records;
create policy "records_read"
  on public.records
  for select
  to anon, authenticated
  using (true);

-- Cualquiera puede guardar su partida. Sin update ni delete:
-- nadie puede modificar ni borrar récords de otros.
drop policy if exists "records_insert" on public.records;
create policy "records_insert"
  on public.records
  for insert
  to anon, authenticated
  with check (true);
