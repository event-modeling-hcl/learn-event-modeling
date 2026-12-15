import 'value_objects.dart';

/// Domain events of the `workshop` bounded context.
sealed class WorkshopEvent {
  const WorkshopEvent();

  SessionId get sessionId;
}

final class WorkshopStartedEvent extends WorkshopEvent {
  const WorkshopStartedEvent({required this.sessionId});

  @override
  final SessionId sessionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is WorkshopStartedEvent && sessionId == other.sessionId;

  @override
  int get hashCode => Object.hash(WorkshopStartedEvent, sessionId);

  @override
  String toString() => 'WorkshopStartedEvent(sessionId: $sessionId)';
}

final class FactFoundEvent extends WorkshopEvent {
  const FactFoundEvent({
    required this.sessionId,
    required this.expert,
    required this.phrase,
    required this.factName,
  });

  @override
  final SessionId sessionId;
  final Expert expert;
  final Phrase phrase;
  final FactName factName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FactFoundEvent &&
          sessionId == other.sessionId &&
          expert == other.expert &&
          phrase == other.phrase &&
          factName == other.factName;

  @override
  int get hashCode => Object.hash(FactFoundEvent, sessionId, expert, phrase, factName);

  @override
  String toString() => 'FactFoundEvent(sessionId: $sessionId, expert: $expert, phrase: $phrase, factName: $factName)';
}

final class PhraseStruckEvent extends WorkshopEvent {
  const PhraseStruckEvent({
    required this.sessionId,
    required this.expert,
    required this.phrase,
    required this.eveQuestion,
  });

  @override
  final SessionId sessionId;
  final Expert expert;
  final Phrase phrase;
  final EveQuestion eveQuestion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhraseStruckEvent &&
          sessionId == other.sessionId &&
          expert == other.expert &&
          phrase == other.phrase &&
          eveQuestion == other.eveQuestion;

  @override
  int get hashCode => Object.hash(PhraseStruckEvent, sessionId, expert, phrase, eveQuestion);

  @override
  String toString() =>
      'PhraseStruckEvent(sessionId: $sessionId, expert: $expert, phrase: $phrase, eveQuestion: $eveQuestion)';
}

final class StageFinishedEvent extends WorkshopEvent {
  const StageFinishedEvent({required this.sessionId, required this.stage});

  @override
  final SessionId sessionId;
  final Stage stage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is StageFinishedEvent && sessionId == other.sessionId && stage == other.stage;

  @override
  int get hashCode => Object.hash(StageFinishedEvent, sessionId, stage);

  @override
  String toString() => 'StageFinishedEvent(sessionId: $sessionId, stage: $stage)';
}

final class FactNoteHungEvent extends WorkshopEvent {
  const FactNoteHungEvent({
    required this.sessionId,
    required this.factName,
    required this.place,
  });

  @override
  final SessionId sessionId;
  final FactName factName;
  final Place place;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FactNoteHungEvent && sessionId == other.sessionId && factName == other.factName && place == other.place;

  @override
  int get hashCode => Object.hash(FactNoteHungEvent, sessionId, factName, place);

  @override
  String toString() => 'FactNoteHungEvent(sessionId: $sessionId, factName: $factName, place: $place)';
}

final class FactNoteMisplacedEvent extends WorkshopEvent {
  const FactNoteMisplacedEvent({
    required this.sessionId,
    required this.factName,
    required this.place,
    required this.eveQuestion,
  });

  @override
  final SessionId sessionId;
  final FactName factName;
  final Place place;
  final EveQuestion eveQuestion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FactNoteMisplacedEvent &&
          sessionId == other.sessionId &&
          factName == other.factName &&
          place == other.place &&
          eveQuestion == other.eveQuestion;

  @override
  int get hashCode => Object.hash(FactNoteMisplacedEvent, sessionId, factName, place, eveQuestion);

  @override
  String toString() =>
      'FactNoteMisplacedEvent(sessionId: $sessionId, factName: $factName, place: $place, eveQuestion: $eveQuestion)';
}

final class QuestionAnsweredEvent extends WorkshopEvent {
  const QuestionAnsweredEvent({
    required this.sessionId,
    required this.questionId,
    required this.option,
    required this.eveReply,
  });

  @override
  final SessionId sessionId;
  final QuestionId questionId;
  final Option option;
  final EveReply eveReply;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestionAnsweredEvent &&
          sessionId == other.sessionId &&
          questionId == other.questionId &&
          option == other.option &&
          eveReply == other.eveReply;

  @override
  int get hashCode => Object.hash(QuestionAnsweredEvent, sessionId, questionId, option, eveReply);

  @override
  String toString() =>
      'QuestionAnsweredEvent(sessionId: $sessionId, questionId: $questionId, option: $option, eveReply: $eveReply)';
}

final class AnswerMissedEvent extends WorkshopEvent {
  const AnswerMissedEvent({
    required this.sessionId,
    required this.questionId,
    required this.option,
    required this.topic,
    required this.eveQuestion,
  });

  @override
  final SessionId sessionId;
  final QuestionId questionId;
  final Option option;
  final Topic topic;
  final EveQuestion eveQuestion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AnswerMissedEvent &&
          sessionId == other.sessionId &&
          questionId == other.questionId &&
          option == other.option &&
          topic == other.topic &&
          eveQuestion == other.eveQuestion;

  @override
  int get hashCode => Object.hash(AnswerMissedEvent, sessionId, questionId, option, topic, eveQuestion);

  @override
  String toString() =>
      'AnswerMissedEvent(sessionId: $sessionId, questionId: $questionId, option: $option, topic: $topic, eveQuestion: $eveQuestion)';
}

final class RuleWrittenEvent extends WorkshopEvent {
  const RuleWrittenEvent({
    required this.sessionId,
    required this.givenCase,
    required this.whenAction,
    required this.thenOutcome,
  });

  @override
  final SessionId sessionId;
  final GivenCase givenCase;
  final WhenAction whenAction;
  final ThenOutcome thenOutcome;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RuleWrittenEvent &&
          sessionId == other.sessionId &&
          givenCase == other.givenCase &&
          whenAction == other.whenAction &&
          thenOutcome == other.thenOutcome;

  @override
  int get hashCode => Object.hash(RuleWrittenEvent, sessionId, givenCase, whenAction, thenOutcome);

  @override
  String toString() =>
      'RuleWrittenEvent(sessionId: $sessionId, givenCase: $givenCase, whenAction: $whenAction, thenOutcome: $thenOutcome)';
}

final class RuleAttemptRejectedEvent extends WorkshopEvent {
  const RuleAttemptRejectedEvent({
    required this.sessionId,
    required this.givenCase,
    required this.whenAction,
    required this.thenOutcome,
    required this.eveQuestion,
  });

  @override
  final SessionId sessionId;
  final GivenCase givenCase;
  final WhenAction whenAction;
  final ThenOutcome thenOutcome;
  final EveQuestion eveQuestion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RuleAttemptRejectedEvent &&
          sessionId == other.sessionId &&
          givenCase == other.givenCase &&
          whenAction == other.whenAction &&
          thenOutcome == other.thenOutcome &&
          eveQuestion == other.eveQuestion;

  @override
  int get hashCode => Object.hash(RuleAttemptRejectedEvent, sessionId, givenCase, whenAction, thenOutcome, eveQuestion);

  @override
  String toString() =>
      'RuleAttemptRejectedEvent(sessionId: $sessionId, givenCase: $givenCase, whenAction: $whenAction, thenOutcome: $thenOutcome, eveQuestion: $eveQuestion)';
}

final class OpenQuestionHungEvent extends WorkshopEvent {
  const OpenQuestionHungEvent({required this.sessionId, required this.openQuestion});

  @override
  final SessionId sessionId;
  final OpenQuestion openQuestion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OpenQuestionHungEvent && sessionId == other.sessionId && openQuestion == other.openQuestion;

  @override
  int get hashCode => Object.hash(OpenQuestionHungEvent, sessionId, openQuestion);

  @override
  String toString() => 'OpenQuestionHungEvent(sessionId: $sessionId, openQuestion: $openQuestion)';
}

final class WorkshopRestartedEvent extends WorkshopEvent {
  const WorkshopRestartedEvent({required this.sessionId});

  @override
  final SessionId sessionId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is WorkshopRestartedEvent && sessionId == other.sessionId;

  @override
  int get hashCode => Object.hash(WorkshopRestartedEvent, sessionId);

  @override
  String toString() => 'WorkshopRestartedEvent(sessionId: $sessionId)';
}
