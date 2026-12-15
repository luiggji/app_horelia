import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/panel_banners.dart';
import 'package:horelia_negocios/app/widgets/skip_to_content.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/legend_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_panels.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_states.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_toolbar.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/day_timeline.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/phone_agenda.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/side_cards.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/week_grid.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-03 with NGW-04 over it: the agenda of a salon. On a wide screen the
/// detail and the actions open in the side panel, with the agenda still
/// visible; on a phone, in a bottom sheet.
class AgendaPage extends StatelessWidget {
  const AgendaPage({
    required this.establishmentId,
    this.date,
    this.view = AgendaView.day,
    this.staffMemberId,
    this.openAppointmentId,
    this.openRescheduleId,
    super.key,
  });

  final String establishmentId;
  final SalonDate? date;
  final AgendaView view;
  final String? staffMemberId;

  /// The detail opened by a link (`/e/:id/appointments/:id`).
  final String? openAppointmentId;

  /// "Remarcar horário" opened by its link (spec 008, NGW-26).
  final String? openRescheduleId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) {
          final viewModel = getIt<AgendaViewModel>(param1: establishmentId);
          unawaited(
            viewModel.open(
              date: date,
              view: view,
              staffMemberId: staffMemberId,
            ),
          );
          return viewModel;
        },
      ),
      BlocProvider(create: (_) => getIt<LegendViewModel>()),
    ],
    child: _AgendaScreen(
      establishmentId: establishmentId,
      openAppointmentId: openAppointmentId,
      openRescheduleId: openRescheduleId,
      date: date,
      view: view,
      staffMemberId: staffMemberId,
    ),
  );
}

class _AgendaScreen extends StatefulWidget {
  const _AgendaScreen({
    required this.establishmentId,
    required this.openAppointmentId,
    required this.openRescheduleId,
    required this.date,
    required this.view,
    required this.staffMemberId,
  });

  final String establishmentId;
  final String? openAppointmentId;
  final String? openRescheduleId;

  /// What the link asked for: the agenda keeps one page per salon, so a new
  /// link to the same salon arrives here instead of a new page.
  final SalonDate? date;
  final AgendaView view;
  final String? staffMemberId;

  @override
  State<_AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<_AgendaScreen>
    with WidgetsBindingObserver {
  AgendaPanel? _panel;
  bool _openedFromLink = false;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final id = widget.openAppointmentId;
    final reschedule = widget.openRescheduleId;
    if (reschedule != null) {
      _panel = ReschedulePanelRequest(reschedule);
      _openedFromLink = true;
    } else if (id != null) {
      _panel = AppointmentPanelRequest(id);
      _openedFromLink = true;
    }
  }

  @override
  void didUpdateWidget(_AgendaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new link to the open agenda (the address bar, a notice, a test)
    // shows the day, the view and the professional it names (rule 15).
    // Closing a detail opened by its link goes to its own day already.
    final linkChanged =
        widget.date != oldWidget.date ||
        widget.view != oldWidget.view ||
        widget.staffMemberId != oldWidget.staffMemberId;
    // A link to "Remarcar" while the agenda is open opens its panel.
    final reschedule = widget.openRescheduleId;
    if (reschedule != null && reschedule != oldWidget.openRescheduleId) {
      _openedFromLink = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open(ReschedulePanelRequest(reschedule));
      });
    }
    // Spec 010, T088: a notice tapped with the agenda open moves only the
    // address; the detail it names opens with its state of now.
    final appointment = widget.openAppointmentId;
    if (appointment != null && appointment != oldWidget.openAppointmentId) {
      _openedFromLink = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open(AppointmentPanelRequest(appointment));
      });
    }
    // Spec 008, T126: a link to the agenda right after the link of a detail
    // shows the day it names, not the one on screen. The detail the old
    // address named closes, without leaving for its own day.
    final fromDetailLink =
        oldWidget.openAppointmentId != null ||
        oldWidget.openRescheduleId != null;
    if (fromDetailLink &&
        widget.openAppointmentId == null &&
        widget.openRescheduleId == null &&
        _openedFromLink) {
      _dismissLinkedPanel();
    }
    if (linkChanged && !(fromDetailLink && _shows(widget))) {
      unawaited(
        context.read<AgendaViewModel>().open(
          date: widget.date,
          view: widget.view,
          staffMemberId: widget.staffMemberId,
        ),
      );
    }
  }

  /// Whether the agenda already shows what [link] names: closing a detail
  /// opened by its link goes to the day on screen, with nothing to read.
  bool _shows(_AgendaScreen link) {
    final query = switch (context.read<AgendaViewModel>().state) {
      AgendaSuccess(:final query) || AgendaEmpty(:final query) => query,
      _ => null,
    };
    return query != null &&
        link.date == query.date &&
        link.view == query.view &&
        link.staffMemberId == query.staffMemberId;
  }

  /// Closes the panel a link opened, staying on the agenda the new link
  /// names.
  void _dismissLinkedPanel() {
    _openedFromLink = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_sheetOpen) {
        // The sheet's own close clears the panel.
        Navigator.of(context).maybePop();
      } else if (_panel != null) {
        _close();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back to the tab fetches again (ADR-0029); a hidden tab stops
    // fetching on the clock (T136, finding 4).
    final viewModel = context.read<AgendaViewModel>();
    switch (state) {
      case AppLifecycleState.resumed:
        viewModel.resumed();
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        viewModel.hidden();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  /// What had the keyboard focus when the panel opened (the piece of the
  /// agenda), to give it back when the panel closes.
  FocusNode? _returnFocus;

  void _open(AgendaPanel panel) {
    _returnFocus ??= FocusManager.instance.primaryFocus;
    if (HAgendaScale.isWide(context)) {
      setState(() => _panel = panel);
    } else {
      unawaited(_openSheet(panel));
    }
  }

  Future<void> _openSheet(AgendaPanel panel) async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    setState(() => _panel = panel);
    final agendaViewModel = context.read<AgendaViewModel>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (sheetContext) => BlocProvider.value(
        value: agendaViewModel,
        child: AgendaPanelView(
          panel: panel,
          establishmentId: widget.establishmentId,
          wide: false,
          onClose: () => Navigator.of(sheetContext).pop(),
          onOpen: (next) {
            Navigator.of(sheetContext).pop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _open(next);
            });
          },
        ),
      ),
    );
    _sheetOpen = false;
    if (mounted) _close();
  }

  void _close() {
    setState(() => _panel = null);
    final focus = _returnFocus;
    _returnFocus = null;
    if (focus != null && focus.context != null && focus.canRequestFocus) {
      focus.requestFocus();
    }
    if (_openedFromLink) {
      // Opened alone by a link: closing goes to the agenda of that day
      // (rule 15), not back to a page that is not there.
      _openedFromLink = false;
      final query = switch (context.read<AgendaViewModel>().state) {
        AgendaSuccess(:final query) || AgendaEmpty(:final query) => query,
        _ => null,
      };
      AgendaRoute(
        establishmentId: widget.establishmentId,
        date: query?.date.toIso(),
      ).go(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = HAgendaScale.isWide(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<AgendaViewModel, AgendaState>(
      listenWhen: (previous, current) =>
          previous is! AgendaSuccess && current is AgendaSuccess ||
          previous is! AgendaEmpty && current is AgendaEmpty ||
          current is AgendaNoPermission && current.lostWhileOpen,
      listener: (context, state) {
        if (state is AgendaNoPermission) {
          // Access went while the agenda was open: nothing of this salon
          // stays, the sheet included, and she picks another (T136, 4).
          HToast.show(
            context,
            message: AppLocalizations.of(context).agendaAccessLost,
          );
          const EstablishmentsRoute(list: true).go(context);
          return;
        }
        // A link to a detail on a phone: the sheet opens over the agenda.
        if (!wide && _openedFromLink && _panel != null && !_sheetOpen) {
          final panel = _panel!;
          // Closing it goes to the agenda of that day (rule 15).
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_openSheet(panel));
          });
        }
      },
      builder: (context, state) {
        final agenda = switch (state) {
          AgendaSuccess(:final agenda) || AgendaEmpty(:final agenda) => agenda,
          _ => null,
        };
        final offline = switch (state) {
          AgendaSuccess(:final offlineSince) ||
          AgendaEmpty(:final offlineSince) => offlineSince,
          _ => null,
        };
        final l10n = AppLocalizations.of(context);
        final topBar = NegociosTopBar(
          compact: !wide,
          center: agenda == null
              ? null
              : SalonSwitcher(name: agenda.establishment.name),
          nav: NegociosNav(
            establishmentId: widget.establishmentId,
            current: NegociosSection.agenda,
            role: agenda?.viewer.role,
          ),
          trailing: agenda == null
              ? null
              : LiveIndicator(live: offline == null, compact: !wide),
          roleLabel: agenda == null
              ? null
              : roleLabel(l10n, agenda.viewer.role),
        );
        final content = switch (state) {
          AgendaInitial() || AgendaLoading() => AgendaLoadingView(wide: wide),
          AgendaNoPermission() => const AgendaNoPermissionView(),
          AgendaNotFound() => const AgendaNotFoundView(),
          AgendaFailure(:final failure) => AgendaFailureView(
            failure: failure,
            onRetry: () => context.read<AgendaViewModel>().retry(),
          ),
          AgendaEmpty() || AgendaSuccess() => _Loaded(
            state: state,
            wide: wide,
            panel: _panel,
            onOpen: _open,
          ),
        };
        final panel = _panel;
        final showPanel = wide && panel != null && agenda != null;
        return Scaffold(
          backgroundColor: colors.offWhite,
          body: SafeArea(
            child: SkipToContent(
              child: Column(
                children: [
                  topBar,
                  if (!wide)
                    NegociosTabs(
                      establishmentId: widget.establishmentId,
                      current: NegociosSection.agenda,
                      role: agenda?.viewer.role,
                    ),
                  // Spec 010 (NGW-38): the banners, and no old agenda
                  // without a connection (FR-041).
                  PanelBanners(establishmentId: widget.establishmentId),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: SkipToContent.target(
                            child: OfflineGate(child: content),
                          ),
                        ),
                        if (showPanel)
                          AgendaPanelView(
                            key: ValueKey(panel),
                            panel: panel,
                            establishmentId: widget.establishmentId,
                            wide: true,
                            onClose: _close,
                            onOpen: _open,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The agenda once it arrived: the toolbar, the day or the week, and the
/// cards on the side (wide), or the phone list.
class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.state,
    required this.wide,
    required this.panel,
    required this.onOpen,
  });

  final AgendaState state;
  final bool wide;
  final AgendaPanel? panel;
  final void Function(AgendaPanel panel) onOpen;

  @override
  Widget build(BuildContext context) {
    final (query, agenda, now, offline) = switch (state) {
      AgendaSuccess(
        :final query,
        :final agenda,
        :final now,
        :final offlineSince,
      ) =>
        (query, agenda, now, offlineSince),
      AgendaEmpty(
        :final query,
        :final agenda,
        :final now,
        :final offlineSince,
      ) =>
        (query, agenda, now, offlineSince),
      _ => throw StateError('not loaded'),
    };
    final readOnly = agenda.establishment.status.readOnly;
    final actionsOff = offline != null || readOnly;
    final selected = switch (panel) {
      AppointmentPanelRequest(:final appointmentId) => appointmentId,
      _ => null,
    };
    void openAppointment(String id) => onOpen(AppointmentPanelRequest(id));
    void openBlock() =>
        onOpen(BlockPanelRequest(query.date, query.staffMemberId));
    // "Marcar" opens on the day shown and, for a professional, with
    // herself (spec 008, T063).
    void openBook() => BookRoute(
      establishmentId: context.read<AgendaViewModel>().establishmentId,
      date: query.date.toIso(),
      staff: agenda.viewer.seesEveryone ? null : agenda.viewer.staffMemberId,
    ).go(context);
    final empty = state is AgendaEmpty;

    final notices = <Widget>[
      if (offline != null) OfflineNotice(since: offline, zone: agenda.zone),
      if (readOnly)
        HAlert(
          message: AppLocalizations.of(context).agendaReadOnly,
          tone: HAlertTone.warning,
        ),
    ];

    if (!wide) {
      return PhoneAgenda(
        query: query,
        agenda: agenda,
        now: now,
        empty: empty,
        notices: notices,
        actionsOff: actionsOff,
        selectedAppointmentId: selected,
        onOpenAppointment: openAppointment,
        onOpenBlock: (block) => onOpen(BlockDetailRequest(block)),
        onBlockTime: openBlock,
        onBook: openBook,
      );
    }

    final body = empty
        ? AgendaEmptyView(
            week: query.view == AgendaView.week,
            onSeeWeek: () =>
                context.read<AgendaViewModel>().setView(AgendaView.week),
          )
        : query.view == AgendaView.day
        ? DayTimeline(
            query: query,
            agenda: agenda,
            now: now,
            selectedAppointmentId: selected,
            onOpenAppointment: openAppointment,
            onOpenBlock: (block) => onOpen(BlockDetailRequest(block)),
          )
        : WeekGrid(query: query, agenda: agenda, now: now);

    final showSide = panel == null && query.view == AgendaView.day;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.s24,
        HoreliaSpacing.s16,
        HoreliaSpacing.s24,
        HoreliaSpacing.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AgendaToolbar(
            query: query,
            agenda: agenda,
            today: context.read<AgendaViewModel>().today,
            compactActions: panel != null,
            actionsOff: actionsOff,
            onBlockTime: openBlock,
            onBook: openBook,
            onOpenUnclosed: agenda.unclosed.isEmpty
                ? null
                : () => openAppointment(agenda.unclosed.first.appointmentId),
          ),
          for (final notice in notices) ...[
            const SizedBox(height: HoreliaSpacing.s12),
            notice,
          ],
          const SizedBox(height: HoreliaSpacing.s16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: HoreliaColors.of(context).surface,
                      borderRadius: HoreliaRadii.cardRadius,
                      boxShadow: HoreliaShadows.card,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: body,
                  ),
                ),
                if (showSide) ...[
                  const SizedBox(width: HoreliaSpacing.s16),
                  SizedBox(
                    width: 280,
                    child: SideCards(
                      agenda: agenda,
                      today: context.read<AgendaViewModel>().today,
                      onOpenAppointment: openAppointment,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
