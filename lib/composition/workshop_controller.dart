import 'dart:convert';

import '../bounded_contexts/workshop/api.dart';
import '../platform/event_store/event_store.dart';
import '../platform/event_store/in_memory_event_store.dart';
import '../platform/event_store/json_event_store.dart';
import '../slices/answer_question/command.dart';
import '../slices/answer_question/errors.dart';
import '../slices/answer_question/service.dart';
import '../slices/continue_workshop/command.dart';
import '../slices/continue_workshop/service.dart';
import '../slices/current_question/service.dart';
import '../slices/current_question/state.dart';
import '../slices/hang_fact_note/command.dart';
import '../slices/hang_fact_note/errors.dart' as hang_errors;
import '../slices/hang_fact_note/service.dart';
import '../slices/hang_open_question/command.dart';
import '../slices/hang_open_question/service.dart';
import '../slices/notes_in_hand/service.dart';
import '../slices/notes_in_hand/state.dart';
import '../slices/phrases_heard/query.dart';
import '../slices/phrases_heard/service.dart';
import '../slices/phrases_heard/state.dart';
import '../slices/restart_workshop/command.dart';
import '../slices/restart_workshop/service.dart';
import '../slices/select_phrase/command.dart';
import '../slices/select_phrase/errors.dart';
import '../slices/select_phrase/service.dart';
import '../slices/start_workshop/command.dart';
import '../slices/start_workshop/service.dart';
import '../slices/wall/service.dart';
import '../slices/wall/state.dart';
import '../slices/workshop_progress/service.dart';
import '../slices/workshop_progress/state.dart';
import '../slices/workshop_progress/view.dart';
import '../slices/workshop_result/service.dart';
import '../slices/workshop_result/state.dart';
import '../slices/workshop_result/view.dart';
import '../slices/write_rule/command.dart';
import '../slices/write_rule/errors.dart' as rule_errors;
import '../slices/write_rule/service.dart';
import 'slice_registry.dart';
import 'vertical_slice.dart';

/// Snapshot of all six read models plus current session stage for the UI.
final class WorkshopSnapshot {
  const WorkshopSnapshot({
    this.activeSessionId,
    this.stage,
    required this.progress,
    required this.rosaPhrases,
    required this.idrisPhrases,
    required this.notesInHand,
    required this.wall,
    required this.currentQuestion,
    required this.result,
    this.lastAnsweredQuestionId,
    this.lastEveReply,
    this.eventLog = const [],
    this.rawJson = '[]',
  });

  final SessionId? activeSessionId;
  final SessionLifecycleState? stage;
  final WorkshopProgressState progress;
  final PhrasesHeardState rosaPhrases;
  final PhrasesHeardState idrisPhrases;
  final NotesInHandState notesInHand;
  final WallState wall;
  final CurrentQuestionState currentQuestion;
  final WorkshopResultState result;
  final String? lastAnsweredQuestionId;
  final String? lastEveReply;
  final List<WorkshopEvent> eventLog;
  final String rawJson;
}

/// Application facade wiring all 14 vertical slices to one [EventStore].
final class WorkshopController {
  WorkshopController({required this.eventStore})
    : apiRegistry = ApiRegistry(),
      serializationRegistry = SerializationRegistry(),
      _startWorkshop = StartWorkshopService(eventStore: eventStore),
      _selectPhrase = SelectPhraseService(eventStore: eventStore),
      _continueWorkshop = ContinueWorkshopService(eventStore: eventStore),
      _hangFactNote = HangFactNoteService(eventStore: eventStore),
      _answerQuestion = AnswerQuestionService(eventStore: eventStore),
      _writeRule = WriteRuleService(eventStore: eventStore),
      _hangOpenQuestion = HangOpenQuestionService(eventStore: eventStore),
      _restartWorkshop = RestartWorkshopService(eventStore: eventStore),
      _progressService = WorkshopProgressService(eventStore: eventStore),
      _phrasesHeardService = PhrasesHeardService(eventStore: eventStore),
      _notesInHandService = NotesInHandService(eventStore: eventStore),
      _wallService = WallService(eventStore: eventStore),
      _currentQuestionService = CurrentQuestionService(eventStore: eventStore),
      _resultService = WorkshopResultService(eventStore: eventStore) {
    final context = AppContext(eventStore: eventStore);
    for (final slice in buildSliceRegistry()) {
      slice.registerApi(apiRegistry, context);
      slice.registerSerialization(serializationRegistry);
    }
  }

  final EventStore eventStore;
  final ApiRegistry apiRegistry;
  final SerializationRegistry serializationRegistry;

  final StartWorkshopService _startWorkshop;
  final SelectPhraseService _selectPhrase;
  final ContinueWorkshopService _continueWorkshop;
  final HangFactNoteService _hangFactNote;
  final AnswerQuestionService _answerQuestion;
  final WriteRuleService _writeRule;
  final HangOpenQuestionService _hangOpenQuestion;
  final RestartWorkshopService _restartWorkshop;

  final WorkshopProgressService _progressService;
  final PhrasesHeardService _phrasesHeardService;
  final NotesInHandService _notesInHandService;
  final WallService _wallService;
  final CurrentQuestionService _currentQuestionService;
  final WorkshopResultService _resultService;

  List<WorkshopEvent> _allWorkshopEvents() {
    final raw = switch (eventStore) {
      JsonEventStore(:final events) => events,
      InMemoryEventStore(:final events) => events,
      _ => const <Object>[],
    };
    return raw.whereType<WorkshopEvent>().toList();
  }

  ({SessionId? active, int startedCount}) _sessionMeta() {
    final events = _allWorkshopEvents();
    final restarted = <String>{};
    var startedCount = 0;
    String? latestStarted;
    for (final event in events) {
      if (event is WorkshopStartedEvent) {
        startedCount++;
        latestStarted = event.sessionId.value;
      } else if (event is WorkshopRestartedEvent) {
        restarted.add(event.sessionId.value);
      }
    }
    final active = latestStarted != null && !restarted.contains(latestStarted) ? SessionId(latestStarted) : null;
    return (active: active, startedCount: startedCount);
  }

  SessionLifecycleState? _deriveStage(SessionId sessionId) {
    SessionLifecycleState? stage;
    for (final event in _allWorkshopEvents()) {
      if (event.sessionId != sessionId) continue;
      stage = switch (event) {
        WorkshopStartedEvent() => SessionLifecycleState.listening,
        StageFinishedEvent(:final stage) => switch (stage.value) {
          'listening' => SessionLifecycleState.ordering,
          'ordering' => SessionLifecycleState.namingDecisions,
          'naming_decisions' => SessionLifecycleState.findingInformation,
          'finding_information' => SessionLifecycleState.askingAboutRule,
          'asking_about_rule' => SessionLifecycleState.writingRule,
          'writing_rule' => SessionLifecycleState.learningAutomations,
          'learning_automations' => SessionLifecycleState.askingAboutOpenQuestion,
          'asking_about_open_question' => SessionLifecycleState.writingOpenQuestion,
          'reviewing' => SessionLifecycleState.finished,
          'finished' => SessionLifecycleState.iterationTwo,
          'iteration_two' => SessionLifecycleState.iterationThree,
          'iteration_three' => SessionLifecycleState.completed,
          _ => null,
        },
        OpenQuestionHungEvent() => SessionLifecycleState.reviewing,
        WorkshopRestartedEvent() => SessionLifecycleState.restarted,
        _ => stage,
      };
    }
    return stage;
  }

  String _rawJson(List<WorkshopEvent> events) {
    final encoded = events.map(encodeWorkshopEvent).toList();
    return const JsonEncoder.withIndent('  ').convert(encoded);
  }

  Future<WorkshopSnapshot> loadSnapshot() async {
    final allEvents = _allWorkshopEvents();
    final rawJson = _rawJson(allEvents);
    final meta = _sessionMeta();
    final sid = meta.active;
    if (sid == null) {
      return WorkshopSnapshot(
        progress: workshopProgressView.initialState,
        rosaPhrases: PhrasesHeardState(expert: Expert('rosa'), heard: const [], hiddenFactCount: 3),
        idrisPhrases: PhrasesHeardState(expert: Expert('idris'), heard: const [], hiddenFactCount: 3),
        notesInHand: const NotesInHandState(),
        wall: WallState.initial,
        currentQuestion: const CurrentQuestionState(),
        result: workshopResultView.initialState,
        eventLog: List<WorkshopEvent>.unmodifiable(allEvents),
        rawJson: rawJson,
      );
    }
    String? lastQ;
    String? lastReply;
    for (final event in allEvents) {
      if (event.sessionId != sid) continue;
      if (event is QuestionAnsweredEvent) {
        lastQ = event.questionId.value;
        lastReply = event.eveReply.value;
      } else if (event is StageFinishedEvent || event is OpenQuestionHungEvent) {
        lastQ = null;
        lastReply = null;
      }
    }
    final results = await Future.wait([
      _progressService.query(sid),
      _phrasesHeardService.query(PhrasesHeardQuery(sessionId: sid, expert: Expert('rosa'))),
      _phrasesHeardService.query(PhrasesHeardQuery(sessionId: sid, expert: Expert('idris'))),
      _notesInHandService.query(sid),
      _wallService.query(sid),
      _currentQuestionService.query(sid),
      _resultService.query(sid),
    ]);
    return WorkshopSnapshot(
      activeSessionId: sid,
      stage: _deriveStage(sid),
      progress: results[0] as WorkshopProgressState,
      rosaPhrases: results[1] as PhrasesHeardState,
      idrisPhrases: results[2] as PhrasesHeardState,
      notesInHand: results[3] as NotesInHandState,
      wall: results[4] as WallState,
      currentQuestion: results[5] as CurrentQuestionState,
      result: results[6] as WorkshopResultState,
      lastAnsweredQuestionId: lastQ,
      lastEveReply: lastReply,
      eventLog: List<WorkshopEvent>.unmodifiable(allEvents),
      rawJson: rawJson,
    );
  }

  Future<SessionId> startWorkshop() async {
    final meta = _sessionMeta();
    final sid = SessionId('session-${meta.startedCount + 1}');
    await _startWorkshop.aggregate.handle(StartWorkshopCommand(sessionId: sid)).toList();
    return sid;
  }

  Future<({String? eveQuestion})> selectPhrase(SessionId sid, String expert, String phrase) async {
    try {
      final events = await _selectPhrase.aggregate
          .handle(SelectPhraseCommand(sessionId: sid, expert: Expert(expert), phrase: Phrase(phrase)))
          .toList();
      for (final event in events) {
        if (event is PhraseStruckEvent) return (eveQuestion: event.eveQuestion.value);
      }
      return (eveQuestion: null);
    } on SelectPhraseError catch (err) {
      return (eveQuestion: err.message);
    }
  }

  Future<void> continueWorkshop(SessionId sid) async {
    await _continueWorkshop.aggregate.handle(ContinueWorkshopCommand(sessionId: sid)).toList();
  }

  Future<({bool hung, String? eveQuestion})> hangFactNote(SessionId sid, String? factName, int place) async {
    try {
      final events = await _hangFactNote.aggregate
          .handle(
            HangFactNoteCommand(
              sessionId: sid,
              factName: factName == null ? null : FactName(factName),
              place: Place(place),
            ),
          )
          .toList();
      for (final event in events) {
        if (event is FactNoteHungEvent) return (hung: true, eveQuestion: null);
        if (event is FactNoteMisplacedEvent) return (hung: false, eveQuestion: event.eveQuestion.value);
      }
      return (hung: false, eveQuestion: null);
    } on hang_errors.DomainError catch (err) {
      return (hung: false, eveQuestion: err.message);
    }
  }

  Future<({String? eveReply, String? eveQuestion})> answerQuestion(
    SessionId sid,
    String questionId,
    String option,
  ) async {
    try {
      final events = await _answerQuestion.aggregate
          .handle(
            AnswerQuestionCommand(sessionId: sid, questionId: QuestionId(questionId), option: Option(option)),
          )
          .toList();
      for (final event in events) {
        if (event is QuestionAnsweredEvent) return (eveReply: event.eveReply.value, eveQuestion: null);
        if (event is AnswerMissedEvent) return (eveReply: null, eveQuestion: event.eveQuestion.value);
      }
      return (eveReply: null, eveQuestion: null);
    } on AnswerQuestionError catch (err) {
      return (eveReply: null, eveQuestion: err.message);
    }
  }

  Future<({bool accepted, String? eveQuestion})> writeRule(
    SessionId sid,
    String givenCase,
    String whenAction,
    String thenOutcome,
  ) async {
    try {
      final events = await _writeRule.aggregate
          .handle(
            WriteRuleCommand(
              sessionId: sid,
              givenCase: GivenCase(givenCase),
              whenAction: WhenAction(whenAction),
              thenOutcome: ThenOutcome(thenOutcome),
            ),
          )
          .toList();
      for (final event in events) {
        if (event is RuleWrittenEvent) return (accepted: true, eveQuestion: null);
        if (event is RuleAttemptRejectedEvent) return (accepted: false, eveQuestion: event.eveQuestion.value);
      }
      return (accepted: false, eveQuestion: null);
    } on rule_errors.DomainError catch (err) {
      return (accepted: false, eveQuestion: err.message);
    }
  }

  Future<void> hangOpenQuestion(SessionId sid, String openQuestion) async {
    await _hangOpenQuestion.aggregate
        .handle(HangOpenQuestionCommand(sessionId: sid, openQuestion: OpenQuestion(openQuestion)))
        .toList();
  }

  Future<void> restartWorkshop(SessionId sid) async {
    await _restartWorkshop.aggregate.handle(RestartWorkshopCommand(sessionId: sid)).toList();
  }

  void clearStorage() {
    switch (eventStore) {
      case final JsonEventStore store:
        store.clear();
      case final InMemoryEventStore store:
        store.clear();
      default:
        break;
    }
  }
}
