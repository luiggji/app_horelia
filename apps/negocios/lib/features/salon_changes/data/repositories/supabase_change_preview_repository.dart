import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/salon_changes/data/mappers/change_preview_mapper.dart';
import 'package:horelia_negocios/features/salon_changes/data/models/change_preview_dto.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/change_preview_service.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';

/// [ChangePreviewRepository] over a [ChangePreviewService] (Supabase, or
/// the demonstration shaped by the same contract), through
/// `guardSupabase`.
class SupabaseChangePreviewRepository implements ChangePreviewRepository {
  SupabaseChangePreviewRepository(this._service);

  final ChangePreviewService _service;

  @override
  Future<Result<ChangePreview>> preview(
    String establishmentId,
    ScheduleChange change,
  ) => guardSupabase(
    () async => ChangePreviewMapper.preview(
      ChangePreviewDto.fromJson(
        await _service.previewSalonChange(
          establishmentId,
          ChangePreviewMapper.change(change),
        ),
      ),
      change.kind,
    ),
  );
}
