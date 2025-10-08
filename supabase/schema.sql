-- CHILI POS - Supabase schema and seed

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  position int default 0
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  price numeric(10,2) not null,
  veg boolean default true,
  image_url text,
  discount_pct int,
  category_id uuid references public.categories(id) on delete set null
);

create table if not exists public.tables (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  seats int default 4
);

create type order_type as enum ('dine_in','take_away','delivery');

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  table_id uuid references public.tables(id),
  customer_name text,
  type order_type not null default 'dine_in',
  status text not null default 'open',
  sub_total numeric(10,2) not null default 0,
  tax numeric(10,2) not null default 0,
  total numeric(10,2) not null default 0,
  created_at timestamptz default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid references public.orders(id) on delete cascade,
  product_id uuid references public.products(id),
  qty int not null default 1,
  price numeric(10,2) not null,
  total numeric(10,2) not null
);

-- RLS
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.tables enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

create policy "read all" on public.categories for select using (true);
create policy "read all" on public.products for select using (true);
create policy "read all" on public.tables for select using (true);
create policy "insert anon" on public.orders for insert with check (true);
create policy "select own" on public.orders for select using (true);
create policy "insert anon oi" on public.order_items for insert with check (true);
create policy "select oi" on public.order_items for select using (true);

-- Seed categories
insert into public.categories (slug, name, position) values
  ('all','All',0),
  ('breakfast','Breakfast',1),
  ('soups','Soups',2),
  ('pasta','Pasta',3),
  ('main','Main Course',4),
  ('burgers','Burgers',5)
on conflict (slug) do nothing;

-- Seed products
with c as (
  select slug, id from public.categories
)
insert into public.products (name, price, veg, image_url, discount_pct, category_id) values
  ('Tasty Vegetable Salad Healthy Diet', 17.99, true, null, 20, (select id from c where slug='all')),
  ('Original Chess Meat Burger With Chips', 23.99, false, null, null, (select id from c where slug='breakfast')),
  ('Tacos Salsa With Chickens Grilled', 14.99, false, null, null, (select id from c where slug='soups')),
  ('Fresh Orange Juice With Basil Seed', 12.99, true, null, null, (select id from c where slug='pasta')),
  ('Meat Sushi Maki Tuna, Ship And Other', 9.99, false, null, null, (select id from c where slug='main')),
  ('Original Chess Burger With French Fries', 10.59, true, null, 20, (select id from c where slug='burgers'))
on conflict do nothing;

-- Seed tables
insert into public.tables (name, seats) values ('Table 1', 4), ('Table 2', 4), ('Table 3', 6), ('Table 4', 4)
on conflict (name) do nothing;


