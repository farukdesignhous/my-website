-- Faruque Hossain website: tables, security rules and image storage.
-- Paste the whole file into Supabase > SQL Editor > Run. Safe to run more than once.

create table if not exists public.works (
  id uuid primary key default gen_random_uuid(),
  title text not null, title_en text,
  descr text, descr_en text,
  tag text, tag_en text,
  link text, image_url text,
  contain boolean not null default false,
  published boolean not null default true,
  sort integer not null default 0,
  created_at timestamptz not null default now()
);
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  title text not null, title_en text,
  body text not null,
  published boolean not null default true,
  sort integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.works enable row level security;
alter table public.posts enable row level security;

drop policy if exists "works public read" on public.works;
drop policy if exists "works admin all" on public.works;
drop policy if exists "posts public read" on public.posts;
drop policy if exists "posts admin all" on public.posts;
create policy "works public read" on public.works for select using (published = true);
create policy "works admin all" on public.works for all to authenticated using (true) with check (true);
create policy "posts public read" on public.posts for select using (published = true);
create policy "posts admin all" on public.posts for all to authenticated using (true) with check (true);

insert into storage.buckets (id, name, public) values ('site-images', 'site-images', true)
  on conflict (id) do update set public = true;

drop policy if exists "site-images public read" on storage.objects;
drop policy if exists "site-images admin write" on storage.objects;
drop policy if exists "site-images admin update" on storage.objects;
drop policy if exists "site-images admin delete" on storage.objects;
create policy "site-images public read" on storage.objects for select using (bucket_id = 'site-images');
create policy "site-images admin write" on storage.objects for insert to authenticated with check (bucket_id = 'site-images');
create policy "site-images admin update" on storage.objects for update to authenticated using (bucket_id = 'site-images');
create policy "site-images admin delete" on storage.objects for delete to authenticated using (bucket_id = 'site-images');

-- Table permissions (needed on newer Supabase projects; RLS above still decides who can do what)
grant usage on schema public to anon, authenticated;
grant select on public.works, public.posts to anon;
grant select, insert, update, delete on public.works, public.posts to authenticated;
