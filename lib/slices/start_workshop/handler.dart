import '../../bounded_contexts/workshop/api.dart';
import 'dto.dart';
import 'service.dart';

final class StartWorkshopHandler {
  const StartWorkshopHandler(this._service);

  final StartWorkshopService _service;

  Future<List<WorkshopEvent>> handle(Map<String, Object?> input) => _service.handle(parseStartWorkshopCommand(input));
}
