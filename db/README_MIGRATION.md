# Users, playlists, and i18n migration

## Run the migration

**If you already have a `users` table** (e.g. with `emailaddress`, `nusername`, `npwd`, `plainparted`, `valid`, `ID`):

1. Run **`migration_add_user_profiles_playlists.sql`** against your `videos` database.  
   This only creates the extra tables (`user_profiles`, `playlists`, `playlist_items`, `video_views`, `tell_a_friend_log`, `user_category_interest`, `languages`, `translations`) and **does not change** your existing `users` table.
2. Promote an admin in the DB (use your real email or username):
   ```sql
   UPDATE users SET role = 'admin' WHERE LOWER(TRIM(emailaddress)) = 'your@email.com' LIMIT 1;
   ```
3. Log in and use Admin → Users & managers, Admin → Languages, and user Profile/Playlists as needed.

**If you do not have a `users` table yet**, you can run `migration_users_playlists_i18n.sql` instead; it creates a new `users` table plus all supporting tables. The app is currently written for your existing `users` schema, so prefer the add-on migration above.

## What was added

- **Users** – Login/register, profile (theme + language), playlists, video view tracking.
- **Playlists** – Users can create playlists and save videos (YouTube IDs); playlists are listed under Profile and My playlists.
- **Video views** – Each view on a video detail page is recorded (optionally per user) for sorting/stats; admin can reset views per user or all.
- **Tell a friend** – Logged-in users can send a friend’s email from the video page; email is sent if mail settings are configured.
- **Languages & translations** – Admin can add languages and key/value translations; use `#request.t('key', 'Default')#` in templates. User’s language preference is applied when logged in.
- **Themes** – User profile can select a theme (from `sitethemes`); layout stays the same, colors follow the theme.

## URLs

- Login: `/auth/login.cfm`
- Register: `/auth/register.cfm`
- Logout: `/auth/logout.cfm`
- Profile: `/user/profile.cfm`
- My playlists: `/user/playlists.cfm`
- Admin users: `/admin/users.cfm`
- Admin languages: `/admin/languages.cfm`
