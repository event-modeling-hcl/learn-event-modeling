import '../../bounded_contexts/workshop/api.dart';

/// Read-model state for phrases heard from an expert and remaining hidden facts.
final class PhrasesHeardState {
  const PhrasesHeardState({required this.expert, required this.heard, required this.hiddenFactCount});

  final Expert expert;
  final List<HeardPhrase> heard;
  final int hiddenFactCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhrasesHeardState &&
          expert == other.expert &&
          hiddenFactCount == other.hiddenFactCount &&
          heard.length == other.heard.length &&
          List.generate(heard.length, (i) => heard[i] == other.heard[i]).every((ok) => ok);

  @override
  int get hashCode => Object.hash(PhrasesHeardState, expert, Object.hashAll(heard), hiddenFactCount);

  @override
  String toString() => 'PhrasesHeardState(expert: $expert, heard: $heard, hiddenFactCount: $hiddenFactCount)';
}
