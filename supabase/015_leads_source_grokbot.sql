-- Relay migration 015 — Leads: allow grokbot as a source.
--
-- Grok Bot imports write leads with source = 'grokbot'. The original check
-- on public.leads.source (migration 004) only allowed 'places' | 'manual' | 'live',
-- so those imports are rejected until this constraint is widened.
--
-- Postgres names the inline column check from 004 `leads_source_check`. We drop
-- whatever check is attached to the source column, then replace it, so this is
-- safe if the name ever differed and safe to re-run in the Supabase SQL editor.
--
-- Run in the Supabase SQL editor after 014. Safe to re-run.
-- Does not update or delete existing leads.

do $$
declare
  r record;
begin
  for r in
    select c.conname
    from pg_constraint c
    join pg_attribute a
      on a.attrelid = c.conrelid
     and a.attnum = any (c.conkey)
    where c.conrelid = 'public.leads'::regclass
      and c.contype = 'c'
      and a.attname = 'source'
  loop
    execute format('alter table public.leads drop constraint %I', r.conname);
  end loop;
end $$;

alter table public.leads
  add constraint leads_source_check
  check (source in ('places', 'manual', 'live', 'grokbot'));
