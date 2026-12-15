import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/widgets/before_unload.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Starts the browser's own question before closing or reloading the page
/// and returns how to stop it ([askBeforeUnload] on the web).
typedef BeforeUnloadBinder = void Function() Function();

/// Keeps what she typed in a form (spec 009, R14, FR-052): going back
/// (button, gesture, Esc), leaving by the menu or by another address of the
/// app asks "Você tem mudanças não salvas. Sair mesmo assim?"; closing or
/// reloading the tab makes the browser ask.
///
/// The routes of the forms call [confirmExit] from their `onExit`, so a
/// `go` to another screen asks as well.
class UnsavedChangesGuard extends StatefulWidget {
  const UnsavedChangesGuard({
    required this.dirty,
    required this.child,
    this.beforeUnload = askBeforeUnload,
    this.draft,
    this.onRestore,
    super.key,
  });

  /// Whether the form has changes not saved.
  final bool dirty;

  final Widget child;

  /// The browser's question; replaced in tests.
  final BeforeUnloadBinder beforeUnload;

  /// Spec 010 (FR-040): what to keep of the form when the panel reloads for
  /// a new build ([keepDrafts]); null keeps nothing.
  final Map<String, String> Function()? draft;

  /// Spec 010: puts back what [draft] kept, once, when the form opens again
  /// on the same address.
  final void Function(Map<String, String> fields)? onRestore;

  /// Keeps in [store] the draft of every guard with changes not saved,
  /// under its address (spec 010, T067).
  static void keepDrafts(DraftStore store) {
    for (final guard in _guards) {
      final draft = guard.widget.draft;
      final route = guard._route;
      if (!guard._dirty || draft == null || route == null) continue;
      store.save(route, draft());
    }
  }

  /// Whether any guard on screen has changes not saved.
  static bool get hasUnsavedChanges => _guards.any((guard) => guard._dirty);

  /// Lets go of every guard on screen, so the app leaves without asking:
  /// her access to the salon went, and nothing of it can be saved any more
  /// (US-096, scenario 4).
  static void releaseAll() {
    for (final guard in _guards) {
      guard._stopAsking?.call();
      guard._stopAsking = null;
    }
    _guards.clear();
  }

  static final Set<_UnsavedChangesGuardState> _guards = {};

  /// Asks before leaving when a form on screen has changes not saved; true
  /// to leave. Without changes it leaves without asking.
  static Future<bool> confirmExit(BuildContext context) async {
    if (!hasUnsavedChanges) return true;
    final leave = await showDialog<bool>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (_) => const UnsavedChangesDialog(),
    );
    return leave ?? false;
  }

  @override
  State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard> {
  void Function()? _stopAsking;
  String? _route;
  bool _restored = false;

  bool get _dirty => widget.dirty;

  @override
  void initState() {
    super.initState();
    UnsavedChangesGuard._guards.add(this);
    _syncBrowser();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.draft != null || widget.onRestore != null) {
      _route ??= GoRouter.maybeOf(context)
          ?.routeInformationProvider
          .value
          .uri
          .path;
    }
    _restore();
  }

  void _restore() {
    final route = _route;
    final restore = widget.onRestore;
    if (_restored || route == null || restore == null) return;
    _restored = true;
    if (!getIt.isRegistered<DraftStore>()) return;
    final fields = getIt<DraftStore>().take(route);
    if (fields == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) restore(fields);
    });
  }

  @override
  void didUpdateWidget(UnsavedChangesGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dirty != widget.dirty) _syncBrowser();
  }

  void _syncBrowser() {
    if (widget.dirty && _stopAsking == null) {
      _stopAsking = widget.beforeUnload();
    } else if (!widget.dirty) {
      _stopAsking?.call();
      _stopAsking = null;
    }
  }

  @override
  void dispose() {
    UnsavedChangesGuard._guards.remove(this);
    _stopAsking?.call();
    super.dispose();
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    final navigator = Navigator.of(context);
    final leave = await UnsavedChangesGuard.confirmExit(context);
    if (!leave || !mounted) return;
    // Leaving on purpose: the guard lets go before the screen goes back.
    UnsavedChangesGuard._guards.remove(this);
    navigator.pop(result);
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !widget.dirty,
    onPopInvokedWithResult: (didPop, result) =>
        unawaited(_onPop(didPop, result)),
    child: widget.child,
  );
}

/// "Sair sem salvar?" with the two ways out.
class UnsavedChangesDialog extends StatelessWidget {
  const UnsavedChangesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return AlertDialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      title: Text(
        l10n.unsavedChangesTitle,
        style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
      ),
      content: Text(
        l10n.unsavedChanges,
        style: HoreliaTextStyles.body.copyWith(color: colors.ink),
      ),
      actions: [
        HButton.text(
          label: l10n.unsavedChangesStay,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        HButton.primary(
          label: l10n.unsavedChangesLeave,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
