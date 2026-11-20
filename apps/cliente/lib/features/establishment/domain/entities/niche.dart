import 'package:freezed_annotation/freezed_annotation.dart';

part 'niche.freezed.dart';

/// A type of service of the Horélia catalog (cabelo, unhas, sobrancelhas…).
/// The list is fixed by Horélia; each service of a place points to one.
@freezed
abstract class Niche with _$Niche {
  const factory Niche({
    required String id,
    required String name,

    /// Where its round photo is: an asset path or a URL.
    required String imageRef,
  }) = _Niche;
}
