# testdata

`claim_notification_deliveries.salon_notices.json` is written by hand from
`specs/008-negocios-agendar-e-clientes/contracts/avisos.md` (the push items of the three notices of
spec 008). When the database of spec 008 generates its example answers
(`supabase/tests/fixtures/generate.sh`, T046), the contract test in `../handler_test.ts` reads the
generated file instead and this one goes away.

## Payloads of the e-mails of spec 010 (T051)

Written here until the database of spec 010 exists (frente A, M1 to M8); T054 replaces them with the
example answers of `supabase/tests/fixtures/rpc`. Dates are UTC instants unless named `*_on` (a
local date, `YYYY-MM-DD`, already in the time zone of the salon); `timezone` of the item is the time
zone of the salon.

| Kind                          | Audience                                                          | Payload fields                                                                                                                                                             |
| ----------------------------- | ----------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `invitation_sent`             | `invitee` (`to` = the e-mail of the invitation, read at delivery) | `invitation_id`, `establishment_name`, `invited_by_name` (null when `issued_by_platform`), `issued_by_platform`, `role` (`owner`, `manager`, `professional`), `expires_at` |
| `establishment_submitted`     | `platform` (`to` ignored: `HORELIA_OPS_EMAIL`)                    | `establishment_id`, `establishment_name`                                                                                                                                   |
| `establishment_approved`      | `establishment` (the owner)                                       | `establishment_name`, `trial_ends_on`                                                                                                                                      |
| `establishment_returned`      | `establishment` (the owner)                                       | `establishment_name`, `return_reason` (what Horélia wrote; never `reason`)                                                                                                 |
| `trial_ending`, `trial_ended` | `platform`                                                        | `establishment_id`, `establishment_name`, `trial_ends_on`                                                                                                                  |
| `second_factor_reset`         | the person (any audience but `client` gets the link to the panel) | none                                                                                                                                                                       |

Outcomes: `platform` without `HORELIA_OPS_EMAIL` ends `skipped` with `not_configured`;
`invitation_sent` without `NEGOCIOS_WEB_URL` (or with an invalid `invitation_id`) ends `skipped`
with `no_link` and nothing is sent.

## The web push item of spec 010 (T052)

Also written by hand until the database of spec 010 exists. A `web_push` item of
`claim_notification_deliveries` carries, like the push item of spec 006 carries `devices` and
`push`:

- `web_push_targets`: the rows of `private.web_push_targets`, each
  `{subscription_id, endpoint, p256dh, auth}` (the keys as the browser gives them, base64url);
- `web_push_data`: `private.web_push_data`,
  `{kind, establishment_id, appointment_id, starts_at,
  time_zone, service_name}`; anything else is
  dropped before the message is built.

Each subscription gets `finish_web_push_target(p_subscription_id, p_result)` with `p_result` =
`sent`, `gone` (404 or 410: delete it) or `failed`. Codes of the delivery: retried `web_push_429`,
`web_push_5xx`, `web_push_network`; final `web_push_gone`, `web_push_4xx`,
`web_push_invalid_target`, `web_push_key_invalid`; skipped `not_configured` (no
`WEB_PUSH_VAPID_PRIVATE_KEY` or `WEB_PUSH_SUBJECT`), `no_target`, `expired` (start already past).
