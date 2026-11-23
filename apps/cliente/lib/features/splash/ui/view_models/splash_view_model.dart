import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/splash/domain/use_cases/get_start_destination.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Keeps the splash on screen while the app gets ready, and for at least
/// [minimumDisplay], so it never flashes by.
class SplashViewModel extends Cubit<SplashState> {
  SplashViewModel({
    required this._getStartDestination,
    this.minimumDisplay = defaultMinimumDisplay,
  }) : super(const SplashState.initial());

  /// Long enough for the splash to open and show the whole brand for a
  /// moment, short enough not to make anyone wait.
  static const Duration defaultMinimumDisplay = Duration(seconds: 2);

  final GetStartDestination _getStartDestination;

  /// The shortest time the splash stays on screen.
  final Duration minimumDisplay;

  /// Gets the app ready; call it again to retry after a failure.
  Future<void> start() async {
    emit(const SplashState.loading());
    final (result, _) = await (
      _getStartDestination(),
      Future<void>.delayed(minimumDisplay),
    ).wait;
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => SplashState.success(value),
      Failure(:final failure) => SplashState.failure(failure),
    });
  }
}
