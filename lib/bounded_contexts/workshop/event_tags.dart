import 'events.dart';

typedef EventTag = ({String tag, String value});

String workshopEventTypeName(WorkshopEvent event) {
  return switch (event) {
    WorkshopStartedEvent() => 'WorkshopStartedEvent',
    FactFoundEvent() => 'FactFoundEvent',
    PhraseStruckEvent() => 'PhraseStruckEvent',
    StageFinishedEvent() => 'StageFinishedEvent',
    FactNoteHungEvent() => 'FactNoteHungEvent',
    FactNoteMisplacedEvent() => 'FactNoteMisplacedEvent',
    QuestionAnsweredEvent() => 'QuestionAnsweredEvent',
    AnswerMissedEvent() => 'AnswerMissedEvent',
    RuleWrittenEvent() => 'RuleWrittenEvent',
    RuleAttemptRejectedEvent() => 'RuleAttemptRejectedEvent',
    OpenQuestionHungEvent() => 'OpenQuestionHungEvent',
    WorkshopRestartedEvent() => 'WorkshopRestartedEvent',
  };
}

List<EventTag> workshopEventTags(WorkshopEvent event) {
  return [(tag: 'sessionId', value: event.sessionId.value)];
}
