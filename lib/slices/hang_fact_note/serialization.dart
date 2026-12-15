import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

void registerHangFactNoteSerialization(SerializationRegistry registry) {
  final codec = (
    encode: (Object event) => encodeWorkshopEvent(event as WorkshopEvent),
    decode: (Map<String, Object?> json) => decodeWorkshopEvent(json),
  );
  registry.register('FactNoteHungEvent', codec);
  registry.register('FactNoteMisplacedEvent', codec);
}
