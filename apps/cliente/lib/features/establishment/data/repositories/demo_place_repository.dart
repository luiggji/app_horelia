import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [PlaceRepository] of the demonstration: the three places of the V2
/// screens, answered as the scenario of the demo panel says. In the "empty"
/// scenario a place has no services, team or reviews yet.
class DemoPlaceRepository implements PlaceRepository {
  DemoPlaceRepository(this._demo, {Iterable<Appointment> Function()? booked})
    : _booked = booked ?? (() => const <Appointment>[]);

  final DemoController _demo;

  /// The appointments in memory, which take the time of the team: the next
  /// free time of each professional comes from the same agenda.
  final Iterable<Appointment> Function() _booked;

  /// What was looked for, or `NotFoundFailure` when it is not there.
  Result<T> _found<T extends Object>(Result<T?> answer) {
    switch (answer) {
      case Failure(:final failure):
        return Failure(failure);
      case Success(:final value):
        return value == null
            ? const Failure(NotFoundFailure())
            : Success(value);
    }
  }

  bool get _empty => _demo.scenario.value == DemoScenario.empty;

  bool _isFavorite(String placeId) =>
      _demo.session.value == DemoSession.signedIn &&
      _demo.memory(DemoFavorites.new).placeIds.contains(placeId);

  @override
  Future<Result<Place>> getPlace(String slug) async {
    final answer = await _demo.respond(() => DemoPlaceProfiles.bySlug(slug));
    switch (answer) {
      case Failure(:final failure):
        return Failure(failure);
      case Success(:final value):
        if (value == null) return const Failure(NotFoundFailure());
        return Success(
          value.place(
            isFavorite: _isFavorite(value.summary.id),
            reviewed: !_empty,
          ),
        );
    }
  }

  @override
  Future<Result<List<Service>>> getServices(String placeId) => _demo
      .respondList(() => DemoPlaceProfiles.byId(placeId)?.services ?? const []);

  @override
  Future<Result<Service>> getService(String id) async {
    final answer = await _demo.respond(() {
      for (final profile in DemoPlaceProfiles.all) {
        for (final service in profile.services) {
          if (service.id == id) return service;
        }
      }
      return null;
    });
    return _found(answer);
  }

  @override
  Future<Result<List<Professional>>> getTeam(String placeId) =>
      _demo.respondList(
        () =>
            DemoPlaceProfiles.byId(placeId)
                ?.professionals(_demo.clock.nowUtc(), _booked()) ??
            const [],
      );

  @override
  Future<Result<Professional>> getProfessional(String id) async {
    final answer = await _demo.respond(() {
      final now = _demo.clock.nowUtc();
      for (final profile in DemoPlaceProfiles.all) {
        for (final member in profile.team) {
          if (member.id == id) {
            return profile.professionalOf(member, now, _booked());
          }
        }
      }
      return null;
    });
    return _found(answer);
  }

  @override
  Future<Result<PlaceReviews>> getReviews(String placeId) => _demo.respond(
    () => _empty
        ? PlaceReviews.none
        : DemoPlaceProfiles.byId(placeId)?.placeReviews(_demo.clock.nowUtc()) ??
              PlaceReviews.none,
  );
}
