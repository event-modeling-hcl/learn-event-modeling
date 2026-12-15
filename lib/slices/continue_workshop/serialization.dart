import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

/// Registers codecs for events emitted by `continue_workshop`.
void registerContinueWorkshopSerialization(SerializationRegistry registry) {
  registry.register('StageFinishedEvent', (
    encode: (event) => encodeWorkshopEvent(event as WorkshopEvent),
    decode: decodeWorkshopEvent,
  ));
}
