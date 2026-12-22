-- Moj Džemat — centralni imenik (dz_directory)
-- Izvršiti jednom u Supabase SQL Editoru centralnog projekta
-- (projekt na mydzemat@gmail.com, npr. "Moj Dzemat imenik").
--
-- Imenik čuva samo: e-mail člana, e-mail administratora koji ga je
-- upisao, ulogu, naziv džemata i podatke za sinkronizaciju tog džemata
-- (URL, publishable ključ, kod džemata). Članovi, porodice i uplate
-- nikad ne idu u imenik — ostaju na uređaju i na serveru džemata.
--
-- Pravila pristupa (RLS):
--   * red vidi samo taj e-mail (član) i administrator koji ga je upisao;
--   * upisuje, mijenja i briše samo administrator tog džemata
--     (admin_email = e-mail iz Google prijave);
--   * bez Google prijave (anon) imenik se ne može čitati ni pisati.

create table if not exists public.dz_directory(
  email text not null,
  admin_email text not null,
  role text not null default 'clan',
  dzemat jsonb not null default '{}'::jsonb,
  sync_url text not null default '',
  sync_key text not null default '',
  sync_code text not null default '',
  updated_at timestamptz default now(),
  primary key (email, admin_email)
);

alter table public.dz_directory enable row level security;

drop policy if exists dz_directory_select on public.dz_directory;
create policy dz_directory_select on public.dz_directory
  for select to authenticated
  using (
    lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
    or lower(admin_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

drop policy if exists dz_directory_insert on public.dz_directory;
create policy dz_directory_insert on public.dz_directory
  for insert to authenticated
  with check (
    lower(admin_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

drop policy if exists dz_directory_update on public.dz_directory;
create policy dz_directory_update on public.dz_directory
  for update to authenticated
  using (
    lower(admin_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  )
  with check (
    lower(admin_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

drop policy if exists dz_directory_delete on public.dz_directory;
create policy dz_directory_delete on public.dz_directory
  for delete to authenticated
  using (
    lower(admin_email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );

grant select, insert, update, delete on public.dz_directory to authenticated;
-- anon namjerno nema pristup imeniku.
