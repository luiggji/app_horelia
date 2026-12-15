import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_count_view_model.dart';

/// Builds with the number of times waiting for a decision in
/// [establishmentId] (NGW-06, "Para decidir · N"). [known] is the number
/// the screen already has (the list NGW-17 itself); otherwise, when [read]
/// is true (the menu shows "Para decidir"), it is read once. Null while it
/// comes, or when it cannot be read: no number shows.
class ToDecideCount extends StatelessWidget {
  const ToDecideCount({
    required this.establishmentId,
    required this.read,
    required this.builder,
    this.known,
    super.key,
  });

  final String establishmentId;
  final bool read;
  final int? known;
  final Widget Function(BuildContext context, int? count) builder;

  @override
  Widget build(BuildContext context) {
    if (known != null ||
        !read ||
        !getIt.isRegistered<ToDecideCountViewModel>()) {
      return builder(context, known);
    }
    return BlocProvider(
      key: ValueKey('to-decide-count-$establishmentId'),
      create: (_) {
        final viewModel = getIt<ToDecideCountViewModel>(
          param1: establishmentId,
        );
        unawaited(viewModel.load());
        return viewModel;
      },
      child: BlocBuilder<ToDecideCountViewModel, int?>(builder: builder),
    );
  }
}
