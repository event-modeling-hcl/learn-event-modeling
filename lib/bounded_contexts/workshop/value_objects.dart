/// Shared value objects of the `workshop` bounded context.
library;

extension type const SessionId._(String value) {
  factory SessionId(String raw) {
    if (raw.isEmpty) throw ArgumentError('SessionId cannot be empty');
    return SessionId._(raw);
  }
}

extension type const Expert._(String value) {
  factory Expert(String raw) => Expert._(raw);
}

extension type const Phrase._(String value) {
  factory Phrase(String raw) => Phrase._(raw);
}

extension type const FactName._(String value) {
  factory FactName(String raw) => FactName._(raw);
}

extension type const Place._(int value) {
  factory Place(int raw) => Place._(raw);
}

extension type const QuestionId._(String value) {
  factory QuestionId(String raw) => QuestionId._(raw);
}

extension type const Option._(String value) {
  factory Option(String raw) => Option._(raw);
}

extension type const Topic._(String value) {
  factory Topic(String raw) => Topic._(raw);
}

extension type const EveQuestion._(String value) {
  factory EveQuestion(String raw) => EveQuestion._(raw);
}

extension type const EveReply._(String value) {
  factory EveReply(String raw) => EveReply._(raw);
}

extension type const GivenCase._(String value) {
  factory GivenCase(String raw) => GivenCase._(raw);
}

extension type const WhenAction._(String value) {
  factory WhenAction(String raw) => WhenAction._(raw);
}

extension type const ThenOutcome._(String value) {
  factory ThenOutcome(String raw) => ThenOutcome._(raw);
}

extension type const OpenQuestion._(String value) {
  factory OpenQuestion(String raw) => OpenQuestion._(raw);
}

extension type const Stage._(String value) {
  factory Stage(String raw) => Stage._(raw);
}

extension type const StepName._(String value) {
  factory StepName(String raw) => StepName._(raw);
}

final class HeardPhrase {
  const HeardPhrase({
    required this.phrase,
    this.factName,
    required this.struck,
  });

  final String phrase;
  final String? factName;
  final bool struck;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HeardPhrase && phrase == other.phrase && factName == other.factName && struck == other.struck;
  }

  @override
  int get hashCode => Object.hash(phrase, factName, struck);

  @override
  String toString() => 'HeardPhrase(phrase: $phrase, factName: $factName, struck: $struck)';
}

final class WallPlace {
  const WallPlace({
    required this.place,
    this.factName,
    this.decisionName,
    this.decisionActor,
    this.listName,
  });

  final int place;
  final String? factName;
  final String? decisionName;
  final String? decisionActor;
  final String? listName;

  WallPlace copyWith({
    String? factName,
    String? decisionName,
    String? decisionActor,
    String? listName,
  }) {
    return WallPlace(
      place: place,
      factName: factName ?? this.factName,
      decisionName: decisionName ?? this.decisionName,
      decisionActor: decisionActor ?? this.decisionActor,
      listName: listName ?? this.listName,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WallPlace &&
            place == other.place &&
            factName == other.factName &&
            decisionName == other.decisionName &&
            decisionActor == other.decisionActor &&
            listName == other.listName;
  }

  @override
  int get hashCode => Object.hash(place, factName, decisionName, decisionActor, listName);

  @override
  String toString() =>
      'WallPlace(place: $place, factName: $factName, decisionName: $decisionName, decisionActor: $decisionActor, listName: $listName)';
}
