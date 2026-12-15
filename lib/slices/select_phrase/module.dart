import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

final class SelectPhraseSlice implements VerticalSlice {
  const SelectPhraseSlice();
  @override
  String get name => 'select_phrase';
  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = SelectPhraseHandler(SelectPhraseService(eventStore: context.eventStore));
    registry.register('command:select_phrase', handler.handleInput);
  }

  @override
  void registerSerialization(SerializationRegistry registry) => registerSelectPhraseSerialization(registry);
}
