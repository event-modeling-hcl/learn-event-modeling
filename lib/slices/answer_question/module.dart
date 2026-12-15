import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

final class AnswerQuestionSlice implements VerticalSlice {
  const AnswerQuestionSlice();
  @override
  String get name => 'answer_question';
  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = AnswerQuestionHandler(AnswerQuestionService(eventStore: context.eventStore));
    registry.register(AnswerQuestionHandler.route, handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) => registerAnswerQuestionSerialization(registry);
}
