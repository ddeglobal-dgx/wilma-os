-- Wilma OS 3.4 (E-390): Punktezettel je Spiel + Rekorde
-- games.template: welcher Zettel (kniffel | clever3 | azul | leer = nur Endpunktzahl)
-- game_results.details: der ausgefüllte Zettel (Kniffel: bis zu 6 Spiele, Clever: Bereiche + Füchse, Azul: Schlusswertung)
-- Nur additive Spalten, bestehende Zeilen bleiben unverändert. RLS und Realtime gelten weiter (Tabellen-Ebene).
alter table public.games add column if not exists template text;
alter table public.game_results add column if not exists details jsonb;
update public.games set template = 'kniffel' where name = 'Kniffel' and template is null;
update public.games set template = 'clever3' where name = 'Clever hoch drei' and template is null;
update public.games set template = 'azul' where name = 'Azul' and template is null;
