-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M1: the types (data-model.md, "Tipos (M1)"). A new
-- value of an enum cannot be used in the transaction that adds it, and each
-- migration runs in one transaction, so the values come alone here and are
-- first used by M2 and M7. FR-003, FR-024, FR-026.

-- An appointment the salon booked (Negócios), next to 'app' (the client).
alter type public.appointment_source add value 'establishment';

-- "Horário marcado pelo salão", "Seu horário mudou" and "Juntar o seu
-- histórico" (contracts/avisos.md), to the client with an account.
alter type public.notification_kind add value 'appointment_booked_by_establishment';
alter type public.notification_kind add value 'appointment_rescheduled_by_establishment';
alter type public.notification_kind add value 'client_merge_request';

-- The request of a salon to join a record without an account to the record
-- of an account (US-086). "Expired" is never stored: a pending request past
-- its expires_at (private.merge_request_state, M8).
create type public.client_merge_status as enum ('pending', 'accepted', 'declined', 'cancelled');
