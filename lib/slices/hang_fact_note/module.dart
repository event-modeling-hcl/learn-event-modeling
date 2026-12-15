import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

final class HangFactNoteSlice implements VerticalSlice {
  const HangFactNoteSlice();

  @override
  String get name => 'hang_fact_note';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = HangFactNoteHandler(HangFactNoteService(eventStore: context.eventStore));
    registry.register('command:hang_fact_note', handler.call);
  }

  @override
  void registerSerialization(SerializationRegistry registry) => registerHangFactNoteSerialization(registry);
}
