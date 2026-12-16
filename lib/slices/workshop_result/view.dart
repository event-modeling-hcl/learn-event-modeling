import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'bike_repair_shop_model.g.dart';
import 'state.dart';

const String _defaultOpenQuestion = 'What happens when the customer declines the price?';
const Map<String, String> _topicLabels = {
  'fact': 'what an event is',
  'order': 'the order of events',
  'command': 'what a command is',
  'information': 'where information comes from',
  'rule': 'how to find a rule',
  'automation': 'how an automation works',
  'translation': 'how a translation works',
  'open_question': 'what to do with an open question',
};

String renderBikeRepairShopModel(String openQuestion) {
  final normalized = openQuestion.replaceAll(RegExp(r'\s+'), ' ').trim();
  final question = normalized.isEmpty ? _defaultOpenQuestion : normalized;
  final escaped = question
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll(r'${', r'$${')
      .replaceAll('%{', '%%{');
  return bikeRepairShopModelTemplate.replaceAll('@@PINK@@', escaped);
}

List<String> _labelsFor(List<String> topics) =>
    List<String>.unmodifiable([for (final t in topics) _topicLabels[t] ?? t]);

WorkshopResultState _recordTopic(WorkshopResultState state, String topic) {
  if (state.recordedTopics.contains(topic)) return state;
  final updated = List<String>.unmodifiable([...state.recordedTopics, topic]);
  return state.copyWith(
    recordedTopics: updated,
    topicsToRethink: state.finished ? _labelsFor(updated) : state.topicsToRethink,
  );
}

final workshopResultView = View<WorkshopResultState, WorkshopEvent>(
  initialState: WorkshopResultState(modelFile: renderBikeRepairShopModel(_defaultOpenQuestion)),
  evolve: (state, event) => switch (event) {
    PhraseStruckEvent() => _recordTopic(state, 'fact'),
    FactNoteMisplacedEvent() => _recordTopic(state, 'order'),
    RuleAttemptRejectedEvent() => _recordTopic(state, 'rule'),
    AnswerMissedEvent(:final topic) => topic.value == 'review' ? state : _recordTopic(state, topic.value),
    OpenQuestionHungEvent(:final openQuestion) => state.copyWith(
      modelFile: renderBikeRepairShopModel(openQuestion.value),
    ),
    StageFinishedEvent(:final stage) when stage.value == 'reviewing' => state.copyWith(
      finished: true,
      topicsToRethink: _labelsFor(state.recordedTopics),
    ),
    _ => state,
  },
);
