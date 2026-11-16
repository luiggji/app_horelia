-- Extensions the MVP relies on (docs/architecture/ARCHITECTURE.md; ADR-0021).
-- Regular extensions live in the `extensions` schema, as Supabase recommends,
-- so their functions stay out of the API-exposed `public` schema.

-- Exclusion constraints mixing equality and ranges: no overlapping agenda
-- blocks for the same professional (ADR-0006).
create extension if not exists btree_gist with schema extensions;

-- Distance between the client and the establishments (Descobrir, map).
create extension if not exists postgis with schema extensions;

-- Search: similar spelling and accent-insensitive matching.
create extension if not exists pg_trgm with schema extensions;
create extension if not exists unaccent with schema extensions;

-- Scheduled jobs (reminders, expiring holds). Supabase installs it in
-- pg_catalog; the jobs live in the `cron` schema.
create extension if not exists pg_cron with schema pg_catalog;

-- Message queues for notifications and webhooks (Supabase Queues).
create extension if not exists pgmq;
