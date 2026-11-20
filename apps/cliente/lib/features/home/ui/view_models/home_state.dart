import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_core/horelia_core.dart';

part 'home_state.freezed.dart';

@freezed
sealed class HomeState with _$HomeState {
  /// Before the first load.
  const factory HomeState.initial() = HomeInitial;

  /// Loading Início.
  const factory HomeState.loading() = HomeLoading;

  /// Início, with places nearby.
  const factory HomeState.success(HomeFeed feed) = HomeSuccess;

  /// Início, but no place nearby yet.
  const factory HomeState.empty(HomeFeed feed) = HomeEmpty;

  /// Início could not load.
  const factory HomeState.failure(AppFailure failure) = HomeFailure;
}
