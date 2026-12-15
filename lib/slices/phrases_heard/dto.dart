import '../../bounded_contexts/workshop/api.dart';
import 'query.dart';
import 'state.dart';

// Assumption: UI/API callers pass 'sessionId' and 'expert' as non-empty String values.
PhrasesHeardQuery parsePhrasesHeardQuery(Map<String, Object?> input) {
  final sessionId = input['sessionId'];
  if (sessionId is! String) throw ArgumentError.value(sessionId, 'sessionId', 'Expected String');
  final expert = input['expert'];
  if (expert is! String || expert.isEmpty) throw ArgumentError.value(expert, 'expert', 'Expected non-empty String');
  return PhrasesHeardQuery(sessionId: SessionId(sessionId), expert: Expert(expert));
}

/// Screen DTO for `talk_highlights` encoding [PhrasesHeardState].
final class PhrasesHeardDto {
  const PhrasesHeardDto({required this.expert, required this.heard, required this.hiddenFactCount});

  factory PhrasesHeardDto.fromState(PhrasesHeardState s) =>
      PhrasesHeardDto(expert: s.expert.value, heard: s.heard, hiddenFactCount: s.hiddenFactCount);

  final String expert;
  final List<HeardPhrase> heard;
  final int hiddenFactCount;

  Map<String, Object?> toJson() => {
    'expert': expert,
    'heard': [
      for (final h in heard) {'phrase': h.phrase, if (h.factName != null) 'factName': h.factName, 'struck': h.struck},
    ],
    'hiddenFactCount': hiddenFactCount,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhrasesHeardDto &&
          expert == other.expert &&
          hiddenFactCount == other.hiddenFactCount &&
          heard.length == other.heard.length &&
          List.generate(heard.length, (i) => heard[i] == other.heard[i]).every((ok) => ok);

  @override
  int get hashCode => Object.hash(PhrasesHeardDto, expert, Object.hashAll(heard), hiddenFactCount);
}
