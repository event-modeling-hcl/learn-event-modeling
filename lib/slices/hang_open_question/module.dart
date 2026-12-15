import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

final class HangOpenQuestionSlice implements VerticalSlice {
  const HangOpenQuestionSlice();

  @override
  String get name => 'hang_open_question';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = HangOpenQuestionHandler(HangOpenQuestionService(eventStore: context.eventStore));
    registry.register(HangOpenQuestionHandler.route, handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) => registerHangOpenQuestionSerialization(registry);
}
