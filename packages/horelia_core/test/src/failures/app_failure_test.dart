import 'package:horelia_core/horelia_core.dart';
import 'package:test/test.dart';

void main() {
  group('AppFailure', () {
    test('failures without fields are equal when they have the same type', () {
      expect(const NetworkFailure(), const NetworkFailure());
      expect(const NetworkFailure().hashCode, const NetworkFailure().hashCode);
      expect(const NetworkFailure(), isNot(const NotFoundFailure()));
    });

    test('cause and stack trace are not part of equality', () {
      final withCause = NetworkFailure(
        cause: Exception('timeout'),
        stackTrace: StackTrace.current,
      );

      expect(withCause, const NetworkFailure());
      expect(withCause.cause, isA<Exception>());
      expect(withCause.stackTrace, isNotNull);
    });

    test('conflict failures compare their code', () {
      expect(
        const ConflictFailure(code: 'slot_unavailable'),
        const ConflictFailure(code: 'slot_unavailable'),
      );
      expect(
        const ConflictFailure(code: 'slot_unavailable').hashCode,
        const ConflictFailure(code: 'slot_unavailable').hashCode,
      );
      expect(
        const ConflictFailure(code: 'slot_unavailable'),
        isNot(const ConflictFailure()),
      );
    });

    test('conflict failures compare their detail', () {
      expect(
        const ConflictFailure(code: 'vetoed_term', detail: 'name'),
        const ConflictFailure(code: 'vetoed_term', detail: 'name'),
      );
      expect(
        const ConflictFailure(code: 'vetoed_term', detail: 'name').hashCode,
        const ConflictFailure(code: 'vetoed_term', detail: 'name').hashCode,
      );
      expect(
        const ConflictFailure(code: 'vetoed_term', detail: 'name'),
        isNot(const ConflictFailure(code: 'vetoed_term')),
      );
    });

    test('the refusals of spec 009 are known codes', () {
      expect(ConflictCodes.invalidChange, 'invalid_change');
      expect(ConflictCodes.staffMemberInactive, 'staff_member_inactive');
      expect(ConflictCodes.staffMemberActive, 'staff_member_active');
      expect(ConflictCodes.salonEditedSinceImport, 'salon_edited_since_import');
      expect(ConflictCodes.serviceNameTaken, 'service_name_taken');
      expect(ConflictCodes.vetoedTerm, 'vetoed_term');
      expect(
        ConflictCodes.workScheduleOutsideBusinessHours,
        'work_schedule_outside_business_hours',
      );
    });

    test('the refusals of the identity and photos are known codes', () {
      const codes = {
        ConflictCodes.photoLimitReached: 'photo_limit_reached',
        ConflictCodes.photoAuthorizationRequired:
            'photo_authorization_required',
        ConflictCodes.invalidMediaPath: 'invalid_media_path',
        ConflictCodes.portfolioServiceRequired: 'portfolio_service_required',
        ConflictCodes.portfolioServiceNotDone: 'portfolio_service_not_done',
        ConflictCodes.titleRequired: 'title_required',
        ConflictCodes.invalidAccentColor: 'invalid_accent_color',
        ConflictCodes.invalidTagline: 'invalid_tagline',
        ConflictCodes.invalidDescription: 'invalid_description',
        ConflictCodes.invalidInstagram: 'invalid_instagram',
        ConflictCodes.invalidInitials: 'invalid_initials',
      };
      codes.forEach(expect);
    });

    test('the refusals of spec 008 are known codes', () {
      const codes = {
        ConflictCodes.outsideHours: 'outside_hours',
        ConflictCodes.startInPast: 'start_in_past',
        ConflictCodes.invalidLocalTime: 'invalid_local_time',
        ConflictCodes.professionalRequired: 'professional_required',
        ConflictCodes.clientOverlap: 'client_overlap',
        ConflictCodes.clientUnavailable: 'client_unavailable',
        ConflictCodes.phoneInUse: 'phone_in_use',
        ConflictCodes.invalidClientName: 'invalid_client_name',
        ConflictCodes.invalidPhone: 'invalid_phone',
        ConflictCodes.noteTooLong: 'note_too_long',
        ConflictCodes.noteChanged: 'note_changed',
        ConflictCodes.clientHasAccount: 'client_has_account',
        ConflictCodes.mergeNotSuggested: 'merge_not_suggested',
        ConflictCodes.mergeRequestOpen: 'merge_request_open',
        ConflictCodes.mergeRequestTooSoon: 'merge_request_too_soon',
        ConflictCodes.mergeRequestExpired: 'merge_request_expired',
        ConflictCodes.mergeRequestAnswered: 'merge_request_answered',
      };
      codes.forEach(expect);
    });

    test('the refusals of spec 010 are known codes', () {
      const codes = {
        ConflictCodes.sessionEnded: 'session_ended',
        ConflictCodes.clientOutdated: 'client_outdated',
        ConflictCodes.secondStepRequired: 'second_step_required',
        ConflictCodes.secondStepLocked: 'second_step_locked',
        ConflictCodes.secondStepInvalid: 'second_step_invalid',
        ConflictCodes.alreadyInvited: 'already_invited',
        ConflictCodes.establishmentSuspended: 'establishment_suspended',
        ConflictCodes.establishmentNotApproved: 'establishment_not_approved',
        ConflictCodes.termsVersionOutdated: 'terms_version_outdated',
        ConflictCodes.submitIsOwnerOnly: 'submit_is_owner_only',
        ConflictCodes.invalidMonth: 'invalid_month',
      };
      codes.forEach(expect);
    });

    test('the refusals of spec 005 that spec 008 reuses are known codes', () {
      const codes = {
        ConflictCodes.agendaConflict: 'agenda_conflict',
        ConflictCodes.slotUnavailable: 'slot_unavailable',
        ConflictCodes.invalidPeriod: 'invalid_period',
        ConflictCodes.establishmentUnavailable: 'establishment_unavailable',
        ConflictCodes.serviceUnavailable: 'service_unavailable',
        ConflictCodes.invalidServiceChoice: 'invalid_service_choice',
        ConflictCodes.professionalUnavailable: 'professional_unavailable',
        ConflictCodes.invalidAppointmentStatus: 'invalid_appointment_status',
        ConflictCodes.invalidRequest: 'invalid_request',
        ConflictCodes.reasonTooLong: 'reason_too_long',
      };
      codes.forEach(expect);
    });

    test('validation failures compare field and reason', () {
      const failure = ValidationFailure(
        field: 'phone',
        reason: ValidationReason.notMobile,
      );

      expect(
        failure,
        const ValidationFailure(
          field: 'phone',
          reason: ValidationReason.notMobile,
        ),
      );
      expect(
        failure.hashCode,
        const ValidationFailure(
          field: 'phone',
          reason: ValidationReason.notMobile,
        ).hashCode,
      );
      expect(
        failure,
        isNot(
          const ValidationFailure(
            field: 'email',
            reason: ValidationReason.notMobile,
          ),
        ),
      );
      expect(
        failure,
        isNot(
          const ValidationFailure(
            field: 'phone',
            reason: ValidationReason.required,
          ),
        ),
      );
    });

    test('conflict codes name the known conflicts', () {
      expect(ConflictCodes.slotUnavailable, 'slot_unavailable');
      expect(ConflictCodes.alreadyExists, 'already_exists');
      expect(ConflictCodes.missingReference, 'missing_reference');
      expect(ConflictCodes.rateLimited, 'rate_limited');
      expect(ConflictCodes.accountDeleted, 'account_deleted');
      expect(ConflictCodes.waitlistLimitReached, 'waitlist_limit_reached');
      expect(ConflictCodes.invalidPeriod, 'invalid_period');
      expect(
        ConflictCodes.reauthenticationRequired,
        'reauthentication_required',
      );
      expect(ConflictCodes.soleOwner, 'sole_owner');
      expect(ConflictCodes.providerUnavailable, 'provider_unavailable');
      expect(ConflictCodes.invalidPushToken, 'invalid_push_token');
      expect(ConflictCodes.invalidPushFlavor, 'invalid_push_flavor');
      expect(ConflictCodes.invalidPreferenceKey, 'invalid_preference_key');
      expect(ConflictCodes.invalidPreferenceValue, 'invalid_preference_value');
      expect(ConflictCodes.locationRequired, 'location_required');
      expect(ConflictCodes.invalidFilter, 'invalid_filter');
      expect(ValidationReason.invalidCode.name, 'invalidCode');
    });

    test('agenda conflict codes match the database refusals', () {
      expect(
        ConflictCodes.establishmentUnavailable,
        'establishment_unavailable',
      );
      expect(ConflictCodes.bookingLimitReached, 'booking_limit_reached');
      expect(ConflictCodes.clientOverlap, 'client_overlap');
      expect(ConflictCodes.serviceUnavailable, 'service_unavailable');
      expect(ConflictCodes.professionalUnavailable, 'professional_unavailable');
      expect(ConflictCodes.noPreferenceDisabled, 'no_preference_disabled');
      expect(ConflictCodes.noteTooLong, 'note_too_long');
      expect(ConflictCodes.waitlistDateInvalid, 'waitlist_date_invalid');
      expect(ConflictCodes.agendaConflict, 'agenda_conflict');
      expect(ConflictCodes.profileIncomplete, 'profile_incomplete');
    });

    test('favorite and review codes match the database refusals', () {
      expect(ConflictCodes.favoritesLimitReached, 'favorites_limit_reached');
      expect(ConflictCodes.reviewNotAllowed, 'review_not_allowed');
      expect(ConflictCodes.reviewWindowClosed, 'review_window_closed');
      expect(ConflictCodes.reviewAlreadyExists, 'review_already_exists');
      expect(
        ConflictCodes.photoAuthorizationRequired,
        'photo_authorization_required',
      );
      expect(ConflictCodes.reviewPhotoInvalid, 'review_photo_invalid');
      expect(ConflictCodes.reviewNotPublished, 'review_not_published');
      expect(ConflictCodes.reviewReportOpen, 'review_report_open');
    });

    test('server failures compare their code', () {
      expect(
        const ServerFailure(code: '500'),
        const ServerFailure(code: '500'),
      );
      expect(
        const ServerFailure(code: '500').hashCode,
        const ServerFailure(code: '500').hashCode,
      );
      expect(const ServerFailure(code: '500'), isNot(const ServerFailure()));
    });

    test('toString names the failure and never the typed value', () {
      expect(const NetworkFailure().toString(), 'NetworkFailure');
      expect(
        const UnauthenticatedFailure().toString(),
        'UnauthenticatedFailure',
      );
      expect(const PermissionFailure().toString(), 'PermissionFailure');
      expect(const NotFoundFailure().toString(), 'NotFoundFailure');
      expect(
        const ConflictFailure(code: 'slot_unavailable').toString(),
        'ConflictFailure(slot_unavailable)',
      );
      expect(
        const ValidationFailure(
          field: 'email',
          reason: ValidationReason.invalidFormat,
        ).toString(),
        'ValidationFailure(email: invalidFormat)',
      );
      expect(
        const ServerFailure(code: '23505').toString(),
        'ServerFailure(23505)',
      );
      expect(const UnexpectedFailure().toString(), 'UnexpectedFailure');
    });
  });
}
