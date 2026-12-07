# testdata

`claim_notification_deliveries.salon_notices.json` is the answer of the claim for the three notices
of spec 008 (booked and rescheduled by the salon, the merge request), written by the database of the
local stack: `capture_salon_notices.sh` runs `capture_salon_notices.psql` (one transaction, rolled
back) and keeps the items in the order booked, rescheduled, merge request. The contract test in
`../handler_test.ts` reads it.

It lives here because `supabase/tests/fixtures/generate.psql` does not write these answers yet; when
it does, the test reads the generated file and these three files go away.
