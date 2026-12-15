import '../../bounded_contexts/workshop/api.dart';
import 'dto.dart';
import 'errors.dart';
import 'service.dart';

final class AnswerQuestionHandler {
  const AnswerQuestionHandler(this._service);
  static const route = 'command:answer_question';
  final AnswerQuestionService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    try {
      final events = await _service.aggregate.handle(parseAnswerQuestionCommand(input)).toList();
      return {'ok': true, 'events': events.map(encodeWorkshopEvent).toList()};
    } on AnswerQuestionError catch (e) {
      return {'ok': false, 'error': e.runtimeType.toString(), 'message': e.message};
    } on FormatException catch (e) {
      return {'ok': false, 'error': 'InvalidInput', 'message': e.message};
    }
  }
}
