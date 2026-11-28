# Rules for any AI working on this repo
1. At the start of every session, read PROJECT_SPEC.md and PROGRESS.md. Do only the step the user asks for.
2. Make small commits with clear messages.
3. At the end of every session, update PROGRESS.md: what is done, what is in progress, next step, known issues, decisions made.
4. Never commit secrets. Use .env.local (git-ignored) and keep .env.example up to date.
5. All database changes go in supabase/migrations as numbered SQL files. Security is enforced in the database (RLS and functions), never only in the UI.
6. Do not change the stack or the data model without recording the decision in PROGRESS.md.
7. All user-facing text lives in i18n files (tk, en, ru). Mobile-first design.
