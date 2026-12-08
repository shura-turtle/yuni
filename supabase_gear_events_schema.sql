-- Yuni Real-World Hardware Marketplace, Booking & Event Approval Schema
-- Clean slate: no hardcoded dummy rows

-- 1. Hardware Gear Items
create table if not exists public.gear_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null,
  owner_name text not null default 'High Privilege',
  name text not null,
  description text not null default '',
  image_url text,
  pickup_place text not null,
  rent_points_per_day int not null default 10,
  rent_mmk_per_day int not null default 1000,
  buy_price_mmk int not null default 0,
  stock_qty int not null default 1 check (stock_qty >= 0),
  is_for_rent boolean not null default true,
  is_for_buy boolean not null default false,
  created_at timestamptz not null default now()
);

-- 2. Hardware Rental Bookings
create table if not exists public.gear_bookings (
  id uuid primary key default gen_random_uuid(),
  gear_id uuid not null references public.gear_items(id) on delete cascade,
  student_id uuid not null,
  student_name text not null default 'Student',
  start_date date not null,
  end_date date not null,
  days int not null default 1,
  total_points int not null default 0,
  total_mmk int not null default 0,
  payment_method text not null default 'points',
  status text not null default 'pending' check (status in ('pending', 'confirmed', 'returned', 'cancelled')),
  idempotency_key text unique,
  created_at timestamptz not null default now()
);

-- 3. Hardware Outright Buy Orders
create table if not exists public.gear_orders (
  id uuid primary key default gen_random_uuid(),
  gear_id uuid not null references public.gear_items(id) on delete cascade,
  buyer_id uuid not null,
  buyer_name text not null default 'Student',
  qty int not null default 1 check (qty > 0),
  total_mmk int not null default 0,
  status text not null default 'paid' check (status in ('paid', 'completed', 'cancelled')),
  idempotency_key text unique,
  created_at timestamptz not null default now()
);

-- 4. Campus Events with Student Request -> High Privilege Approval Flow
create table if not exists public.campus_events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  event_type text not null default 'Tech',
  campus text not null default 'MIIT',
  date_label text not null,
  time_label text not null default '10:00 AM',
  host text not null default 'Student Club',
  place text not null,
  fee_mmk int not null default 0,
  prize_label text not null default '50 PTS',
  detail text not null default '',
  agenda text not null default '',
  requester_id uuid not null,
  requester_name text not null default 'Student',
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

-- 5. Event Registrations
create table if not exists public.event_registrations (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.campus_events(id) on delete cascade,
  student_id uuid not null,
  ticket_code text not null,
  created_at timestamptz not null default now(),
  unique (event_id, student_id)
);

-- Enable RLS
alter table public.gear_items enable row level security;
alter table public.gear_bookings enable row level security;
alter table public.gear_orders enable row level security;
alter table public.campus_events enable row level security;
alter table public.event_registrations enable row level security;

-- Gear Policies
drop policy if exists "gear_items_select" on public.gear_items;
create policy "gear_items_select" on public.gear_items for select to authenticated using (true);

drop policy if exists "gear_items_insert" on public.gear_items;
create policy "gear_items_insert" on public.gear_items for insert to authenticated with check (auth.uid() = owner_id);

drop policy if exists "gear_items_update" on public.gear_items;
create policy "gear_items_update" on public.gear_items for update to authenticated using (true) with check (true);

drop policy if exists "gear_items_delete" on public.gear_items;
create policy "gear_items_delete" on public.gear_items for delete to authenticated using (auth.uid() = owner_id);

drop policy if exists "gear_bookings_all" on public.gear_bookings;
create policy "gear_bookings_all" on public.gear_bookings for all to authenticated using (true) with check (true);

drop policy if exists "gear_orders_all" on public.gear_orders;
create policy "gear_orders_all" on public.gear_orders for all to authenticated using (true) with check (true);

-- Events Policies
drop policy if exists "campus_events_select" on public.campus_events;
create policy "campus_events_select" on public.campus_events for select to authenticated using (true);

drop policy if exists "campus_events_insert" on public.campus_events;
create policy "campus_events_insert" on public.campus_events for insert to authenticated with check (auth.uid() = requester_id);

drop policy if exists "campus_events_update" on public.campus_events;
create policy "campus_events_update" on public.campus_events for update to authenticated using (true) with check (true);

drop policy if exists "campus_events_delete" on public.campus_events;
create policy "campus_events_delete" on public.campus_events for delete to authenticated using (true);

drop policy if exists "event_registrations_all" on public.event_registrations;
create policy "event_registrations_all" on public.event_registrations for all to authenticated using (true) with check (true);

-- Atomic RPC: Book Gear (prevents overselling & handles idempotency)
create or replace function public.book_gear(
  p_gear_id uuid,
  p_student_id uuid,
  p_student_name text,
  p_start_date date,
  p_end_date date,
  p_days int,
  p_total_points int,
  p_total_mmk int,
  p_payment_method text,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_existing public.gear_bookings%rowtype;
  v_stock int;
  v_booking public.gear_bookings%rowtype;
begin
  if p_idempotency_key is not null then
    select * into v_existing from public.gear_bookings where idempotency_key = p_idempotency_key;
    if found then
      return to_jsonb(v_existing);
    end if;
  end if;

  select stock_qty into v_stock from public.gear_items where id = p_gear_id for update;
  if not found then
    raise exception 'Gear item not found';
  end if;
  if v_stock < 1 then
    raise exception 'Out of stock';
  end if;

  update public.gear_items set stock_qty = stock_qty - 1 where id = p_gear_id;

  insert into public.gear_bookings (
    gear_id, student_id, student_name, start_date, end_date,
    days, total_points, total_mmk, payment_method, status, idempotency_key
  ) values (
    p_gear_id, p_student_id, p_student_name, p_start_date, p_end_date,
    p_days, p_total_points, p_total_mmk, p_payment_method, 'pending', p_idempotency_key
  ) returning * into v_booking;

  return to_jsonb(v_booking);
end;
$$;

-- Atomic RPC: Buy Gear Outright
create or replace function public.buy_gear(
  p_gear_id uuid,
  p_buyer_id uuid,
  p_buyer_name text,
  p_qty int,
  p_total_mmk int,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_existing public.gear_orders%rowtype;
  v_stock int;
  v_order public.gear_orders%rowtype;
begin
  if p_idempotency_key is not null then
    select * into v_existing from public.gear_orders where idempotency_key = p_idempotency_key;
    if found then
      return to_jsonb(v_existing);
    end if;
  end if;

  select stock_qty into v_stock from public.gear_items where id = p_gear_id for update;
  if not found then
    raise exception 'Gear item not found';
  end if;
  if v_stock < p_qty then
    raise exception 'Not enough stock available';
  end if;

  update public.gear_items set stock_qty = stock_qty - p_qty where id = p_gear_id;

  insert into public.gear_orders (
    gear_id, buyer_id, buyer_name, qty, total_mmk, status, idempotency_key
  ) values (
    p_gear_id, p_buyer_id, p_buyer_name, p_qty, p_total_mmk, 'paid', p_idempotency_key
  ) returning * into v_order;

  return to_jsonb(v_order);
end;
$$;

-- Atomic RPC: Return or Cancel Booking (restores stock)
create or replace function public.set_booking_status(
  p_booking_id uuid,
  p_new_status text
)
returns jsonb
language plpgsql
security definer
as $$
declare
  v_booking public.gear_bookings%rowtype;
begin
  select * into v_booking from public.gear_bookings where id = p_booking_id for update;
  if not found then
    raise exception 'Booking not found';
  end if;

  if (v_booking.status = 'pending' or v_booking.status = 'confirmed') and (p_new_status = 'returned' or p_new_status = 'cancelled') then
    update public.gear_items set stock_qty = stock_qty + 1 where id = v_booking.gear_id;
  end if;

  update public.gear_bookings set status = p_new_status where id = p_booking_id returning * into v_booking;
  return to_jsonb(v_booking);
end;
$$;

-- Storage bucket for gear images
insert into storage.buckets (id, name, public)
values ('gear-images', 'gear-images', true)
on conflict (id) do nothing;

drop policy if exists "Public read gear-images" on storage.objects;
create policy "Public read gear-images"
  on storage.objects for select to public
  using (bucket_id = 'gear-images');

drop policy if exists "Authenticated upload gear-images" on storage.objects;
create policy "Authenticated upload gear-images"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'gear-images');
