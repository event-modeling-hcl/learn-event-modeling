import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

final class StartWorkshopSlice implements VerticalSlice {
  const StartWorkshopSlice();

  @override
  String get name => 'start_workshop';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = StartWorkshopHandler(StartWorkshopService(eventStore: context.eventStore));
    registry.register('command:start_workshop', handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) {
    registerStartWorkshopSerialization(registry);
  }
}
