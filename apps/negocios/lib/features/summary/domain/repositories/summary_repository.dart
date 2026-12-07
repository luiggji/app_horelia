import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';

/// The summary of the owner (spec 010, US-105): the database refuses the
/// other roles (FR-035) and a month out of range (`invalid_month`).
abstract interface class SummaryRepository {
  Future<Result<SalonSummary>> get(String establishmentId, SummaryMonth month);
}
