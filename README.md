# Toý Mekany

A mobile-first wedding hall finder for Turkmenistan. The project is built with React, Vite, TypeScript, Tailwind CSS, React Router, i18next, and Supabase.

## Run locally

```bash
npm install
cp .env.example .env.local
npm run dev
```

Open the local URL printed by Vite. The app defaults to Turkmen; use the language selector to switch between Turkmen, English, and Russian.

## Supabase configuration

Add your Supabase project URL and public anon key to `.env.local`:

```env
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-supabase-anon-key
```

The client in `src/lib/supabase.ts` remains `null` until both values are present. Never commit `.env.local` or service-role keys.

## Build

```bash
npm run build
```

The pages are starter placeholders. No database tables or migrations are included yet.
