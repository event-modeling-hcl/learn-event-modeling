import 'event_tags.dart';
import 'events.dart';
import 'value_objects.dart';

Map<String, Object?> encodeWorkshopEvent(WorkshopEvent event) {
  final type = workshopEventTypeName(event);
  return switch (event) {
    WorkshopStartedEvent(:final sessionId) => {'type': type, 'sessionId': sessionId.value},
    FactFoundEvent(:final sessionId, :final expert, :final phrase, :final factName) => {
      'type': type,
      'sessionId': sessionId.value,
      'expert': expert.value,
      'phrase': phrase.value,
      'factName': factName.value,
    },
    PhraseStruckEvent(:final sessionId, :final expert, :final phrase, :final eveQuestion) => {
      'type': type,
      'sessionId': sessionId.value,
      'expert': expert.value,
      'phrase': phrase.value,
      'eveQuestion': eveQuestion.value,
    },
    StageFinishedEvent(:final sessionId, :final stage) => {
      'type': type,
      'sessionId': sessionId.value,
      'stage': stage.value,
    },
    FactNoteHungEvent(:final sessionId, :final factName, :final place) => {
      'type': type,
      'sessionId': sessionId.value,
      'factName': factName.value,
      'place': place.value,
    },
    FactNoteMisplacedEvent(:final sessionId, :final factName, :final place, :final eveQuestion) => {
      'type': type,
      'sessionId': sessionId.value,
      'factName': factName.value,
      'place': place.value,
      'eveQuestion': eveQuestion.value,
    },
    QuestionAnsweredEvent(:final sessionId, :final questionId, :final option, :final eveReply) => {
      'type': type,
      'sessionId': sessionId.value,
      'questionId': questionId.value,
      'option': option.value,
      'eveReply': eveReply.value,
    },
    AnswerMissedEvent(:final sessionId, :final questionId, :final option, :final topic, :final eveQuestion) => {
      'type': type,
      'sessionId': sessionId.value,
      'questionId': questionId.value,
      'option': option.value,
      'topic': topic.value,
      'eveQuestion': eveQuestion.value,
    },
    RuleWrittenEvent(:final sessionId, :final givenCase, :final whenAction, :final thenOutcome) => {
      'type': type,
      'sessionId': sessionId.value,
      'givenCase': givenCase.value,
      'whenAction': whenAction.value,
      'thenOutcome': thenOutcome.value,
    },
    RuleAttemptRejectedEvent(
      :final sessionId,
      :final givenCase,
      :final whenAction,
      :final thenOutcome,
      :final eveQuestion,
    ) =>
      {
        'type': type,
        'sessionId': sessionId.value,
        'givenCase': givenCase.value,
        'whenAction': whenAction.value,
        'thenOutcome': thenOutcome.value,
        'eveQuestion': eveQuestion.value,
      },
    OpenQuestionHungEvent(:final sessionId, :final openQuestion) => {
      'type': type,
      'sessionId': sessionId.value,
      'openQuestion': openQuestion.value,
    },
    WorkshopRestartedEvent(:final sessionId) => {'type': type, 'sessionId': sessionId.value},
  };
}

WorkshopEvent decodeWorkshopEvent(Map<String, Object?> json) {
  final type = json['type'] as String;
  final sessionId = SessionId(json['sessionId'] as String);
  return switch (type) {
    'WorkshopStartedEvent' => WorkshopStartedEvent(sessionId: sessionId),
    'FactFoundEvent' => FactFoundEvent(
      sessionId: sessionId,
      expert: Expert(json['expert'] as String),
      phrase: Phrase(json['phrase'] as String),
      factName: FactName(json['factName'] as String),
    ),
    'PhraseStruckEvent' => PhraseStruckEvent(
      sessionId: sessionId,
      expert: Expert(json['expert'] as String),
      phrase: Phrase(json['phrase'] as String),
      eveQuestion: EveQuestion(json['eveQuestion'] as String),
    ),
    'StageFinishedEvent' => StageFinishedEvent(
      sessionId: sessionId,
      stage: Stage(json['stage'] as String),
    ),
    'FactNoteHungEvent' => FactNoteHungEvent(
      sessionId: sessionId,
      factName: FactName(json['factName'] as String),
      place: Place(json['place'] as int),
    ),
    'FactNoteMisplacedEvent' => FactNoteMisplacedEvent(
      sessionId: sessionId,
      factName: FactName(json['factName'] as String),
      place: Place(json['place'] as int),
      eveQuestion: EveQuestion(json['eveQuestion'] as String),
    ),
    'QuestionAnsweredEvent' => QuestionAnsweredEvent(
      sessionId: sessionId,
      questionId: QuestionId(json['questionId'] as String),
      option: Option(json['option'] as String),
      eveReply: EveReply(json['eveReply'] as String),
    ),
    'AnswerMissedEvent' => AnswerMissedEvent(
      sessionId: sessionId,
      questionId: QuestionId(json['questionId'] as String),
      option: Option(json['option'] as String),
      topic: Topic(json['topic'] as String),
      eveQuestion: EveQuestion(json['eveQuestion'] as String),
    ),
    'RuleWrittenEvent' => RuleWrittenEvent(
      sessionId: sessionId,
      givenCase: GivenCase(json['givenCase'] as String),
      whenAction: WhenAction(json['whenAction'] as String),
      thenOutcome: ThenOutcome(json['thenOutcome'] as String),
    ),
    'RuleAttemptRejectedEvent' => RuleAttemptRejectedEvent(
      sessionId: sessionId,
      givenCase: GivenCase(json['givenCase'] as String),
      whenAction: WhenAction(json['whenAction'] as String),
      thenOutcome: ThenOutcome(json['thenOutcome'] as String),
      eveQuestion: EveQuestion(json['eveQuestion'] as String),
    ),
    'OpenQuestionHungEvent' => OpenQuestionHungEvent(
      sessionId: sessionId,
      openQuestion: OpenQuestion(json['openQuestion'] as String),
    ),
    'WorkshopRestartedEvent' => WorkshopRestartedEvent(sessionId: sessionId),
    _ => throw FormatException('Unknown WorkshopEvent type: $type'),
  };
}
