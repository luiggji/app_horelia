import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';

/// A client record in the list of the salon (NGW-24, `list_salon_clients`).
///
/// The salon never learns whether the person has an account beyond "Tem o
/// app" or "Sem app" (choice 5).
class SalonClient {
  const SalonClient({
    required this.id,
    required this.name,
    required this.hasApp,
    this.whatsappE164,
    this.lastVisitAt,
    this.possibleDuplicate = false,
  });

  final String id;
  final String name;

  /// Null for a professional who only sees the name (P3A).
  final String? whatsappE164;
  final bool hasApp;

  /// The last attended visit; null when she never came.
  final DateTime? lastVisitAt;

  /// "Pode ser a mesma cliente": the record has the suggested pair (owner
  /// and management only, choice 3).
  final bool possibleDuplicate;
}

/// Where the next page of the list starts; opaque to the screens.
class ClientsCursor {
  const ClientsCursor({required this.clientId, this.lastVisitAt, this.name});

  final String clientId;
  final DateTime? lastVisitAt;

  /// The folded name the list orders the clients without a visit by; the
  /// function takes it back as it gave it.
  final String? name;
}

/// A page of the list of clients.
class ClientsPage {
  const ClientsPage({required this.items, this.next, this.zone});

  final List<SalonClient> items;

  /// The salon's zone, for the days of the last visits; null when the
  /// answer does not say it (São Paulo then).
  final EstablishmentTimeZone? zone;

  /// Null at the end of the list.
  final ClientsCursor? next;

  bool get isLast => next == null;
}

/// The name and contact of a record, as `create_salon_client` and
/// `update_salon_client` return it.
class ClientContact {
  const ClientContact({
    required this.id,
    required this.name,
    required this.hasApp,
    this.whatsappE164,
  });

  final String id;

  /// Null only for the record of a deleted account.
  final String? name;

  /// Null for a professional who only sees the name (P3A) and for a deleted
  /// account.
  final String? whatsappE164;
  final bool hasApp;
}

/// The record the salon chose or made in "Cliente nova" (NGW-20).
class ClientChoice {
  const ClientChoice({required this.contact, required this.existing});

  final ClientContact contact;

  /// The phone was already in a record of the salon: that record came back
  /// and nothing was written ("Já existe uma ficha com este celular").
  final bool existing;
}

/// The numbers of the record (NGW-25).
class ClientStats {
  const ClientStats({
    this.completed = 0,
    this.noShow = 0,
    this.cancelledByClient = 0,
    this.cancelledByEstablishment = 0,
    this.lastVisitAt,
  });

  final int completed;
  final int noShow;
  final int cancelledByClient;
  final int cancelledByEstablishment;
  final DateTime? lastVisitAt;
}

/// The note of the salon about the client (500 letters, FR-017).
class ClientNote {
  const ClientNote({
    required this.body,
    required this.updatedAt,
    this.updatedByName,
  });

  /// The longest note.
  static const int maxLength = 500;

  final String body;

  /// The version the screen read: saving sends it back (`note_changed`).
  final DateTime updatedAt;
  final String? updatedByName;
}

/// Where the merge of a record without an account stands (US-086).
enum ClientMergeStatus { none, suggested, pending, expired, declined, accepted }

/// The merge of the record with its suggested pair.
class MergeState {
  const MergeState({
    required this.status,
    this.otherClientId,
    this.otherName,
    this.expiresAt,
    this.nextRequestAt,
  });

  static const MergeState none = MergeState(status: ClientMergeStatus.none);

  final ClientMergeStatus status;

  /// The other record of the pair.
  final String? otherClientId;
  final String? otherName;

  /// Until when the client can answer a pending request.
  final DateTime? expiresAt;

  /// From when the salon can ask again, after a decline or an expiry.
  final DateTime? nextRequestAt;
}

/// What the person may do on the record, decided by the server (rule 17).
class ClientRecordActions {
  const ClientRecordActions({
    this.canBook = false,
    this.canEditContact = false,
    this.canEditNote = false,
    this.canRequestMerge = false,
    this.canErase = false,
    this.upcomingCount = 0,
  });

  final bool canBook;
  final bool canEditContact;
  final bool canEditNote;
  final bool canRequestMerge;
  final bool canErase;

  /// Appointments still to come, cancelled when the owner erases the record.
  final int upcomingCount;
}

/// An appointment in the history of the record.
class ClientAppointment {
  const ClientAppointment({
    required this.appointmentId,
    required this.startsAt,
    required this.status,
    this.services = const [],
    this.staffNames = const [],
    this.source = BookingSource.app,
    this.fitIn = false,
  });

  final String appointmentId;
  final DateTime startsAt;
  final AppointmentStatus status;
  final List<String> services;
  final List<String> staffNames;
  final BookingSource source;
  final bool fitIn;
}

/// The record of a client in the salon (NGW-25, `get_salon_client`).
class SalonClientRecord {
  const SalonClientRecord({
    required this.id,
    required this.establishmentId,
    required this.zone,
    required this.hasApp,
    required this.since,
    required this.actions,
    this.name,
    this.whatsappE164,
    this.accountDeleted = false,
    this.stats = const ClientStats(),
    this.note,
    this.appointments = const [],
    this.nextBefore,
    this.merge,
  });

  final String id;
  final String establishmentId;
  final EstablishmentTimeZone zone;

  /// Both null when the account was deleted ("Cliente que excluiu a
  /// conta").
  final String? name;
  final String? whatsappE164;
  final bool hasApp;
  final bool accountDeleted;

  /// Since when she is a client of the salon.
  final DateTime since;
  final ClientStats stats;
  final ClientNote? note;

  /// Newest first; a page of 50.
  final List<ClientAppointment> appointments;

  /// Where the next page of the history starts; null at its end.
  final DateTime? nextBefore;

  /// Null for a professional (she never sees the merge).
  final MergeState? merge;
  final ClientRecordActions actions;
}

/// What reading a record gives.
sealed class ClientRecordRead {
  const ClientRecordRead();
}

/// The record itself.
final class ClientRecordFound extends ClientRecordRead {
  const ClientRecordFound(this.record);

  final SalonClientRecord record;
}

/// The record was merged into another: the screen opens that one (rule 15).
final class ClientRecordMerged extends ClientRecordRead {
  const ClientRecordMerged(this.clientId);

  final String clientId;
}

/// How saving the note ended.
sealed class NoteSaveOutcome {
  const NoteSaveOutcome();
}

/// Saved; [note] is null when the text was emptied (the note was erased).
final class NoteSaved extends NoteSaveOutcome {
  const NoteSaved(this.note);

  final ClientNote? note;
}

/// Someone changed the note after the screen read it; nothing was saved.
/// [current] is the version on the server, shown beside her text.
final class NoteChanged extends NoteSaveOutcome {
  const NoteChanged(this.current);

  final ClientNote? current;
}

/// How correcting the name and phone ended.
sealed class ContactUpdateOutcome {
  const ContactUpdateOutcome();
}

/// Corrected.
final class ContactUpdated extends ContactUpdateOutcome {
  const ContactUpdated(this.contact);

  final ClientContact contact;
}

/// The phone is in another record of the salon (`phone_in_use`).
final class ContactPhoneInUse extends ContactUpdateOutcome {
  const ContactPhoneInUse({required this.clientId, this.name});

  final String clientId;
  final String? name;
}
