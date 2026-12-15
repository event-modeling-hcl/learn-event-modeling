import '../../bounded_contexts/workshop/api.dart';
import '../../composition/vertical_slice.dart';

void registerAnswerQuestionSerialization(SerializationRegistry registry) {
  final codec = (
    encode: (Object e) => encodeWorkshopEvent(e as WorkshopEvent),
    decode: (Map<String, Object?> json) => decodeWorkshopEvent(json),
  );
  registry.register('QuestionAnsweredEvent', codec);
  registry.register('AnswerMissedEvent', codec);
}
