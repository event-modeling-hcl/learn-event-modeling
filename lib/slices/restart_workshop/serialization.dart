import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

void registerRestartWorkshopSerialization(SerializationRegistry registry) {
  registry.register('WorkshopRestartedEvent', (
    encode: (event) => encodeWorkshopEvent(event as WorkshopRestartedEvent),
    decode: decodeWorkshopEvent,
  ));
}
