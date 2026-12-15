import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'service.dart';

final class CurrentQuestionSlice implements VerticalSlice {
  const CurrentQuestionSlice();

  @override
  String get name => 'current_question';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = CurrentQuestionHandler(CurrentQuestionService(eventStore: context.eventStore));
    registry.register('query:current_question', handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) {}
}
