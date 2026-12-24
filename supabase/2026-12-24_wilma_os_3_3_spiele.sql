-- ============================================================
-- Wilma OS 3.3 — Spiele & Turniere (E-388, 24.12.2026)
-- Projekt: „Lauras Betriebssystem" (lcdlotidyarunuafonvp) — NICHT DGX!
-- Eine Transaktion, rein additiv.
-- ============================================================
begin;

create table if not exists public.games (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  emoji       text not null default '🎲',
  higher_wins boolean not null default true,     -- false = wenig Punkte gewinnen
  pos         int not null default 0,
  active      boolean not null default true,
  created_at  timestamptz not null default now()
);

create table if not exists public.game_sessions (
  id         uuid primary key default gen_random_uuid(),
  game_id    uuid not null references public.games(id) on delete cascade,
  played_on  date not null default current_date,
  note       text not null default '',
  created_by text check (created_by is null or created_by in ('dennis','laura')),
  created_at timestamptz not null default now()
);

-- player = 'dennis' | 'laura' | Name eines Gastes
create table if not exists public.game_results (
  session_id uuid not null references public.game_sessions(id) on delete cascade,
  player     text not null check (length(player) between 1 and 40),
  score      int  not null,
  note       text not null default '',
  primary key (session_id, player)
);

-- Ein Turnier zählt jede Partie zwischen start_date und end_date (offen = läuft weiter).
-- game_ids leer/null = alle Spiele.
create table if not exists public.tournaments (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  emoji      text not null default '🏆',
  start_date date not null default current_date,
  end_date   date,
  game_ids   uuid[],
  finished   boolean not null default false,  -- „Jetzt beenden" gedrückt
  created_by text check (created_by is null or created_by in ('dennis','laura')),
  created_at timestamptz not null default now()
);

insert into public.games (name, emoji, pos)
select v.name, v.emoji, v.pos
from (values ('Kniffel', '🎲', 0), ('Clever hoch drei', '🧮', 1), ('Azul', '🟦', 2)) as v(name, emoji, pos)
where not exists (select 1 from public.games g where g.name = v.name);

do $$
declare t text;
begin
  foreach t in array array['games','game_sessions','game_results','tournaments'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "wilma_%s" on public.%I', t, t);
    execute format('create policy "wilma_%s" on public.%I for all to authenticated using (public.is_member()) with check (public.is_member())', t, t);
    begin
      execute format('alter publication supabase_realtime add table public.%I', t);
    exception when duplicate_object then null;
    end;
  end loop;
end $$;

commit;

-- Nachprüfung:
-- select (select count(*) from public.games) spiele, (select string_agg(tablename||':'||rowsecurity, ', ') from pg_tables where schemaname='public' and tablename in ('games','game_sessions','game_results','tournaments')) rls;
