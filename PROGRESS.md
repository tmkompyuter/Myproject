# Progress
- [x] Step 0: repo, spec, handoff files
- [x] Step 1: project skeleton, routing, i18n (tk/en/ru)
- [x] Step 2A: database schema and security (RLS, storage)
- [ ] Step 2B: database functions and seed data
  - [x] Part 1: booking functions (005-009) and tests
  - [ ] Part 2: seed data
- [ ] Step 3: halls list and hall detail
- [ ] Step 4: menu, packages, custom builder, price
- [ ] Step 5: auth and booking requests
- [ ] Step 6: slot availability calendar
- [ ] Step 7: hall admin panel
- [ ] Step 8: superadmin panel and invite function
- [ ] Step 9: security review, mobile and language polish
- [ ] Step 10: deployment

## Session status
- Done: Step 1 app foundation; Step 2A schema, signup/privilege triggers, RLS, storage, docs, and database types; Step 2B part 1 booking functions (005-009), manual test script, docs, and types.
- In progress: none.
- Next step: Step 2B part 2, seed data (halls, menus, packages, test users).

## Decisions
- Use Tailwind CSS 4 through its Vite plugin; keep page content as localized placeholders until its planned steps.
- Use `/requests` for the customer request page.
- Default to Turkmen and persist the selected language in browser storage.
- Use patched i18next and React Router releases after npm audit identified production advisories.
- Keep the Supabase client inactive until both public environment variables are configured.
- `hall_admin` profiles must reference a hall; more than one administrator may manage the same hall.
- Use a generated UUID for package/menu links plus a unique package/item pair.
- Grant trusted `service_role` full database-table privileges; never expose its key in the client.
- No booking functions or seed data were created in Step 2A.
- Step 2B part 1 split functions into one file per function (005-009) so each can be pasted and run separately from a phone, per the task requirement.
- `calculate_booking_price` and `halls_available_on` are callable by anon and authenticated (public reads + live total); the write functions (create/approve/reject) are revoked from public and anon and granted to authenticated only.
- All five functions are SECURITY DEFINER with a fixed empty search_path, matching the Step 2A helper-function convention; the write functions bypass RLS by design so customers can create requests and admins can book slots that direct policies forbid.
- `halls_with_min_price` uses security_invoker = true so RLS on halls and packages still applies; it includes pending halls too (select is filtered by RLS at read time), and min_price_per_person is null when a hall has no fixed package.
- `halls_available_on` is written as a single set-returning query with `distinct` so a hall with two free slots is returned once when no slot is specified.
- The manual test script (supabase/tests/step2b_tests.sql) uses named parameters (`:H1`, `:REQ1`, etc.) that the seed data (part 2) must define, and relies on the SQL Editor "Run as" to switch users; it is wrapped in begin/rollback so it does not pollute the database.
- `npm install` failed in this environment because the package firewall blocked dependency downloads (ENOTFOUND for package-firewall.replit.internal), so `npm run build` could not run. The TypeScript additions to src/types/database.ts were reviewed by eye instead and follow the existing type conventions.

## Security self-review
- Checked RLS is enabled on all eight application tables and anonymous users have no access to profiles, hall-private data, booking requests, or the availability base table.
- Checked customers can read only their own profile and requests; hall administrators can read only their own hall, private row, and hall requests; superadmin policies cover all records.
- Checked profile triggers reject self role, hall-link, email, ID, and creation-time changes; only `full_name` remains user-editable. Hall administrators cannot change hall status or featured state.
- Checked hall administrators can write only blocked availability, package/menu links require both records to belong to their hall, and public availability exposes only four fields for approved halls.
- Checked storage writes require the administrator's own hall ID as the first path segment; superadmin access is separate.
- Fixed during review: removed an unnecessary one-admin-per-hall restriction, required every hall-admin profile to have a hall, explicitly restored trusted service-role grants, and added a generated UUID to the package/menu join.
- Validation: all four migrations applied in order to disposable PostgreSQL 16 with minimal Supabase Auth/Storage stubs; role-based RLS, trigger, storage, and privilege assertions passed.

### Step 2B part 1 SQL review (by eye, not executed)
PostgreSQL cannot run here and `npm run build` was blocked by the package firewall, so the SQL was reviewed manually against real Supabase behavior. Checked:
- Ownership: every `create or replace function` and the view target only `public.*` tables and the `public.booking_slot` enum defined in 001; no `ALTER`, `GRANT`, or `CREATE TRIGGER` on `storage.*` or `auth.*` (which the SQL Editor does not own).
- Idempotency: 005-008 use `create or replace function`; 009 uses `drop view if exists ... cascade` before `create view`; all `revoke`/`grant` are repeatable.
- Role names: only `public`, `anon`, `authenticated`, and `service_role` are referenced; write functions are revoked from `public, anon` and granted to `authenticated, service_role`; public-read functions (`calculate_booking_price`, `halls_available_on`) and the view are granted to `anon, authenticated`.
- SECURITY DEFINER + fixed `search_path = ''` on all five functions, matching the Step 2A helpers; the write functions intentionally bypass RLS so a customer can insert a request and an admin can insert a booked availability row that direct policies forbid.
- `calculate_booking_price`: hall must be approved, package must belong to the hall, guest_count >= min_guests; fixed = price x guests, custom = (base + sum item prices) x guests with at least one active same-hall item; returns jsonb with price_per_person, total_price, and items snapshot.
- `create_booking_request`: requires auth.uid(); future date; slot key exists in hall slots JSON via `?` operator; guest_count within capacity; phone non-empty; slot not booked/blocked; duplicate pending request and 10-per-day limits enforced; price and snapshots computed by calling `calculate_booking_price` (never from the caller); inserts and returns the new row.
- `approve_booking_request`: permission check via `is_hall_admin_of`/`is_superadmin`; `for update` lock; only `new` requests; double-checks the slot is free before inserting a `booked` availability row (satisfies the booked/check constraint) and setting status `approved`; on a taken slot raises and changes nothing.
- `reject_booking_request`: same permission check; works for `new` and `approved`; deletes the booked availability row when the request was approved (freeing the slot); sets status `rejected`.
- `halls_available_on`: single set-returning query with `distinct` over `jsonb_object_keys(h.slots)`, filtered by approved status, optional slot, and no booked/blocked availability; returns `setof uuid`.
- `halls_with_min_price`: `security_invoker = true`, correlated `min(price_per_person)` over fixed-level packages; select granted to anon/authenticated.
- Syntax: verified `select ... into` with multiple aggregates, `return query`, `cross join lateral jsonb_object_keys(...)`, `?` JSONB operator, `::public.booking_slot` casts, `raise exception ... using errcode`, and `numeric(12,2)`/`numeric(14,2)` casts from jsonb text are all valid PostgreSQL 15+ syntax used by Supabase.
- Fixed during review: rewrote 008 from a loop with `return query` to a single `distinct` query so a hall with two free slots is returned once when no slot is specified.
- Not yet done: the functions have not been applied to a live Supabase project and the manual test script has not been run; both depend on the seed data from Step 2B part 2.

## Known issues
- Supabase environment variables are not configured locally; the client remains `null` until both are set.
- `npm install` failed in the Step 2B part 1 session because the package firewall (package-firewall.replit.internal) was unreachable (ENOTFOUND), so TypeScript did not install and `npm run build` could not run. The TypeScript additions to src/types/database.ts were reviewed by eye against the existing conventions instead. Re-run `npm install` then `npm run build` once the firewall is reachable.
- Migrations 005-009 and the manual test script have not been applied to a live Supabase project; they depend on the seed data from Step 2B part 2. Supabase-specific hosted behavior remains to be confirmed there.
