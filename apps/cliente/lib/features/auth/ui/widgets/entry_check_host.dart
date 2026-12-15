import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/entry_check_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Builds the frame of the page of the entry check (the web view of
/// `turnstile.html`). Registered with the check; the tests put a box in its
/// place.
typedef EntryCheckFrameBuilder = Widget Function(BuildContext context);

/// Hosts the entry check of the code request (spec 010, FR-030, ADR-0039)
/// over [child], the screen that asks for the code: the page stays in a
/// 1 × 1 frame out of sight while it checks, and moves to a sheet when it
/// asks something of her. Closing the sheet gives up the request, with no
/// message. Without the check in this build (or registered), it is just
/// [child].
///
/// Only the screen on top hosts the frame: the e-mail step stays under the
/// code screen, and the page can be in one place only.
class EntryCheckHost extends StatelessWidget {
  const EntryCheckHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final check = getIt.isRegistered<EntryCheck>() ? getIt<EntryCheck>() : null;
    if (check == null || !check.enabled) return child;
    return BlocProvider(
      create: (_) => EntryCheckViewModel(check),
      child: _EntryCheckFrame(child: child),
    );
  }
}

class _EntryCheckFrame extends StatelessWidget {
  const _EntryCheckFrame({required this.child});

  final Widget child;

  bool _onTop(BuildContext context) =>
      ModalRoute.of(context)?.isCurrent ?? true;

  Future<void> _showChallenge(BuildContext context) async {
    final viewModel = context.read<EntryCheckViewModel>();
    final closedByCheck = await HBottomSheet.show<bool>(
      context,
      useRootNavigator: true,
      builder: (_) =>
          BlocProvider.value(value: viewModel, child: const EntryCheckSheet()),
    );
    // Pulled down, the scrim or "Cancelar": she gave up.
    if (closedByCheck != true) viewModel.cancel();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<EntryCheckViewModel, EntryCheckStage>(
        listenWhen: (before, now) =>
            before != now && now == EntryCheckStage.challenge,
        listener: (context, _) {
          if (_onTop(context)) unawaited(_showChallenge(context));
        },
        builder: (context, stage) => Stack(
          children: [
            Positioned.fill(child: child),
            if (stage == EntryCheckStage.invisible && _onTop(context))
              Positioned(
                left: 0,
                top: 0,
                width: 1,
                height: 1,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: getIt<EntryCheckFrameBuilder>()(context),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// The sheet of the challenge: what is asked, in the page of the check,
/// and "Cancelar". It closes by itself when the check ends.
class EntryCheckSheet extends StatelessWidget {
  const EntryCheckSheet({super.key});

  /// Room for the widget of the check and the status of the page.
  static const double frameHeight = 240;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<EntryCheckViewModel, EntryCheckStage>(
      listenWhen: (_, now) => now != EntryCheckStage.challenge,
      // Already closing ("Cancelar", pulled down): only this sheet goes,
      // never the screen under it.
      listener: (context, _) {
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop(true);
        }
      },
      child: HBottomSheet(
        title: l10n.entryCheckTitle,
        message: l10n.entryCheckMessage,
        children: [
          const SizedBox(height: HoreliaSpacing.s16),
          Semantics(
            container: true,
            label: l10n.entryCheckFrameLabel,
            child: SizedBox(
              height: frameHeight,
              child: getIt<EntryCheckFrameBuilder>()(context),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          HButton.outline(
            label: l10n.entryCheckCancel,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
