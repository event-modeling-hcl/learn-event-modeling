import '../../bounded_contexts/workshop/api.dart';
import 'dto.dart';
import 'errors.dart';
import 'service.dart';

final class HangFactNoteHandler {
  const HangFactNoteHandler(this._service);
  final HangFactNoteService _service;

  Future<Map<String, Object?>> call(Map<String, Object?> input) async {
    try {
      final events = await _service.aggregate.handle(parseHangFactNoteCommand(input)).toList();
      return {'ok': true, 'events': events.map(encodeWorkshopEvent).toList()};
    } on DomainError catch (error) {
      return {'ok': false, 'error': error.message};
    }
  }
}
