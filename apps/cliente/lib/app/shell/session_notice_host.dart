import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/shell/session_notice_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Shows "A sua sessão terminou. Entre de novo para continuar." once, over
/// whatever screen is open, when the server ends the session (spec 003,
/// FR-024). The screens reload as a guest by themselves (rule 16).
class SessionNoticeHost extends StatelessWidget {
  const SessionNoticeHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<SessionNoticeViewModel>(),
    child: BlocListener<SessionNoticeViewModel, SessionNoticeState>(
      listener: (context, state) {
        if (state is! SessionNoticeEnded) return;
        HToast.show(
          context,
          message: AppLocalizations.of(context).sessionEndedNotice,
        );
        context.read<SessionNoticeViewModel>().shown();
      },
      child: child,
    ),
  );
}
