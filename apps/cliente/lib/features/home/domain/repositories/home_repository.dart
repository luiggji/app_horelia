import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_core/horelia_core.dart';

/// What Início shows (spec 002, contracts/repositories.md).
abstract interface class HomeRepository {
  /// The feed of the current session: with her appointments for a client
  /// with an account, and only the catalog and the places for a guest.
  Future<Result<HomeFeed>> getHome();
}
