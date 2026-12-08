import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';

/// Reads and writes `get_establishment_registration` and
/// `save_establishment_registration` (spec 010, migration M3,
/// `private.registration_json`): one flat object. The management gets the
/// name, the address and the WhatsApp; the owner also `kind`, `slug`,
/// `timezone`, `latitude`, `longitude`, `status`, `listed`,
/// `document_type`, `document_number`, `contact_email` and
/// `missing_requirements`, and only she writes.
abstract final class RegistrationMapper {
  static SalonRegistration fromJson(Object? json) {
    final public = _map(json);
    final name = _text(public['name']);
    if (name == null) throw const FormatException('registration');
    // The whole shape is the owner's: she edits and sees the private part.
    final owner = public.containsKey('status');
    return SalonRegistration(
      name: name,
      kind: kindOf(public['kind']),
      slug: _text(public['slug']),
      timezone: _text(public['timezone']),
      whatsapp: _text(public['whatsapp_e164']),
      address: SalonAddress(
        postalCode: _text(public['postal_code']),
        street: _text(public['street']),
        number: _text(public['street_number']),
        complement: _text(public['address_complement']),
        district: _text(public['district']),
        city: _text(public['city']),
        state: _text(public['state']),
      ),
      hasLocation: public['latitude'] is num && public['longitude'] is num,
      listed: public['listed'] == true,
      approved: public['status'] == 'approved',
      private: owner
          ? SalonPrivateData(
              document: _text(public['document_number']),
              contactEmail: _text(public['contact_email']),
            )
          : null,
      canEdit: owner,
    );
  }

  /// The two parts `save_establishment_registration` takes.
  static ({Map<String, Object?> public, Map<String, Object?> private}) toJson(
    RegistrationDraft draft,
  ) {
    final document = draft.document.replaceAll(RegExp('[^0-9A-Za-z]'), '');
    return (
      public: {
        'name': draft.name.trim(),
        'kind': kindName(draft.kind),
        'slug': draft.slug.trim().toLowerCase(),
        'timezone': draft.timezone,
        'whatsapp_e164': whatsappOf(draft.whatsapp),
        'postal_code': _clean(draft.address.postalCode),
        'street': _clean(draft.address.street),
        'street_number': _clean(draft.address.number),
        'address_complement': _clean(draft.address.complement),
        'district': _clean(draft.address.district),
        'city': _clean(draft.address.city),
        'state': _clean(draft.address.state)?.toUpperCase(),
      },
      private: {
        // 11 digits is a CPF; anything else goes as a CNPJ, numeric or
        // alphanumeric, and the database checks it (spec 001).
        'document_type': document.length == 11 ? 'cpf' : 'cnpj',
        'document_number': document.toUpperCase(),
        'contact_email': draft.contactEmail.trim().toLowerCase(),
      },
    );
  }

  /// A Brazilian mobile in E.164; what she typed when it is not one (the
  /// database refuses it with `invalid_phone`).
  static String whatsappOf(String typed) {
    final digits = typed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10 || digits.length == 11) return '+55$digits';
    if (digits.startsWith('55') && digits.length >= 12) return '+$digits';
    return typed.trim();
  }

  static EstablishmentKind? kindOf(Object? value) => switch (value) {
    'salon' => EstablishmentKind.salon,
    'studio' => EstablishmentKind.studio,
    'clinic' => EstablishmentKind.clinic,
    'solo' => EstablishmentKind.solo,
    'home_service' => EstablishmentKind.homeService,
    _ => null,
  };

  static String kindName(EstablishmentKind kind) => switch (kind) {
    EstablishmentKind.salon => 'salon',
    EstablishmentKind.studio => 'studio',
    EstablishmentKind.clinic => 'clinic',
    EstablishmentKind.solo => 'solo',
    EstablishmentKind.homeService => 'home_service',
  };

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};
}
