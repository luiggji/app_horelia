# testdata

`claim_notification_deliveries.salon_notices.json` is written by hand from
`specs/008-negocios-agendar-e-clientes/contracts/avisos.md` (the push items of the three notices of
spec 008). When the database of spec 008 generates its example answers
(`supabase/tests/fixtures/generate.sh`, T046), the contract test in `../handler_test.ts` reads the
generated file instead and this one goes away.
