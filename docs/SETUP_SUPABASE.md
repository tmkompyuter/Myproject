# Supabase setup

## Run the migrations

1. Create a Supabase project and open **SQL Editor** in its dashboard.
2. Open each file in `supabase/migrations/` and run the complete contents in this order:
   1. `001_enums_and_tables.sql`
   2. `002_helper_functions.sql`
   3. `003_rls_policies.sql`
   4. `004_storage.sql`
3. Confirm each query completes before running the next file. These are ordered migrations; run them once against a fresh project. Step 2A does not add seed data or booking functions.

The signup trigger creates a `customer` profile automatically when a user is added to Supabase Auth.

## Make the first superadmin

After app registration is available, register your own account normally. In SQL Editor, replace the example email below with that account's email and run:

```sql
update public.profiles
set role = 'superadmin'
where lower(email) = lower('you@example.com')
returning id, email, role;
```

Check that the result contains exactly the intended account and shows `superadmin`. The SQL Editor runs with a privileged database context; ordinary users cannot promote themselves or change their `hall_id`.

## Configure the app

Copy `.env.example` to `.env.local` and set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` to the project's public client values. Never put a service-role key in the frontend or commit `.env.local`.
