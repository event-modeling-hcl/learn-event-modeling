import '../../bounded_contexts/workshop/api.dart';
import 'dto.dart';
import 'errors.dart';
import 'service.dart';

/// Handles the `command:hang_open_question` boundary request for actor `learner`.
final class HangOpenQuestionHandler {
  const HangOpenQuestionHandler(this._service);

  static const route = 'command:hang_open_question';

  final HangOpenQuestionService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    try {
      final command = parseHangOpenQuestionCommand(input);
      final events = await _service.aggregate.handle(command).toList();
      return {'ok': true, 'events': events.map(encodeWorkshopEvent).toList()};
    } on DomainError catch (error) {
      return {'ok': false, 'error': error.message};
    } on FormatException catch (error) {
      return {'ok': false, 'error': error.message};
    } on ArgumentError catch (error) {
      return {'ok': false, 'error': '${error.message ?? error}'};
    }
  }
}
