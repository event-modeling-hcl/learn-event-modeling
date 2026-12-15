final class WorkshopResultState {
  const WorkshopResultState({
    this.topicsToRethink = const [],
    required this.modelFile,
    this.recordedTopics = const [],
    this.finished = false,
  });

  final List<String> topicsToRethink;
  final String modelFile;
  final List<String> recordedTopics;
  final bool finished;

  WorkshopResultState copyWith({
    List<String>? topicsToRethink,
    String? modelFile,
    List<String>? recordedTopics,
    bool? finished,
  }) => WorkshopResultState(
    topicsToRethink: topicsToRethink ?? this.topicsToRethink,
    modelFile: modelFile ?? this.modelFile,
    recordedTopics: recordedTopics ?? this.recordedTopics,
    finished: finished ?? this.finished,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkshopResultState &&
          stringListEquals(topicsToRethink, other.topicsToRethink) &&
          modelFile == other.modelFile;

  @override
  int get hashCode => Object.hash(Object.hashAll(topicsToRethink), modelFile);
}

bool stringListEquals(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
