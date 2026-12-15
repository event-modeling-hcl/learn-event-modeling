import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

void registerStartWorkshopSerialization(SerializationRegistry registry) {
  registry.register('WorkshopStartedEvent', (
    encode: (event) => encodeWorkshopEvent(event as WorkshopEvent),
    decode: decodeWorkshopEvent,
  ));
}
