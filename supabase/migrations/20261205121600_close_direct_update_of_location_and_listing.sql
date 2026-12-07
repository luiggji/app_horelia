-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), security review F94, B5: the old GRANT of UPDATE by columns on
-- establishments (spec 001 and 004) let the owner write the point on the
-- map and "appear in the search" straight through the Data API, around the
-- functions of spec 010: set_establishment_listed (establishment_not_approved
-- and its history) and the choice P1-A, by which Horélia puts the point
-- during the review (admin_set_establishment_location). No app writes these
-- columns straight (checked in apps/ and packages/ on 07/12/2026: Negócios
-- writes only the columns of the identity). The other columns of the GRANT
-- stay.
-- FR-058; plan of spec 010, choice P1-A.

revoke update (latitude, longitude, listed) on public.establishments from authenticated;
