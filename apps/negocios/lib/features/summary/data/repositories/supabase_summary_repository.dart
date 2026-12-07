import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/summary/data/mappers/summary_mapper.dart';
import 'package:horelia_negocios/features/summary/data/services/summary_service.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';

/// [SummaryRepository] over a [SummaryService].
class SupabaseSummaryRepository implements SummaryRepository {
  SupabaseSummaryRepository(this._service);

  final SummaryService _service;

  @override
  Future<Result<SalonSummary>> get(
    String establishmentId,
    SummaryMonth month,
  ) => guardSupabase(
    () async => SummaryMapper.fromJson(
      await _service.get(establishmentId, month.year, month.month),
    ),
  );
}
