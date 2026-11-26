/// A commitment that is in the way of a block (`agenda_conflict`): the
/// client's name only when it is an appointment of this salon.
class AgendaConflictItem {
  const AgendaConflictItem({
    required this.startsAt,
    required this.endsAt,
    required this.kind,
    this.clientName,
  });

  final DateTime startsAt;
  final DateTime endsAt;

  /// `appointment`, `block`, `time_off` or `busy_elsewhere`.
  final String kind;
  final String? clientName;
}

/// How asking for a block ended.
sealed class BlockOutcome {
  const BlockOutcome();
}

/// The block is in the agenda.
final class BlockCreated extends BlockOutcome {
  const BlockCreated(this.blockId);

  final String blockId;
}

/// Something is in the way; nothing changed.
final class BlockConflict extends BlockOutcome {
  const BlockConflict(this.items);

  final List<AgendaConflictItem> items;
}

/// The two ways of closing an appointment (`close_outcome`).
enum CloseOutcome { completed, noShow }
