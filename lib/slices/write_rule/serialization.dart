import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

void registerWriteRuleSerialization(SerializationRegistry registry) {
  final codec = (encode: (Object e) => encodeWorkshopEvent(e as WorkshopEvent), decode: decodeWorkshopEvent);
  registry.register('RuleWrittenEvent', codec);
  registry.register('RuleAttemptRejectedEvent', codec);
}
