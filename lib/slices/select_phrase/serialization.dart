import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

void registerSelectPhraseSerialization(SerializationRegistry registry) {
  final codec = (encode: (Object event) => encodeWorkshopEvent(event as WorkshopEvent), decode: decodeWorkshopEvent);
  registry.register('FactFoundEvent', codec);
  registry.register('PhraseStruckEvent', codec);
}
