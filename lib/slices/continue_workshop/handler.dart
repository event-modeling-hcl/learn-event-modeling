import '../../bounded_contexts/workshop/api.dart';
import 'dto.dart';
import 'errors.dart';
import 'service.dart';

/// Boundary handler for `command:continue_workshop`.
final class ContinueWorkshopHandler {
  const ContinueWorkshopHandler(this._service);

  static const String route = 'command:continue_workshop';
  final ContinueWorkshopService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    try {
      final events = await _service.aggregate.handle(parseContinueWorkshopCommand(input)).toList();
      return {
        'ok': true,
        'events': [for (final event in events) encodeWorkshopEvent(event)],
      };
    } on ContinueWorkshopError catch (error) {
      return {'ok': false, 'error': error.message};
    } on FormatException catch (error) {
      return {'ok': false, 'error': error.message};
    } on ArgumentError catch (error) {
      return {'ok': false, 'error': '${error.message}'};
    }
  }
}
