-- Run ONCE in Supabase SQL Editor. Lets ONLY the owner (logged in to admin.html) read the customer data.
-- Replace YOUR_OWNER_EMAIL with the email you create for the owner login (3 places is not needed: 1 per line below).
-- To allow two people use:  in ('first@mail.com','second@mail.com')

create policy "owner can read" on quote_requests  for select to authenticated using ((auth.jwt() ->> 'email') in ('ajayroman08@gmail.com'));
create policy "owner can read" on reminders       for select to authenticated using ((auth.jwt() ->> 'email') in ('ajayroman08@gmail.com'));
create policy "owner can read" on location_shares for select to authenticated using ((auth.jwt() ->> 'email') in ('ajayroman08@gmail.com'));
create policy "owner can read" on reminder_log    for select to authenticated using ((auth.jwt() ->> 'email') in ('ajayroman08@gmail.com'));
