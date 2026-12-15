import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'service.dart';

final class WallSlice implements VerticalSlice {
  const WallSlice();

  @override
  String get name => 'wall';

  @override
  void registerApi(ApiRegistry registry, AppContext context) {
    final handler = WallHandler(WallService(eventStore: context.eventStore));
    registry.register('query:wall', handler.handle);
  }

  @override
  void registerSerialization(SerializationRegistry registry) {}
}
