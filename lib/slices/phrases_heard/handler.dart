import 'dto.dart';
import 'service.dart';

final class PhrasesHeardHandler {
  const PhrasesHeardHandler(this._service);

  final PhrasesHeardService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    final state = await _service.query(parsePhrasesHeardQuery(input));
    return PhrasesHeardDto.fromState(state).toJson();
  }
}
