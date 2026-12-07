import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_state.dart';

/// NGW-03: the day or the week of a salon, by professional, live.
///
/// - Changing the day, the view or the professional fetches again, and an
///   answer for a choice that was already left is dropped (rule 14).
/// - A signal of the agenda topic, coming back to the tab and the link
///   coming back fetch again after [debounce] (ADR-0029).
/// - While the tab is visible, the agenda is fetched again every
///   [recheckEvery], so a person taken off the salon stops seeing it even
///   without a signal (T136, finding 4). Access refused on a refresh clears
///   the agenda and says so ([AgendaNoPermission.lostWhileOpen]); a session
///   the server refused clears it too.
/// - A fetch that fails for lack of connection keeps the agenda on screen
///   with the time of the last data, and the actions go off.
/// - "Today" is the day of the salon's clock and zone, never the device's.
class AgendaViewModel extends Cubit<AgendaState> {
  AgendaViewModel(
    this._repository, {
    required this.establishmentId,
    this._clock = const SystemClock(),
    this.debounce = const Duration(milliseconds: 300),
    this.recheckEvery = const Duration(minutes: 5),
  }) : super(const AgendaState.initial());

  final SalonAgendaRepository _repository;
  final Clock _clock;

  final String establishmentId;

  /// The wait before fetching again after a signal.
  final Duration debounce;

  /// How often a visible tab fetches again without a signal; null leaves it
  /// to the access watch at the top of the app (spec 010, T067).
  final Duration? recheckEvery;

  EstablishmentTimeZone _zone = EstablishmentTimeZone.saoPaulo;
  int _generation = 0;
  StreamSubscription<void>? _signals;
  String? _watching;
  Timer? _debounceTimer;
  Timer? _recheckTimer;
  bool _visible = true;
  DateTime? _lastData;

  /// Today, in the salon's zone.
  SalonDate get today => SalonDate.of(_clock.nowUtc(), _zone);

  /// The form "Bloquear horário" starts with: on [date], the next quarter of
  /// an hour of the salon's clock when it is today (09:00 another day), for
  /// one hour or until midnight, with [staffMemberId], hers, or the only
  /// professional. After 23:45 no quarter is left today (a start already
  /// gone is refused with `block_in_past`), so it opens tomorrow at 09:00.
  BlockForm blockFormFor(SalonDate date, String? staffMemberId) {
    final agenda = _agenda;
    final staff =
        staffMemberId ??
        agenda?.viewer.staffMemberId ??
        (agenda != null && agenda.staff.length == 1
            ? agenda.staff.single.id
            : null);
    const otherDayStart = 9 * 60;
    var day = date;
    var start = otherDayStart;
    if (date == today) {
      final now = ZonedDateTime.fromUtc(_clock.nowUtc(), _zone);
      start = ((now.hour * 60 + now.minute + 14) ~/ 15) * 15;
      if (start >= 24 * 60) {
        day = date.plusDays(1);
        start = otherDayStart;
      }
    }
    final end = start + 60 > 24 * 60 ? 24 * 60 : start + 60;
    return BlockForm(
      staffMemberId: staff,
      date: day,
      startMinute: start,
      endMinute: end,
    );
  }

  AgendaQuery? get _query => switch (state) {
    AgendaLoading(:final query) ||
    AgendaEmpty(:final query) ||
    AgendaSuccess(:final query) ||
    AgendaFailure(:final query) => query,
    _ => null,
  };

  SalonAgenda? get _agenda => switch (state) {
    AgendaEmpty(:final agenda) || AgendaSuccess(:final agenda) => agenda,
    _ => null,
  };

  /// Opens the agenda: [date] from the link (null or bad: today), [view]
  /// and [staffMemberId].
  Future<void> open({
    SalonDate? date,
    AgendaView view = AgendaView.day,
    String? staffMemberId,
  }) => _load(
    AgendaQuery(date: date ?? today, view: view, staffMemberId: staffMemberId),
  );

  /// Shows [date].
  Future<void> goTo(SalonDate date) =>
      _change((query) => query.copyWith(date: date));

  Future<void> goToToday() => goTo(today);

  /// The day or the week before.
  Future<void> previous() => _step(-1);

  /// The day or the week after.
  Future<void> next() => _step(1);

  Future<void> _step(int direction) {
    final query = _query;
    if (query == null) return Future.value();
    final days = query.view == AgendaView.day ? 1 : 7;
    return goTo(query.date.plusDays(direction * days));
  }

  /// Day or week.
  Future<void> setView(AgendaView view) =>
      _change((query) => query.copyWith(view: view));

  /// One professional, or all of them (null). Only dona and gerência choose.
  Future<void> setStaff(String? staffMemberId) =>
      _change((query) => query.copyWith(staffMemberId: staffMemberId));

  /// Opens the day of [staffMemberId] from a cell of the week.
  Future<void> openDay(SalonDate date, String staffMemberId) => _change(
    (query) => query.copyWith(
      date: date,
      view: AgendaView.day,
      staffMemberId: staffMemberId,
    ),
  );

  /// Tries again after a failure.
  Future<void> retry() {
    final query = _query;
    return query == null ? open() : _load(query);
  }

  /// The tab came back to the front: fetch again, and again every
  /// [recheckEvery] while it stays visible.
  void resumed() {
    _visible = true;
    _scheduleRefresh();
    _armRecheck();
  }

  /// The tab went to the background: no fetching on the clock until it
  /// comes back ([resumed]).
  void hidden() {
    _visible = false;
    _stopRecheck();
  }

  void _armRecheck() {
    final every = recheckEvery;
    if (every == null || !_visible || _recheckTimer != null || isClosed) {
      return;
    }
    _recheckTimer = Timer.periodic(every, (_) => unawaited(refresh()));
  }

  void _stopRecheck() {
    _recheckTimer?.cancel();
    _recheckTimer = null;
  }

  Future<void> _change(AgendaQuery Function(AgendaQuery) change) {
    final query = _query;
    if (query == null) return Future.value();
    final next = change(query);
    if (next == query && state is! AgendaFailure) return Future.value();
    return _load(next);
  }

  Future<void> _load(AgendaQuery query) async {
    final generation = ++_generation;
    _debounceTimer?.cancel();
    emit(AgendaState.loading(query));
    await _fetch(query, generation, keepOnScreen: false);
  }

  /// Fetches [query]. With [keepOnScreen] (a refresh), the agenda stays while
  /// it comes, and a failure for lack of connection only marks it offline.
  Future<void> _fetch(
    AgendaQuery query,
    int generation, {
    required bool keepOnScreen,
  }) async {
    final result = await _repository.agenda(
      establishmentId: establishmentId,
      from: query.from,
      view: query.view,
      staffMemberId: query.staffMemberId,
    );
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success(:final value):
        _zone = value.zone;
        _lastData = _clock.nowUtc();
        // A professional sees only her own agenda: any other choice turns
        // into hers.
        final own = value.viewer.seesEveryone
            ? query
            : query.copyWith(staffMemberId: value.viewer.staffMemberId);
        final now = _clock.nowUtc();
        emit(
          value.isEmpty
              ? AgendaState.empty(query: own, agenda: value, now: now)
              : AgendaState.success(query: own, agenda: value, now: now),
        );
        _watch(value.viewer);
        _armRecheck();
      case Failure(failure: PermissionFailure())
          when query.staffMemberId != null && !keepOnScreen:
        // The professional opened a link to a colleague: hers instead.
        await _fetch(
          query.copyWith(staffMemberId: null),
          generation,
          keepOnScreen: false,
        );
      case Failure(failure: PermissionFailure()):
        _stopRecheck();
        // On a refresh, the agenda was on screen: access was taken away
        // while the tab was open.
        emit(AgendaState.noPermission(lostWhileOpen: keepOnScreen));
      case Failure(failure: NotFoundFailure()):
        _stopRecheck();
        emit(const AgendaState.notFound());
      case Failure(:final UnauthenticatedFailure failure) when keepOnScreen:
        // The server refused the session: nothing stays on screen. The
        // session ends and the router goes to the sign-in (rule 16).
        _stopRecheck();
        emit(AgendaState.failure(query: query, failure: failure));
      case Failure(failure: NetworkFailure())
          when keepOnScreen && _agenda != null:
        _markOffline();
      case Failure() when keepOnScreen && _agenda != null:
        // A refresh that failed for another reason keeps the agenda; the
        // next signal tries again.
        break;
      case Failure(:final failure):
        emit(AgendaState.failure(query: query, failure: failure));
    }
  }

  void _markOffline() {
    final since = _lastData ?? _clock.nowUtc();
    switch (state) {
      case AgendaSuccess(:final offlineSince) when offlineSince == null:
        emit((state as AgendaSuccess).copyWith(offlineSince: since));
      case AgendaEmpty(:final offlineSince) when offlineSince == null:
        emit((state as AgendaEmpty).copyWith(offlineSince: since));
      default:
        break;
    }
  }

  void _watch(AgendaViewer viewer) {
    final staff = viewer.seesEveryone ? null : viewer.staffMemberId;
    final key = '$establishmentId:${staff ?? '*'}';
    if (_watching == key) return;
    _watching = key;
    unawaited(_signals?.cancel());
    _signals = _repository
        .watchChanges(establishmentId, staffMemberId: staff)
        .listen((_) => _scheduleRefresh());
  }

  void _scheduleRefresh() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, refresh);
  }

  /// Fetches the same choice again, keeping the agenda on screen.
  Future<void> refresh() async {
    final query = _query;
    if (query == null || state is AgendaLoading) return;
    if (_agenda == null) {
      await retry();
      return;
    }
    await _fetch(query, _generation, keepOnScreen: true);
  }

  @override
  Future<void> close() async {
    _debounceTimer?.cancel();
    _stopRecheck();
    await _signals?.cancel();
    await super.close();
  }
}
