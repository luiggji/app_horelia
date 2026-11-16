import 'dart:async';

import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:meta/meta.dart';

/// The outcome of an operation that can fail: either a [Success] with a value
/// or a [Failure] with an [AppFailure].
///
/// Repositories return `Result` instead of throwing (CLAUDE.md, section 6).
/// Use a `switch` to handle both cases:
///
/// ```dart
/// switch (result) {
///   case Success(:final value):
///     show(value);
///   case Failure(:final failure):
///     showError(failure);
/// }
/// ```
@immutable
sealed class Result<T> {
  const Result();

  /// A successful result holding [value].
  const factory Result.success(T value) = Success<T>;

  /// A failed result holding [failure].
  const factory Result.failure(AppFailure failure) = Failure<T>;

  /// Runs [body] and wraps its value in a [Success].
  ///
  /// If [body] throws, [onError] turns the error into an [AppFailure]. This is
  /// how a repository keeps exceptions from reaching the use cases.
  static Future<Result<T>> guard<T>(
    FutureOr<T> Function() body, {
    required AppFailure Function(Object error, StackTrace stackTrace) onError,
  }) async {
    try {
      return Success(await body());
    } on Object catch (error, stackTrace) {
      return Failure(onError(error, stackTrace));
    }
  }

  /// Whether this is a [Success].
  bool get isSuccess => this is Success<T>;

  /// Whether this is a [Failure].
  bool get isFailure => this is Failure<T>;

  /// The value of a [Success], or null for a [Failure].
  T? get valueOrNull => switch (this) {
    Success(:final value) => value,
    Failure() => null,
  };

  /// The failure of a [Failure], or null for a [Success].
  AppFailure? get failureOrNull => switch (this) {
    Success() => null,
    Failure(:final failure) => failure,
  };

  /// Calls [onSuccess] or [onFailure] and returns what it returns.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) => switch (this) {
    Success(:final value) => onSuccess(value),
    Failure(:final failure) => onFailure(failure),
  };

  /// Transforms the value of a [Success]; a [Failure] passes through.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Success(:final value) => Success(transform(value)),
    Failure(:final failure) => Failure(failure),
  };

  /// Chains another operation that can fail; a [Failure] passes through.
  Result<R> flatMap<R>(Result<R> Function(T value) transform) => switch (this) {
    Success(:final value) => transform(value),
    Failure(:final failure) => Failure(failure),
  };
}

/// A successful [Result].
final class Success<T> extends Result<T> {
  /// Creates a success holding [value].
  const Success(this.value);

  /// The value produced by the operation.
  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Success<T> && other.value == value;

  @override
  int get hashCode => Object.hash(Success, value);

  @override
  String toString() => 'Success($value)';
}

/// A failed [Result].
final class Failure<T> extends Result<T> {
  /// Creates a failure holding [failure].
  const Failure(this.failure);

  /// Why the operation failed.
  final AppFailure failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Failure<T> && other.failure == failure;

  @override
  int get hashCode => Object.hash(Failure, failure);

  @override
  String toString() => 'Failure($failure)';
}
