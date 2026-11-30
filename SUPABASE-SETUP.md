# Supabase setup for HTDC CMS

This guide is for the repository owner. Do not send passwords, access tokens, service-role keys, or database credentials in chat or commit them to Git.

## 1. Create the project

1. Create a Supabase account and a new project for the HTDC CMS.
2. Choose a strong database password and save it in your own password manager.
3. Wait for the database to finish provisioning.
4. Open **SQL Editor** in the Supabase dashboard.
5. Run the migration file from this repository:
   `supabase/migrations/0001_initial_schema.sql`

## 2. Create the first administrator

1. Open **Authentication → Users** and invite/create the email address that should administer the website.
2. Verify that the account belongs to you.
3. In the SQL Editor, run the following after replacing the email with your own verified admin email:

```sql
update auth.users
set raw_app_meta_data =
  coalesce(raw_app_meta_data, '{}'::jsonb) ||
  jsonb_build_object('role', 'admin')
where email = 'YOUR-VERIFIED-ADMIN-EMAIL';
```

4. Sign out and sign in again so the new JWT includes the updated app metadata.
5. Never set the role in user-editable `user_metadata`. Only server-managed `app_metadata` is used by the database authorization policies.

## 3. Public client configuration

The browser frontend will eventually need only:
- Supabase Project URL
- Supabase publishable/anon key

These are public client values and are safe to use in a browser when the Row Level Security policies are correctly enabled. Keep the service-role key private at all times; it must never appear in HTML, JavaScript, GitHub Pages, or this repository.

The project URL and publishable key will be added to a dedicated public configuration file in a later implementation phase. Do not add them until the frontend integration is ready.

## 4. Before enabling production

- Confirm RLS is enabled on every public table.
- Test that an anonymous visitor can read published content but cannot insert, update, or delete anything.
- Test that a non-admin authenticated user still cannot write.
- Test that the designated admin can manage content and upload media.
- Keep the current static website as the public fallback until these tests and screenshot comparisons pass.

## Current status

This repository contains the initial schema and security policies only. No Supabase project has been connected, no administrator has been provisioned, and no CMS feature is live yet.
