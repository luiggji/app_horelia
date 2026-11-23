import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

/// The profile of a place and what it holds (spec 002,
/// contracts/repositories.md). What does not exist answers
/// `NotFoundFailure`.
abstract interface class PlaceRepository {
  /// The place at `/places/<slug>`.
  Future<Result<Place>> getPlace(String slug);

  /// Its services, in the order the place shows them.
  Future<Result<List<Service>>> getServices(String placeId);

  /// One service, with its options and extras.
  Future<Result<Service>> getService(String id);

  /// Who attends there.
  Future<Result<List<Professional>>> getTeam(String placeId);

  /// One professional, with her portfolio.
  Future<Result<Professional>> getProfessional(String id);

  /// Its reviews, newest first, with their summary. A place nobody reviewed
  /// answers an empty [PlaceReviews], not a failure.
  Future<Result<PlaceReviews>> getReviews(String placeId);
}
