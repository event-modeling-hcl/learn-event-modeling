import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

void registerHangOpenQuestionSerialization(SerializationRegistry registry) {
  registry.register(
    'OpenQuestionHungEvent',
    (encode: (event) => encodeWorkshopEvent(event as OpenQuestionHungEvent), decode: decodeWorkshopEvent),
  );
}
