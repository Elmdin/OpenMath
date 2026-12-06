-- Run once in the Supabase SQL editor.
create table papers (
  id bigint primary key generated always as identity,
  created_at timestamptz default now(),
  title text,
  spec jsonb
);
alter table papers enable row level security;
-- The public (anon / publishable) key can only read. Writes go through the server with the
-- secret key (SUPABASE_SECRET_KEY), which bypasses row level security.
grant select on public.papers to anon;
create policy "anon read" on public.papers for select to anon using (true);

-- Existing projects created from the earlier version of this file: close anonymous inserts.
drop policy if exists "anon insert" on public.papers;
revoke insert on public.papers from anon;
