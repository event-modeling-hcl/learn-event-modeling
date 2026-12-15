import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'service.dart';

final class WorkshopProgressSlice implements VerticalSlice {
  const WorkshopProgressSlice();

  @override
  String get name => 'workshop_progress';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = WorkshopProgressHandler(WorkshopProgressService(eventStore: context.eventStore));
    registry.register('query:workshop_progress', handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) {}
}
