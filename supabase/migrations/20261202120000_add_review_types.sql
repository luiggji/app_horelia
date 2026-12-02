-- Spec 007 (favorites and reviews), migration M1: the types of the reviews
-- (data-model.md, "Tipos novos") and the two new kinds of notice. A new
-- value of an enum cannot be used in the transaction that adds it, and each
-- migration runs in one transaction, so the two kinds come alone here and
-- are first used by M7 (research R13). FR-015, FR-032, FR-033, FR-036.

-- The situation of a review. A suspended salon is not one of them: the
-- public reads show only reviews of approved salons (FR-014).
create type public.review_status as enum ('published', 'replaced', 'cancelled_no_show', 'taken_down');

-- The highlights, in the order of CLI-44 and of ReviewPraise in the app:
-- "Atendimento", "Pontualidade", "Resultado", "Ambiente", "Preço justo".
create type public.review_highlight as enum ('service', 'punctuality', 'result', 'ambience', 'fair_price');

-- Why the salon asks the platform to look at a review (US-076), and the
-- reason of the entry the system opens when the salon marks "faltou" after
-- the review was published (no_show_after_review: decision of the owner,
-- 02/12/2026, finding 7, option A; never chosen by a salon).
create type public.review_report_reason as enum (
  'offensive', 'personal_data', 'advertising', 'inappropriate_photo', 'wrong_place', 'other', 'no_show_after_review'
);

create type public.review_report_status as enum ('open', 'upheld', 'dismissed');

-- "Como foi?" to the client and "Resposta do salão" to the author.
alter type public.notification_kind add value 'review_invitation';
alter type public.notification_kind add value 'review_replied';
