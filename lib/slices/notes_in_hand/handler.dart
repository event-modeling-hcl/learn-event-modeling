import 'dto.dart';
import 'service.dart';

final class NotesInHandHandler {
  const NotesInHandHandler(this._service);

  final NotesInHandService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    final state = await _service.query(parseNotesInHandQuery(input));
    return encodeNotesInHandDto(state);
  }
}
