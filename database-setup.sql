-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run

create table quote_requests (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  name text, phone text, need text, details text
);
create table reminders (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  phone text, device text, reminder_type text, last_done date, repeat_months int
);
create table reviews (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  name text, stars int, review text
);
create table location_shares (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  name text, phone text, need text, lat double precision, lng double precision, address text
);

-- Security: website visitors may ONLY add rows. Only you (logged in to Supabase) can read them.
alter table quote_requests enable row level security;
alter table reminders enable row level security;
alter table reviews enable row level security;
alter table location_shares enable row level security;

create policy "visitors can add" on quote_requests for insert to anon with check (true);
create policy "visitors can add" on reminders for insert to anon with check (true);
create policy "visitors can add" on reviews for insert to anon with check (true);
create policy "visitors can add" on location_shares for insert to anon with check (true);
