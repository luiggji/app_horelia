# testdata

`claim_notification_deliveries.salon_notices.json` is the answer of the claim for the three notices
of spec 008 (booked and rescheduled by the salon, the merge request), written by the database of the
local stack: `capture_salon_notices.sh` runs `capture_salon_notices.psql` (one transaction, rolled
back) and keeps the items in the order booked, rescheduled, merge request. The contract test in
`../handler_test.ts` reads it.

It lives here because `supabase/tests/fixtures/generate.psql` does not write these answers yet; when
it does, the test reads the generated file and these three files go away.

## Payloads of the e-mails of spec 010 (T051)

Written here until the database of spec 010 exists (frente A, M1 to M8); T054 replaces them with
the example answers of `supabase/tests/fixtures/rpc`. Dates are UTC instants unless named `*_on`
(a local date, `YYYY-MM-DD`, already in the time zone of the salon); `timezone` of the item is
the time zone of the salon.

| Kind | Audience | Payload fields |
|---|---|---|
| `invitation_sent` | `invitee` (`to` = the e-mail of the invitation, read at delivery) | `invitation_id`, `establishment_name`, `invited_by_name` (null when `issued_by_platform`), `issued_by_platform`, `role` (`owner`, `manager`, `professional`), `expires_at` |
| `establishment_submitted` | `platform` (`to` ignored: `HORELIA_OPS_EMAIL`) | `establishment_id`, `establishment_name` |
| `establishment_approved` | `establishment` (the owner) | `establishment_name`, `trial_ends_on` |
| `establishment_returned` | `establishment` (the owner) | `establishment_name`, `return_reason` (what Horélia wrote; never `reason`) |
| `trial_ending`, `trial_ended` | `platform` | `establishment_id`, `establishment_name`, `trial_ends_on` |
| `second_factor_reset` | the person (any audience but `client` gets the link to the panel) | none |

Outcomes: `platform` without `HORELIA_OPS_EMAIL` ends `skipped` with `not_configured`;
`invitation_sent` without `NEGOCIOS_WEB_URL` (or with an invalid `invitation_id`) ends `skipped`
with `no_link` and nothing is sent.
