-- LEROC — Boutique : catalogue des articles
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Les visiteurs voient uniquement les articles publiés.
-- Seuls les administrateurs validés peuvent ajouter, modifier ou supprimer des articles.
-- Les photos utilisent le bucket public existant "leroc-equipes".

create table if not exists public.shop_products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) > 0),
  description text,
  price numeric(10,2) not null default 0 check (price >= 0),
  sizes text,
  color text,
  stock integer check (stock is null or stock >= 0),
  photo_url text,
  category text,
  is_published boolean not null default false,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists shop_products_display_idx
  on public.shop_products (is_published, display_order, created_at desc);

alter table public.shop_products enable row level security;

grant select on public.shop_products to anon, authenticated;
grant insert, update, delete on public.shop_products to authenticated;

drop policy if exists "Published shop products are public" on public.shop_products;
create policy "Published shop products are public"
on public.shop_products for select to anon, authenticated
using (is_published = true);

drop policy if exists "Admins manage shop products" on public.shop_products;
create policy "Admins manage shop products"
on public.shop_products for all to authenticated
using (public.is_leroc_admin())
with check (public.is_leroc_admin());
