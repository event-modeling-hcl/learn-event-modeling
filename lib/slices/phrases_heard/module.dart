import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'service.dart';

final class PhrasesHeardSlice implements VerticalSlice {
  const PhrasesHeardSlice();

  @override
  String get name => 'phrases_heard';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = PhrasesHeardHandler(PhrasesHeardService(eventStore: context.eventStore));
    registry.register('query:phrases_heard', handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) {}
}
