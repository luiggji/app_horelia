-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M1: the types and values (data-model.md, "Tipos e valores
-- novos (migration 1)"). A new value of an enum cannot be used in the
-- transaction that adds it, and each migration runs in one transaction, so
-- the values come alone here and are first used by M2 and later.
-- FR-004, FR-006, FR-011, FR-012, FR-026, FR-032, FR-043.

-- The e-mails of spec 010 (contracts of the function dispatch-notifications,
-- testdata/README.md of spec 010): the invitation, the review of the salon by
-- Horélia, the trial and the reset of the second factor.
alter type public.notification_kind add value 'invitation_sent';
alter type public.notification_kind add value 'establishment_submitted';
alter type public.notification_kind add value 'establishment_approved';
alter type public.notification_kind add value 'establishment_returned';
alter type public.notification_kind add value 'trial_ending';
alter type public.notification_kind add value 'trial_ended';
alter type public.notification_kind add value 'second_factor_reset';

-- Who receives, next to the client and the salon: `invitee`, a person
-- written to directly (the e-mail of an invitation, read at delivery, or the
-- account of the reset of her second factor), and `platform`, the inbox of
-- Horélia (HORELIA_OPS_EMAIL, which only the function knows).
alter type public.notification_audience add value 'invitee';
alter type public.notification_audience add value 'platform';

-- The notices in the browser of the panel (US-107, ADR-0040).
alter type public.delivery_channel add value 'web_push';

-- The switch of the channel lives in private.notification_channels; its row
-- is born off in M8.
alter table private.notification_channels drop constraint notification_channels_channel;
alter table private.notification_channels add constraint notification_channels_channel
  check (channel in ('in_app', 'email', 'whatsapp', 'push', 'web_push'));

-- The terms of the establishment (FR-006, research R13) are a third kind of
-- legal document, next to the terms and the privacy of the account (spec
-- 003), with the summary of what changed shown before the new acceptance.
alter table private.legal_document_versions drop constraint legal_document_versions_kind;
alter table private.legal_document_versions add constraint legal_document_versions_kind
  check (kind in ('terms', 'privacy', 'establishment_terms'));
alter table private.legal_document_versions add column change_summary text;
alter table private.legal_document_versions add constraint legal_document_versions_change_summary_length
  check (change_summary is null or char_length(change_summary) between 1 and 600);

-- The actions of public.audit_log are free text (spec 001). The ones spec
-- 010 writes, for the record (data-model.md): invitation.resent,
-- invitation.email_sent, invitation.email_erased, establishment.submitted,
-- establishment.listed_changed, establishment.registration_updated,
-- establishment_terms.accepted, second_factor.enrolled,
-- second_factor.recovery_used, second_factor.reset,
-- session.signed_out_everywhere, subscription.trial_started,
-- subscription.trial_extended, subscription.activated.
comment on column public.audit_log.action is
  'What happened, as <table>.<verb>. Spec 010 adds invitation.resent, invitation.email_sent, '
  'invitation.email_erased, establishment.submitted, establishment.listed_changed, '
  'establishment.registration_updated, establishment_terms.accepted, second_factor.enrolled, '
  'second_factor.recovery_used, second_factor.reset, session.signed_out_everywhere, '
  'subscription.trial_started, subscription.trial_extended and subscription.activated.';
