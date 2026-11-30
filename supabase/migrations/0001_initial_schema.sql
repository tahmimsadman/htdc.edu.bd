-- HTDC CMS initial schema
-- Apply in the Supabase SQL Editor after creating a new project.
-- Admin authorization uses app_metadata.role = 'admin' (server-managed JWT claim).
-- Never grant admin status through user-editable user_metadata.

create extension if not exists pgcrypto;

create or replace function public.is_htdc_admin()
returns boolean
language sql
stable
as $$
  select coalesce(auth.jwt() -> 'app_metadata' ->> 'role', '') = 'admin';
$$;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table if not exists public.notices (
  id uuid primary key default gen_random_uuid(),
  title jsonb not null default '{}'::jsonb,
  summary jsonb not null default '{}'::jsonb,
  category text not null default 'general',
  source_url text,
  attachment_url text,
  published_at timestamptz,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.pages (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title jsonb not null default '{}'::jsonb,
  meta_description jsonb not null default '{}'::jsonb,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.page_blocks (
  id uuid primary key default gen_random_uuid(),
  page_id uuid not null references public.pages(id) on delete cascade,
  block_type text not null check (block_type in (
    'hero','intro','feature_cards','notice_list','staff_grid',
    'program_list','image_gallery','rich_text','call_to_action','contact'
  )),
  content jsonb not null default '{}'::jsonb,
  sort_order integer not null default 0,
  is_visible boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.staff (
  id uuid primary key default gen_random_uuid(),
  name jsonb not null default '{}'::jsonb,
  role jsonb not null default '{}'::jsonb,
  biography jsonb not null default '{}'::jsonb,
  image_path text,
  sort_order integer not null default 0,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.programs (
  id uuid primary key default gen_random_uuid(),
  title jsonb not null default '{}'::jsonb,
  description jsonb not null default '{}'::jsonb,
  level text,
  details jsonb not null default '{}'::jsonb,
  link_url text,
  sort_order integer not null default 0,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.gallery_items (
  id uuid primary key default gen_random_uuid(),
  image_path text not null,
  alt_text jsonb not null default '{}'::jsonb,
  caption jsonb not null default '{}'::jsonb,
  category text not null default 'campus',
  sort_order integer not null default 0,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.site_settings (
  setting_key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.revisions (
  id uuid primary key default gen_random_uuid(),
  entity_type text not null,
  entity_id uuid not null,
  snapshot jsonb not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists notices_public_order_idx
  on public.notices (status, published_at desc, sort_order);
create index if not exists pages_slug_status_idx
  on public.pages (slug, status);
create index if not exists page_blocks_page_order_idx
  on public.page_blocks (page_id, sort_order);
create index if not exists staff_public_order_idx
  on public.staff (status, sort_order);
create index if not exists programs_public_order_idx
  on public.programs (status, sort_order);
create index if not exists gallery_public_order_idx
  on public.gallery_items (status, sort_order);
create index if not exists revisions_entity_created_idx
  on public.revisions (entity_type, entity_id, created_at desc);

do $$
declare
  t text;
begin
  foreach t in array array['notices','pages','page_blocks','staff','programs','gallery_items','site_settings','revisions']
  loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Public visitors can read published content only.
drop policy if exists "public read published notices" on public.notices;
create policy "public read published notices" on public.notices
  for select to anon, authenticated using (status = 'published' or public.is_htdc_admin());
drop policy if exists "admins manage notices" on public.notices;
create policy "admins manage notices" on public.notices
  for all to authenticated using (public.is_htdc_admin()) with check (public.is_htdc_admin());

drop policy if exists "public read published pages" on public.pages;
create policy "public read published pages" on public.pages
  for select to anon, authenticated using (status = 'published' or public.is_htdc_admin());
drop policy if exists "admins manage pages" on public.pages;
create policy "admins manage pages" on public.pages
  for all to authenticated using (public.is_htdc_admin()) with check (public.is_htdc_admin());

drop policy if exists "public read published page blocks" on public.page_blocks;
create policy "public read published page blocks" on public.page_blocks
  for select to anon, authenticated using (
    public.is_htdc_admin() or (
      is_visible = true and exists (
        select 1 from public.pages p
        where p.id = page_id and p.status = 'published'
      )
    )
  );
drop policy if exists "admins manage page blocks" on public.page_blocks;
create policy "admins manage page blocks" on public.page_blocks
  for all to authenticated using (public.is_htdc_admin()) with check (public.is_htdc_admin());

drop policy if exists "public read published staff" on public.staff;
create policy "public read published staff" on public.staff
  for select to anon, authenticated using (status = 'published' or public.is_htdc_admin());
drop policy if exists "admins manage staff" on public.staff;
create policy "admins manage staff" on public.staff
  for all to authenticated using (public.is_htdc_admin()) with check (public.is_htdc_admin());

drop policy if exists "public read published programs" on public.programs;
create policy "public read published programs" on public.programs
  for select to anon, authenticated using (status = 'published' or public.is_htdc_admin());
drop policy if exists "admins manage programs" on public.programs;
create policy "admins manage programs" on public.programs
  for all to authenticated using (public.is_htdc_admin()) with check (public.is_htdc_admin());

drop policy if exists "public read published gallery" on public.gallery_items;
create policy "public read published gallery" on public.gallery_items
  for select to anon, authenticated using (status = 'published' or public.is_htdc_admin());
drop policy if exists "admins manage gallery" on public.gallery_items;
create policy "admins manage gallery" on public.gallery_items
  for all to authenticated using (public.is_htdc_admin()) with check (public.is_htdc_admin());

drop policy if exists "public read site settings" on public.site_settings;
create policy "public read site settings" on public.site_settings
  for select to anon, authenticated using (true);
drop policy if exists "admins manage site settings" on public.site_settings;
create policy "admins manage site settings" on public.site_settings
  for all to authenticated using (public.is_htdc_admin()) with check (public.is_htdc_admin());

drop policy if exists "admins read revisions" on public.revisions;
create policy "admins read revisions" on public.revisions
  for select to authenticated using (public.is_htdc_admin());
drop policy if exists "admins create revisions" on public.revisions;
create policy "admins create revisions" on public.revisions
  for insert to authenticated with check (public.is_htdc_admin());
drop policy if exists "admins delete revisions" on public.revisions;
create policy "admins delete revisions" on public.revisions
  for delete to authenticated using (public.is_htdc_admin());

drop trigger if exists notices_updated_at on public.notices;
create trigger notices_updated_at before update on public.notices for each row execute function public.set_updated_at();
drop trigger if exists pages_updated_at on public.pages;
create trigger pages_updated_at before update on public.pages for each row execute function public.set_updated_at();
drop trigger if exists page_blocks_updated_at on public.page_blocks;
create trigger page_blocks_updated_at before update on public.page_blocks for each row execute function public.set_updated_at();
drop trigger if exists staff_updated_at on public.staff;
create trigger staff_updated_at before update on public.staff for each row execute function public.set_updated_at();
drop trigger if exists programs_updated_at on public.programs;
create trigger programs_updated_at before update on public.programs for each row execute function public.set_updated_at();
drop trigger if exists gallery_items_updated_at on public.gallery_items;
create trigger gallery_items_updated_at before update on public.gallery_items for each row execute function public.set_updated_at();
drop trigger if exists site_settings_updated_at on public.site_settings;
create trigger site_settings_updated_at before update on public.site_settings for each row execute function public.set_updated_at();

-- Public read is enabled for published site media; only admins can upload/change/delete.
insert into storage.buckets (id, name, public)
values ('htdc-public-media', 'htdc-public-media', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "public read HTDC media" on storage.objects;
create policy "public read HTDC media" on storage.objects
  for select to anon, authenticated using (bucket_id = 'htdc-public-media');
drop policy if exists "admins upload HTDC media" on storage.objects;
create policy "admins upload HTDC media" on storage.objects
  for insert to authenticated with check (bucket_id = 'htdc-public-media' and public.is_htdc_admin());
drop policy if exists "admins update HTDC media" on storage.objects;
create policy "admins update HTDC media" on storage.objects
  for update to authenticated using (bucket_id = 'htdc-public-media' and public.is_htdc_admin())
  with check (bucket_id = 'htdc-public-media' and public.is_htdc_admin());
drop policy if exists "admins delete HTDC media" on storage.objects;
create policy "admins delete HTDC media" on storage.objects
  for delete to authenticated using (bucket_id = 'htdc-public-media' and public.is_htdc_admin());
