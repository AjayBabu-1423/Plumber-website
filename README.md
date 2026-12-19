# SRI DK ENTERPRISES website

One-page plumbing website (services, AC and water purifier, reminders, reviews, location sharing).
Customer forms save to a Supabase database.

## Files
- `index.html` – the whole website (this is the file GitHub Pages shows)
- `admin.html` – private owner page: customers, bookings (with status), enquiries, reminders, locations (login required)
- `images/` – product photos used on the site
- `manifest.webmanifest`, `sw.js`, `icon-192.png`, `icon-512.png`, `apple-touch-icon.png` – make the site installable as a phone app and usable offline
- `database/database-setup.sql` – run once in Supabase to create the tables

## Before you deploy
1. Create a free project at https://supabase.com
2. In Supabase open **SQL Editor**, paste `database/database-setup.sql`, click **Run**
3. In Supabase open **Project Settings > API** and copy the Project URL and the publishable key (starts with `sb_publishable_`)
4. In `index.html`, search for `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_PUBLISHABLE_KEY` and replace them with your values
5. Replace the placeholder phone numbers (`+91 00000 00000`, `910000000000`) and `hello@example.com` with the real ones

## Deploy on GitHub Pages
1. Create a new repository on GitHub (for example `plumber-website`)
2. Upload every file in this folder: `index.html`, `manifest.webmanifest`, `sw.js`, the three `.png` icons, `README.md` and the `database` folder (Add file > Upload files)
3. Go to **Settings > Pages**
4. Under **Build and deployment**, choose **Deploy from a branch**, select branch `main` and folder `/ (root)`, then **Save**
5. After a minute the site is live at `https://YOUR-USERNAME.github.io/plumber-website/`

## Notes
- The Supabase publishable key is meant to be public. Safety comes from the insert-only rules in the SQL file.
- You can read customer data in Supabase under **Table Editor**.
- Add a short privacy note, because the forms collect phone numbers and locations.

## Use on a phone
- Works on any phone, tablet or computer from the same link.
- Android (Chrome): menu > **Install app** / **Add to Home screen**.
- iPhone (Safari): **Share** > **Add to Home Screen**.
- The site must be opened over https (GitHub Pages is), so location sharing and install work.

## Automatic SMS reminders
On the due date, an SMS goes to the customer AND to the shop owner (8870502949 and 9585454655), then the reminder repeats every cycle. Change who gets the owner message with the secret `OWNER_PHONES` (comma separated), and send earlier with `REMIND_DAYS_BEFORE` (e.g. 1).

Files: `backend/send-reminders/index.ts` (the sender) and `database/reminders-setup.sql` (due dates + daily schedule).

1. Get an SMS account at https://www.fast2sms.com, recharge the wallet and copy your API key (Dev API section).
2. Supabase > **Edge Functions** > **Deploy a new function** > name it `send-reminders`, paste `backend/send-reminders/index.ts`, deploy.
3. Open that function's settings and switch **Verify JWT** OFF (the function protects itself with a secret instead).
4. Supabase > **Edge Functions > Secrets**, add:
   - `FAST2SMS_API_KEY` = your Fast2SMS key
   - `CRON_SECRET` = any long random text you make up
   - For DLT template SMS (recommended for business use) also add `SMS_ROUTE` = `dlt`, `DLT_SENDER_ID`, `DLT_MESSAGE_ID`. Your template needs two `{#var#}` values: the item (e.g. "AC regular service") and the due date.
5. In `database/reminders-setup.sql` replace `YOUR_PROJECT_REF` (the part before `.supabase.co` in your Project URL) and `YOUR_CRON_SECRET` (same text as step 4), then run it in the SQL Editor.
6. Test: add a reminder on the site with your own number and a last-done date about 6 months ago. In Supabase open the `send-reminders` function and click **Test** (add header `x-cron-secret`), or wait for 9 AM.

Notes: SMS costs money per message. Indian business SMS normally needs DLT registration; the free-text "Quick SMS" route may not be allowed on every account.

### If reminders are not being sent
1. Run `database/reminders-update.sql` in the SQL Editor (adds the name column and the log table).
2. Open **Table Editor > reminder_log**. Each attempt is listed with the reply from the SMS service in `detail`. Empty table = the daily job never ran (check steps 2-5 above: function deployed, Verify JWT off, secrets added, `YOUR_PROJECT_REF` and `YOUR_CRON_SECRET` replaced in the cron SQL).
3. `detail` mentions a blocked route or DLT = your Fast2SMS account only allows DLT templates. Set `SMS_ROUTE` = `dlt` with the template IDs (customer template: 2 variables; owner template `DLT_OWNER_MESSAGE_ID`: 4 variables = name, phone, item, date).
4. `detail` mentions balance or key = recharge the wallet or re-copy the API key.
5. Test any time: Supabase > Edge Functions > `send-reminders` > Test, with header `x-cron-secret` = your CRON_SECRET. A reminder whose next due date is today or earlier is sent immediately.

## Customer list (owner page)
`admin.html` shows every customer in one place: Customers (merged by phone number), Quote requests, Reminders, Locations and Reviews, with search and CSV download. Open it at `https://YOUR-USERNAME.github.io/plumber-website/admin.html` (also linked as "Owner login" in the footer).

1. Supabase > **Authentication > Users > Add user**: create the owner email and a strong password (tick auto-confirm).
2. Supabase > **Authentication > Sign In / Providers**: keep Email enabled and "Allow new users to sign up" ON (customers need it). Customers still cannot see other people's data, because only the owner email is allowed to read everything.
3. Open `database/admin-access.sql`, replace `YOUR_OWNER_EMAIL` with that email, run it in the SQL Editor.
4. In `admin.html` replace `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_PUBLISHABLE_KEY` (same values as in `index.html`).
5. Upload to GitHub, open the admin link and log in.

Customer data is never shown on the public website. Only the logged-in owner email can read it.

## Online booking and customer accounts
1. Run `database/bookings-setup.sql` in the Supabase SQL Editor (replace `YOUR_OWNER_EMAIL` first).
2. Customers book on the site (date + time slot). Guests can book without an account; customers who log in see their booking history and status.
3. The owner sees every booking in `admin.html` > Bookings and can change its status (new, confirmed, done, cancelled).
4. Customers get a confirmation email when they create an account. The free built-in Supabase sender allows only a few emails per hour; add your own email sender (SMTP) if many customers sign up.

## WhatsApp button
A green WhatsApp button stays on every page and opens a chat with 8870502949. To change the number, search `918870502949` in `index.html`.

### Secrets list for the send-reminders function
Add these in Supabase > Edge Functions > Secrets:
- `DB_SECRET_KEY` = your Secret key from Project Settings > API Keys (starts with `sb_secret_`). Server only, never put it in a web page.
- `CRON_SECRET` = the same made-up text you put in `reminders-setup.sql`
- `FAST2SMS_API_KEY` = from your Fast2SMS account
