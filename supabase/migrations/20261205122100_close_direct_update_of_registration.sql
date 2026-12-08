-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), note R-N2 of the recheck of the security review: the owner could
-- still write the address on the web, the name and the time zone of the
-- salon, and the four columns of its private data, straight through the
-- Data API, around save_establishment_registration. The validation of spec
-- 001 and the masked history still held, but the refusal slug_unavailable
-- and the record establishment.registration_updated were lost. The UPDATE
-- of these columns leaves authenticated; the function (security definer)
-- keeps writing them.
--
-- Nothing writes these columns straight (checked on 08/12/2026 in apps/,
-- packages/, tools/catalog_import and supabase/functions): Negócios writes
-- only the columns of the identity (spec 009), the tool of the admin only
-- reads, and the registration goes through the function. The other columns
-- of the GRANT of spec 001 stay: the note names only these.
-- contact_phone_e164 is not in the function: with this, the owner has no
-- way to change it, as no screen did.
-- FR-055, FR-057 of 010; note R-N2.

revoke update (slug, name, timezone) on public.establishments from authenticated;
revoke update (document_type, document_number, contact_email, contact_phone_e164)
  on public.establishments_private from authenticated;
