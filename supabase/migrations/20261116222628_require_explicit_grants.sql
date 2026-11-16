-- Nothing created by `postgres` in `public` is reachable through the Data API
-- until a migration grants it on purpose (CLAUDE.md, section 7, rule 2;
-- ADR-0021). This makes the local stack, the CI and the cloud project behave
-- the same, whatever the project's "expose new tables" setting says.

-- Tables, views and sequences: no automatic access for the API roles.
alter default privileges for role postgres in schema public
  revoke all on tables from anon, authenticated, service_role;
alter default privileges for role postgres in schema public
  revoke all on sequences from anon, authenticated, service_role;

-- Functions: no automatic EXECUTE for the API roles in `public`...
alter default privileges for role postgres in schema public
  revoke execute on functions from anon, authenticated, service_role;

-- ...nor for PUBLIC, which Postgres grants on every new function by default.
-- PUBLIC's default can only be revoked globally, not per schema.
alter default privileges for role postgres
  revoke execute on functions from public;
