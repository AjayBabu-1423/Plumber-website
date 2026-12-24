-- Run ONCE in Supabase SQL Editor (after database-setup.sql).
-- Replace YOUR_OWNER_EMAIL with the owner login email (3 places).

create table if not exists bookings (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  user_id uuid references auth.users(id) on delete set null,
  name text, phone text, service text,
  visit_date date, time_slot text, address text, notes text,
  status text default 'new'          -- new, confirmed, done, cancelled
);
alter table bookings enable row level security;

-- visitors without an account can book
create policy "guests can book" on bookings for insert to anon with check (user_id is null);
-- logged-in customers can book (linked to their account)
create policy "customers can book" on bookings for insert to authenticated with check (user_id is null or user_id = auth.uid());
-- customers see only their own bookings
create policy "customers see own bookings" on bookings for select to authenticated using (user_id = auth.uid());
-- the owner sees and updates everything
create policy "owner reads bookings" on bookings for select to authenticated using ((auth.jwt() ->> 'email') in ('ajayroman08@gmail.com'));
create policy "owner updates bookings" on bookings for update to authenticated
  using ((auth.jwt() ->> 'email') in ('ajayroman08@gmail.com'))
  with check ((auth.jwt() ->> 'email') in ('ajayroman08@gmail.com'));
