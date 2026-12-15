import '../../bounded_contexts/workshop/api.dart';
import 'query.dart';
import 'state.dart';

// Assumption: UI/API callers pass `'sessionId'` as a non-empty String.
WorkshopResultQuery parseWorkshopResultQuery(Map<String, Object?> input) {
  final raw = input['sessionId'];
  if (raw is! String) throw ArgumentError.value(raw, 'sessionId', 'Expected String');
  return SessionId(raw);
}

final class WorkshopResultDto {
  const WorkshopResultDto({required this.topicsToRethink, required this.modelFile});

  factory WorkshopResultDto.fromState(WorkshopResultState state) =>
      WorkshopResultDto(topicsToRethink: state.topicsToRethink, modelFile: state.modelFile);

  final List<String> topicsToRethink;
  final String modelFile;

  Map<String, Object?> toJson() => {'topicsToRethink': topicsToRethink, 'modelFile': modelFile};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkshopResultDto &&
          stringListEquals(topicsToRethink, other.topicsToRethink) &&
          modelFile == other.modelFile;

  @override
  int get hashCode => Object.hash(Object.hashAll(topicsToRethink), modelFile);
}
