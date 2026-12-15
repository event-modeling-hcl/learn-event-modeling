import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'service.dart';

final class WorkshopResultSlice implements VerticalSlice {
  const WorkshopResultSlice();

  @override
  String get name => 'workshop_result';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = WorkshopResultHandler(WorkshopResultService(eventStore: context.eventStore));
    registry.register('query:workshop_result', handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) {}
}
