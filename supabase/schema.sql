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

-- =====================================================================
-- v1.31: tope anti-trampas (ejecutar también en bases ya creadas;
-- es idempotente: borra las restricciones si existen y las recrea).
--
-- Máximo teórico IDA/VUELTA: recorrido 3894 px acelerando siempre
-- (velocidad base 40→72 px/s, x1,6 al acelerar, x1,12 desde el 75%)
-- => tiempo mínimo ≈ 43,8 s sin objeto. Con el café del Bámbola
-- (x1,35 durante 4 s, un solo objeto por partida) el mínimo baja a
-- ≈ 42,4 s. Puntuación máxima con 0 choques/retrasos y racha ≥20:
-- 1000 + (60-42,4)x3 + 100 ≈ 1153. El tope de 1200 y el tiempo mínimo
-- aceptado de 40 s ya cubren el café con margen, sin abrir la puerta
-- a trampas: la fórmula de plausibilidad usa el tiempo real, así que
-- una partida legítima con café encaja tal cual. El paraguas evita un
-- choque sin contarlo en crashes, así que también encaja.
-- Derrota: máximo 500 (= 5 x % recorrido).
-- EVACUACIÓN: 500 + precisión(≤500) + sobrante(≤600) - 150/fallo < 1600.
-- Además la puntuación debe encajar con la fórmula del juego según
-- tiempo/choques/retrasos/racha (+2 de tolerancia por redondeo):
-- una puntuación inventada, aunque esté bajo el tope, no entra.
-- Esto frena trampas burdas, no a quien juegue "perfecto" manipulando
-- el cliente dentro del máximo teórico.
-- =====================================================================
alter table public.records drop constraint if exists records_score_cap;
alter table public.records add constraint records_score_cap check (
  (mode in ('IDA','VUELTA') and score <= 1200)
  or (mode = 'EVACUACION' and score <= 1600)
);

alter table public.records drop constraint if exists records_plausible;
alter table public.records add constraint records_plausible check (
  case
    when mode = 'EVACUACION' then
      (won is distinct from false or score = 0)
      and score <= 500 + 5*coalesce(precision_pct,0) + 600
                   - 150*coalesce(misses,0) + 2
    when lost then
      score <= 500 and score <= 5*coalesce(pct,0) + 2
    else
      time_seconds >= 40
      and score <= round(1000 + (60 - time_seconds)*3
                         - 100*coalesce(crashes,0)
                         - 30*coalesce(delays,0)
                         + least(5*coalesce(best_streak,0), 100)) + 2
  end
);
