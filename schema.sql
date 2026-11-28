-- Kane's Cellar: private tables and photo storage. Paste into Supabase > SQL Editor and press Run.
create table if not exists public.wines (
  owner uuid not null default auth.uid() references auth.users on delete cascade,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (owner, id)
);
create table if not exists public.racks (
  owner uuid not null default auth.uid() references auth.users on delete cascade,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (owner, id)
);
alter table public.wines enable row level security;
alter table public.racks enable row level security;
drop policy if exists "own wines" on public.wines;
create policy "own wines" on public.wines for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
drop policy if exists "own racks" on public.racks;
create policy "own racks" on public.racks for all to authenticated using (owner = auth.uid()) with check (owner = auth.uid());
do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and tablename='wines') then alter publication supabase_realtime add table public.wines; end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and tablename='racks') then alter publication supabase_realtime add table public.racks; end if;
end $$;

insert into storage.buckets (id, name, public) values ('photos', 'photos', true) on conflict (id) do nothing;
drop policy if exists "own photos read" on storage.objects;
create policy "own photos read" on storage.objects for select to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "own photos add" on storage.objects;
create policy "own photos add" on storage.objects for insert to authenticated with check (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "own photos change" on storage.objects;
create policy "own photos change" on storage.objects for update to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "own photos remove" on storage.objects;
create policy "own photos remove" on storage.objects for delete to authenticated using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);

-- Let the app (signed-in users) and the weekly refresh (service role) use the tables. Row-level security above still limits each person to their own rows.
grant usage on schema public to anon, authenticated, service_role;
grant select, insert, update, delete on public.wines, public.racks to authenticated, service_role;
