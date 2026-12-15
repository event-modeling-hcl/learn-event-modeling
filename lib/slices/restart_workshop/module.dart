import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

final class RestartWorkshopSlice implements VerticalSlice {
  const RestartWorkshopSlice();

  @override
  String get name => 'restart_workshop';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = RestartWorkshopHandler(RestartWorkshopService(eventStore: context.eventStore));
    registry.register(RestartWorkshopHandler.route, handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) => registerRestartWorkshopSerialization(registry);
}
