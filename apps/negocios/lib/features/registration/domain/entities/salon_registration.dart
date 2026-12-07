import 'package:meta/meta.dart';

/// The kind of establishment (spec 001, `establishment_kind`).
enum EstablishmentKind { salon, studio, clinic, solo, homeService }

/// The registration data of a salon (`get_establishment_registration`,
/// FR-055, FR-056). The owner gets everything; the management only the
/// name, the address and the WhatsApp ([private] null and [canEdit]
/// false).
@immutable
class SalonRegistration {
  const SalonRegistration({
    required this.name,
    this.kind,
    this.slug,
    this.timezone,
    this.whatsapp,
    this.address = const SalonAddress(),
    this.hasLocation = false,
    this.listed = false,
    this.approved = false,
    this.private,
    this.canEdit = false,
  });

  final String name;
  final EstablishmentKind? kind;

  /// The end of the address of the salon on the web.
  final String? slug;

  /// IANA zone, such as `America/Sao_Paulo`.
  final String? timezone;

  /// `+55…` (E.164).
  final String? whatsapp;
  final SalonAddress address;

  /// Horélia already placed the point on the map (P1-A).
  final bool hasLocation;

  /// "Aparecer na busca".
  final bool listed;

  /// Approved: "Aparecer na busca" can change (FR-058).
  final bool approved;

  /// Only for the owner (FR-056).
  final SalonPrivateData? private;

  /// She may change it (the owner).
  final bool canEdit;

  SalonRegistration copyWith({bool? listed}) => SalonRegistration(
    name: name,
    kind: kind,
    slug: slug,
    timezone: timezone,
    whatsapp: whatsapp,
    address: address,
    hasLocation: hasLocation,
    listed: listed ?? this.listed,
    approved: approved,
    private: private,
    canEdit: canEdit,
  );

  @override
  bool operator ==(Object other) =>
      other is SalonRegistration &&
      other.name == name &&
      other.kind == kind &&
      other.slug == slug &&
      other.timezone == timezone &&
      other.whatsapp == whatsapp &&
      other.address == address &&
      other.hasLocation == hasLocation &&
      other.listed == listed &&
      other.approved == approved &&
      other.private == private &&
      other.canEdit == canEdit;

  @override
  int get hashCode => Object.hash(
    name,
    kind,
    slug,
    timezone,
    whatsapp,
    address,
    hasLocation,
    listed,
    approved,
    private,
    canEdit,
  );
}

/// The address of a salon.
@immutable
class SalonAddress {
  const SalonAddress({
    this.postalCode,
    this.street,
    this.number,
    this.complement,
    this.district,
    this.city,
    this.state,
  });

  final String? postalCode;
  final String? street;
  final String? number;
  final String? complement;
  final String? district;
  final String? city;
  final String? state;

  /// "Rua das Acácias, 120 · Centro, Santo Antônio da Platina (PR)".
  String get oneLine {
    final first = [street, number].whereType<String>().join(', ');
    final town = city == null
        ? null
        : state == null
        ? city
        : '$city ($state)';
    final place = [district, town].whereType<String>().join(', ');
    return [first, place].where((part) => part.isNotEmpty).join(' · ');
  }

  @override
  bool operator ==(Object other) =>
      other is SalonAddress &&
      other.postalCode == postalCode &&
      other.street == street &&
      other.number == number &&
      other.complement == complement &&
      other.district == district &&
      other.city == city &&
      other.state == state;

  @override
  int get hashCode => Object.hash(
    postalCode,
    street,
    number,
    complement,
    district,
    city,
    state,
  );
}

/// What only the owner and Horélia read: the document and the contact
/// e-mail with Horélia.
@immutable
class SalonPrivateData {
  const SalonPrivateData({this.document, this.contactEmail});

  /// CPF or CNPJ, as she typed it (digits, or letters and digits for the
  /// alphanumeric CNPJ).
  final String? document;
  final String? contactEmail;

  @override
  bool operator ==(Object other) =>
      other is SalonPrivateData &&
      other.document == document &&
      other.contactEmail == contactEmail;

  @override
  int get hashCode => Object.hash(document, contactEmail);

  /// Never prints the document nor the e-mail.
  @override
  String toString() => 'SalonPrivateData(***)';
}

/// What the owner sends to save (`save_establishment_registration`).
@immutable
class RegistrationDraft {
  const RegistrationDraft({
    required this.name,
    required this.kind,
    required this.document,
    required this.whatsapp,
    required this.contactEmail,
    required this.timezone,
    required this.slug,
    required this.address,
  });

  final String name;
  final EstablishmentKind kind;
  final String document;
  final String whatsapp;
  final String contactEmail;
  final String timezone;
  final String slug;
  final SalonAddress address;
}

/// The field a refusal of the database points at, to show its reason
/// beside it.
enum RegistrationField {
  name,
  document,
  whatsapp,
  contactEmail,
  timezone,
  slug,
  address,
}

/// The field of the refusal [code] of `save_establishment_registration`
/// (spec 001 validations), or null for one about the whole form.
RegistrationField? fieldOfRefusal(String? code) => switch (code) {
  'invalid_name' || 'invalid_display_name' => RegistrationField.name,
  'invalid_document' => RegistrationField.document,
  'invalid_phone' => RegistrationField.whatsapp,
  'invalid_email' => RegistrationField.contactEmail,
  'invalid_timezone' => RegistrationField.timezone,
  'slug_invalid' ||
  'slug_reserved' ||
  'slug_unavailable' => RegistrationField.slug,
  'invalid_address' => RegistrationField.address,
  _ => null,
};
