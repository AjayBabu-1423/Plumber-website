-- Run this ONCE in Supabase: SQL Editor -> New query -> paste -> Run
-- (run database-setup.sql first)

-- 0. Customer name + message log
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

-- 1. Work out the next due date automatically for every reminder
alter table reminders add column if not exists next_due date;

create or replace function set_next_due() returns trigger language plpgsql as $$
begin
  new.next_due := (new.last_done + make_interval(months => new.repeat_months))::date;
  return new;
end $$;

drop trigger if exists trg_next_due on reminders;
create trigger trg_next_due
  before insert or update of last_done, repeat_months on reminders
  for each row execute function set_next_due();

update reminders
  set next_due = (last_done + make_interval(months => repeat_months))::date
  where next_due is null and last_done is not null;

-- 2. Run the reminder sender every day at 9:00 AM India time (03:30 UTC)
--    Your project address is already filled in. Replace ONLY YOUR_CRON_SECRET with any long made-up text
--    (use the same text for the CRON_SECRET secret in Supabase). Do not upload this file to GitHub after that.
create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.schedule(
  'send-reminders-daily',
  '30 3 * * *',
  $$
  select net.http_post(
    url := 'https://osynhemxtwdlubjytram.supabase.co/functions/v1/send-reminders',
    headers := '{"Content-Type":"application/json","x-cron-secret":"YOUR_CRON_SECRET"}'::jsonb,
    body := '{}'::jsonb
  );
  $$
);
