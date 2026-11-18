import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_core/horelia_core.dart';

part 'splash_state.freezed.dart';

@freezed
sealed class SplashState with _$SplashState {
  /// Nothing started yet.
  const factory SplashState.initial() = SplashInitial;

  /// The splash is on screen while the app gets ready.
  const factory SplashState.loading() = SplashLoading;

  /// Ready: the app goes to [destination].
  const factory SplashState.success(StartDestination destination) =
      SplashSuccess;

  /// The app could not get ready.
  const factory SplashState.failure(AppFailure failure) = SplashFailure;
}
