import 'dto.dart';
import 'service.dart';

final class WorkshopResultHandler {
  const WorkshopResultHandler(this._service);

  final WorkshopResultService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    final state = await _service.query(parseWorkshopResultQuery(input));
    return WorkshopResultDto.fromState(state).toJson();
  }
}
