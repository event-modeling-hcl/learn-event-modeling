import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'service.dart';

final class NotesInHandSlice implements VerticalSlice {
  const NotesInHandSlice();

  @override
  String get name => 'notes_in_hand';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = NotesInHandHandler(NotesInHandService(eventStore: context.eventStore));
    registry.register('query:notes_in_hand', handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) {}
}
