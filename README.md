# VideoScript

VideoScript is an open-source ColdFusion (CFML) video site. It is free to use, free to modify, and free to share. There are no ads, no paid edition, and no license fee.

The script browses, searches, and plays videos from one active source at a time: YouTube, Vimeo, or Dailymotion. Visitors can search, open a watch page, leave comments, rate videos, and save playlists. Administrators choose the video source, manage users and languages, and store API credentials in the database.

Repository: [https://github.com/JattJames/videoscript](https://github.com/JattJames/videoscript)

## What this script can do

### Public video site

- Browse popular and trending videos, recent uploads, top viewed, top rated, featured, discussed, linked, and favorite lists.
- Search by keyword, and run an advanced search by keyword, language, date range, author, and sort order.
- Open a watch page with the embedded player, title, channel, view count, duration, and publish date.
- Page through comments, 10 at a time.
- Rate a video and see the local rating on the watch page.
- Browse by category, subcategory, tag, and channel/author.
- Use the sidebar calendar to see how many videos were found for each day. Click a day to see those videos grouped by category.
- Switch between light and dark themes.
- Use the site on desktop and smaller screens. Bootstrap 5 and the Argon-inspired theme are included locally.

### Accounts and community

- Register, sign in, sign out, and reset a password.
- Edit a profile, including theme and language.
- Create playlists and save videos to them.
- Send a tell-a-friend message when mail settings are configured.
- Contact the site owner from the contact page.

### Administration

- Sign in as an administrator.
- Choose one active video source: YouTube, Vimeo, or Dailymotion. Only that source is used on the public site.
- Save a YouTube API key, a Vimeo access token, and an optional Dailymotion key.
- Set a daily YouTube request limit and see usage on the public site.
- Manage users and roles.
- Add languages and translations.

### Video sources

| Source | What you need | Notes |
| --- | --- | --- |
| YouTube | A YouTube Data API v3 key | Default source. Search, categories, comments, and the day calendar use the YouTube API. |
| Vimeo | A Vimeo access token | Used only when Vimeo is the active source. |
| Dailymotion | Optional API key | Public Dailymotion search can run without a key. |

YouTube does not provide a 5-star rating through the Data API. Star values on listing cards are not live YouTube ratings. Hearts on the watch page use ratings stored by this script.

The sidebar calendar shows the newest videos found for each day. YouTube returns at most 50 videos in one search, so a full day is shown as `50+`.

## Requirements

- Adobe ColdFusion 2018 or later. This project is maintained against ColdFusion 2023.
- MySQL 5.5 or later.
- A web server mapping that can run `.cfm` and `.cfc` files.
- For YouTube: a Google Cloud project with **YouTube Data API v3** enabled, and an API key.
- For Vimeo: a Vimeo access token, if Vimeo is the active source.

No CDN is required for the application CSS and JavaScript. Bootstrap, TinyMCE, and the other front-end assets are included in the project.

## Install

1. Copy this project into your ColdFusion web root. A typical folder name is `videoscript`.
2. Create a MySQL database, for example `videos`.
3. Import the schema and starter data:

   ```sql
   -- In MySQL, from the project folder
   SOURCE videos.sql;
   SOURCE videos_seed_data.sql;
   SOURCE videos_apis_quota.sql;
   SOURCE videos_apis_active.sql;
   SOURCE videos_languages.sql;
   SOURCE db/migration_video_providers.sql;
   SOURCE db/migration_users_playlists_i18n.sql;
   ```

   If a table or column already exists, skip the file that would create it again, or run the matching migration notes in `db/README_MIGRATION.md`.

4. Create a ColdFusion datasource named `videos` that points at that database.
5. Edit `Application.cfc` and set the datasource name, database user, and database password:
   - `Application.dsn`, `Application.dbUser`, and `Application.dbPass`
   - `request.dsn`, `request.user`, and `request.pass`

   The site URL and folder path are detected automatically.
6. Open the site, then open `?reinit=1` once so the application picks up the new settings.
7. Sign in as an administrator and add your API key.

## API key

This repository does **not** include a real YouTube API key.

The starter database row uses this placeholder:

```text
put your dummy key -- here
```

Replace that placeholder with your own key. Do not commit a real key.

1. Create a key in Google Cloud Console for YouTube Data API v3.
2. Sign in to the site as an administrator.
3. Open **Admin → Video API** (`/admin/video-api.cfm`).
4. Leave the video site set to YouTube.
5. Paste your key in **YouTube API key**.
6. Save.

Until a real key is saved, YouTube pages show that the API is not configured.

Vimeo and Dailymotion credentials are saved on the same admin page. Only the selected source is used.

## Default administrator

`videos.sql` creates a starter administrator:

- Email: `admin@example.com`
- Username: `admin`
- Password: `admin`

Change that password immediately after the first sign-in. Do not leave the starter account unchanged on a public server.

Admin pages:

- Dashboard: `/admin/index.cfm`
- Video API: `/admin/video-api.cfm`
- Users: `/admin/users.cfm`
- Languages: `/admin/languages.cfm`

## Everyday pages

| Page | Purpose |
| --- | --- |
| `/videos.cfm` | Home listing, sidebar, calendar, and search entry |
| `/videos.cfm?action=show&ID=VIDEO_ID` | Watch page |
| `/videos.cfm?action=advsearch` | Advanced search |
| `/results.cfm` | Keyword search results |
| `/auth/login.cfm` | Sign in |
| `/auth/register.cfm` | Create an account |
| `/user/profile.cfm` | Profile |
| `/user/playlists.cfm` | Playlists |
| `/contact.cfm` | Contact form |

## Project layout

```text
Application.cfc          Application startup, datasource, and request setup
videos.cfm               Main public video pages
calendar.cfm             Day counts for the sidebar calendar
admin/                   Admin pages and CFCs
admin/com/               Video source clients, users, sanitizing, assets
auth/                    Login, registration, and password reset
user/                    Profile, playlists, ratings, and sharing
includes/                Shared page fragments
css/ and js/             Site styles and scripts
frontend/assets/         Local Bootstrap and TinyMCE files
db/                      Extra schema migrations
videos.sql               Base schema and starter rows
videos_seed_data.sql     Starter categories, subcategories, and tags
```

SQL belongs in the CFCs under `admin/com/`. Public pages call those components.

## YouTube quota

YouTube Data API v3 has a daily quota. Search requests cost more than the simple local counter shown in the site banner. The sidebar calendar loads one search per day of the visible month and caches the result for 60 minutes.

If Google returns a quota or rate-limit error, browsing and the calendar can fail until the quota resets. Use your own API key, and keep the daily limit in the admin page realistic for your Google project.

## Mail

Password reset and tell-a-friend messages use the `mailsettings` table. Add your mail server, port, username, and password there before expecting those messages to send. Do not commit real mail passwords.

## Security notes

- Replace the starter admin password.
- Keep API keys, mail passwords, and database passwords out of git.
- The placeholder `put your dummy key -- here` is not a working key.
- Form posts use server-side checks. Admin pages require an administrator session.

## Open source and free to use

VideoScript is open source and free to use.

You may:

- Use it for personal or commercial sites
- Study and modify the code
- Share the original or your modified version

There is no charge and no advertising requirement.

The license is the MIT License. See [LICENSE](LICENSE).

Third-party assets keep their own licenses, including Bootstrap and TinyMCE under `frontend/assets/`.

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/JattJames/videoscript).

When you change the script:

- Keep API keys and passwords out of the commit
- Keep SQL in CFCs, not in public `.cfm` pages
- Test the public listing, watch page, search, and admin API page after a change
