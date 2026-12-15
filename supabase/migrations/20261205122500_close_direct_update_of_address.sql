-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), note R-N6 of the recheck of the security review: after R-N2
-- (20261205122100), the owner could still write the address, the kind and
-- the WhatsApp of the salon straight through the Data API, around
-- save_establishment_registration and its record
-- establishment.registration_updated. The validation of spec 001
-- (establishments_validate) and the history of the trigger still held, and
-- none of it is secret, but the screen "Dados do salão" is now the only way.
-- The UPDATE of these columns leaves authenticated; the function (security
-- definer) keeps writing them, and the import of the admin goes through
-- admin_import_catalog (security definer), so it does not change.
--
-- Nothing writes these columns straight (checked on 15/12/2026 in apps/,
-- packages/, tools/catalog_import and supabase/functions): Negócios writes
-- only the columns of the identity (spec 009) and saves the registration
-- through the function, the tool of the admin only reads establishments,
-- and no function writes it. The other columns of the GRANT of spec 001
-- (the identity) stay.
-- FR-055, FR-057 of 010; note R-N6.

revoke update (
  street, street_number, district, city, state, postal_code, address_complement, kind, whatsapp_e164
) on public.establishments from authenticated;
