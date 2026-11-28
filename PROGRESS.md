# Progress
- [x] Step 0: repo, spec, handoff files
- [x] Step 1: project skeleton, routing, i18n (tk/en/ru)
- [x] Step 2A: database schema and security (RLS, storage)
- [ ] Step 2B: database functions and seed data
- [ ] Step 3: halls list and hall detail
- [ ] Step 4: menu, packages, custom builder, price
- [ ] Step 5: auth and booking requests
- [ ] Step 6: slot availability calendar
- [ ] Step 7: hall admin panel
- [ ] Step 8: superadmin panel and invite function
- [ ] Step 9: security review, mobile and language polish
- [ ] Step 10: deployment

## Session status
- Done: Step 1 app foundation; Step 2A schema, signup/privilege triggers, RLS, storage, docs, and database types.
- In progress: none.
- Next step: Step 2B, booking functions and seed data.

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

## Security self-review
- Checked RLS is enabled on all eight application tables and anonymous users have no access to profiles, hall-private data, booking requests, or the availability base table.
- Checked customers can read only their own profile and requests; hall administrators can read only their own hall, private row, and hall requests; superadmin policies cover all records.
- Checked profile triggers reject self role, hall-link, email, ID, and creation-time changes; only `full_name` remains user-editable. Hall administrators cannot change hall status or featured state.
- Checked hall administrators can write only blocked availability, package/menu links require both records to belong to their hall, and public availability exposes only four fields for approved halls.
- Checked storage writes require the administrator's own hall ID as the first path segment; superadmin access is separate.
- Fixed during review: removed an unnecessary one-admin-per-hall restriction, required every hall-admin profile to have a hall, explicitly restored trusted service-role grants, and added a generated UUID to the package/menu join.
- Validation: all four migrations applied in order to disposable PostgreSQL 16 with minimal Supabase Auth/Storage stubs; role-based RLS, trigger, storage, and privilege assertions passed.

## Known issues
- Supabase environment variables are not configured locally; the client remains `null` until both are set.
- npm 11 warned that esbuild's install script is not allow-listed in the verification environment; install and production build both succeeded.
- Migrations have not been applied to a live Supabase project; Supabase-specific hosted behavior remains to be confirmed there.
