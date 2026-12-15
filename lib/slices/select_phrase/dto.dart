import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';

final class SelectPhraseDto {
  const SelectPhraseDto({required this.sessionId, required this.expert, required this.phrase});
  factory SelectPhraseDto.fromJson(Map<String, Object?> json) => switch (json) {
    {'sessionId': final String s, 'expert': final String e, 'phrase': final String p} => SelectPhraseDto(
      sessionId: s,
      expert: e,
      phrase: p,
    ),
    _ => throw const FormatException('Expected string fields: sessionId, expert, phrase'),
  };
  final String sessionId;
  final String expert;
  final String phrase;
  SelectPhraseCommand toCommand() =>
      SelectPhraseCommand(sessionId: SessionId(sessionId), expert: Expert(expert), phrase: Phrase(phrase));
}
