import '../../bounded_contexts/workshop/api.dart';
import 'dto.dart';
import 'errors.dart';
import 'service.dart';

sealed class RestartWorkshopResult {
  const RestartWorkshopResult();
}

final class RestartWorkshopAccepted extends RestartWorkshopResult {
  const RestartWorkshopAccepted(this.events);
  final List<WorkshopEvent> events;
}

final class RestartWorkshopRejected extends RestartWorkshopResult {
  const RestartWorkshopRejected(this.message);
  final String message;
}

final class RestartWorkshopHandler {
  const RestartWorkshopHandler(this._service);

  static const route = 'command:restart_workshop';
  final RestartWorkshopService _service;

  Future<RestartWorkshopResult> handle(Map<String, Object?> input) async {
    try {
      final command = parseRestartWorkshopCommand(input);
      return RestartWorkshopAccepted(await _service.aggregate.handle(command).toList());
    } on DomainError catch (e) {
      return RestartWorkshopRejected(e.message);
    } on FormatException catch (e) {
      return RestartWorkshopRejected(e.message);
    } on ArgumentError catch (e) {
      return RestartWorkshopRejected('${e.message}');
    }
  }
}
