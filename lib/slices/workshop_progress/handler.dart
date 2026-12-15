import 'dto.dart';
import 'service.dart';

final class WorkshopProgressHandler {
  const WorkshopProgressHandler(this._service);

  final WorkshopProgressService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    final state = await _service.query(parseWorkshopProgressQuery(input));
    return encodeWorkshopProgressState(state);
  }
}
