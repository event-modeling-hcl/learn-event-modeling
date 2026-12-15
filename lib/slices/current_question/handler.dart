import 'dto.dart';
import 'service.dart';

final class CurrentQuestionHandler {
  const CurrentQuestionHandler(this._service);

  final CurrentQuestionService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    final state = await _service.query(parseCurrentQuestionQuery(input));
    return CurrentQuestionDto.fromState(state).toJson();
  }
}
