# Kane's Cellar

A personal wine cellar app for iPhone: racks, drinking windows, a vintage calendar and bottle photos.

- Runs as a home-screen web app (open the site in Safari, then Share > Add to Home Screen).
- Data and photos live in Supabase, private to the owner's sign-in (row-level security; see `schema.sql`).
- `config.js` holds the public Supabase URL and anon key. These are meant to be public.
