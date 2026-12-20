# BlueLine Plumbing website

One-page plumbing website (services, AC and water purifier, reminders, reviews, location sharing).
Customer forms save to a Supabase database.

## Files
- `index.html` – the whole website (this is the file GitHub Pages shows)
- `manifest.webmanifest`, `sw.js`, `icon-192.png`, `icon-512.png`, `apple-touch-icon.png` – make the site installable as a phone app and usable offline
- `database/database-setup.sql` – run once in Supabase to create the tables

## Before you deploy
1. Create a free project at https://supabase.com
2. In Supabase open **SQL Editor**, paste `database/database-setup.sql`, click **Run**
3. In Supabase open **Project Settings > API** and copy the Project URL and the anon public key
4. In `index.html`, search for `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_ANON_KEY` and replace them with your values
5. Replace the placeholder phone numbers (`+91 00000 00000`, `910000000000`) and `hello@example.com` with the real ones

## Deploy on GitHub Pages
1. Create a new repository on GitHub (for example `plumber-website`)
2. Upload every file in this folder: `index.html`, `manifest.webmanifest`, `sw.js`, the three `.png` icons, `README.md` and the `database` folder (Add file > Upload files)
3. Go to **Settings > Pages**
4. Under **Build and deployment**, choose **Deploy from a branch**, select branch `main` and folder `/ (root)`, then **Save**
5. After a minute the site is live at `https://YOUR-USERNAME.github.io/plumber-website/`

## Notes
- The Supabase anon key is meant to be public. Safety comes from the insert-only rules in the SQL file.
- You can read customer data in Supabase under **Table Editor**.
- Add a short privacy note, because the forms collect phone numbers and locations.

## Use on a phone
- Works on any phone, tablet or computer from the same link.
- Android (Chrome): menu > **Install app** / **Add to Home screen**.
- iPhone (Safari): **Share** > **Add to Home Screen**.
- The site must be opened over https (GitHub Pages is), so location sharing and install work.
