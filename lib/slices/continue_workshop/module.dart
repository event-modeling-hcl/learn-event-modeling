import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

/// Vertical slice descriptor for `continue_workshop`.
final class ContinueWorkshopSlice implements VerticalSlice {
  const ContinueWorkshopSlice();

  @override
  String get name => 'continue_workshop';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final service = ContinueWorkshopService(eventStore: context.eventStore);
    registry.register(ContinueWorkshopHandler.route, ContinueWorkshopHandler(service).handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) => registerContinueWorkshopSerialization(registry);
}
