-- Run ONCE in Supabase SQL Editor (adds customer name + a log of every message sent)
alter table reminders add column if not exists name text;

create table if not exists reminder_log (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  reminder_id bigint,
  target text,      -- 'customer' or 'owner'
  ok boolean,
  detail text       -- reply from the SMS service (shows the reason if it failed)
);
alter table reminder_log enable row level security;  -- only you can read it, in Table Editor
