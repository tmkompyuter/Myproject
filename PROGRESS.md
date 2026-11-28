# Progress
- [x] Step 0: repo, spec, handoff files
- [x] Step 1: project skeleton, routing, i18n (tk/en/ru)
- [ ] Step 2: database schema, RLS, seed data
- [ ] Step 3: halls list and hall detail
- [ ] Step 4: menu, packages, custom builder, price
- [ ] Step 5: auth and booking requests
- [ ] Step 6: slot availability calendar
- [ ] Step 7: hall admin panel
- [ ] Step 8: superadmin panel and invite function
- [ ] Step 9: security review, mobile and language polish
- [ ] Step 10: deployment

## Session status
- Done: Step 1 routes, responsive layout, tk/en/ru translations, Supabase client scaffold, README, and environment example.
- In progress: none.
- Next step: Step 2, database schema, RLS, and seed data.

## Decisions
- Use Tailwind CSS 4 through its Vite plugin; keep page content as localized placeholders until its planned steps.
- Use `/requests` for the customer request page.
- Default to Turkmen and persist the selected language in browser storage.
- Use patched i18next and React Router releases after npm audit identified production advisories.
- Keep the Supabase client inactive until both public environment variables are configured.
- No database tables or migrations were created in Step 1.

## Known issues
- Supabase environment variables are not configured locally; the client remains `null` until both are set.
- npm 11 warned that esbuild's install script is not allow-listed in the verification environment; install and production build both succeeded.
