import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'state.dart';

const _withMistakesIntro = 'Some answers were not easy for you. I ask again, with another business.';
const _noMistakesIntro = 'Each first answer was correct. One more question, with another business.';
const _stageQuestions = {
  'ordering': 'decision_for_bike_received',
  'naming_decisions': 'source_of_phone_number',
  'finding_information': 'question_for_disagreement',
  'writing_rule': 'customer_declines_price',
};
const _reviewQuestions = {
  'fact': 'review_fact',
  'order': 'review_order',
  'command': 'review_command',
  'information': 'review_information',
  'rule': 'review_rule',
  'open_question': 'review_open_question',
};

final currentQuestionView = View<CurrentQuestionState, WorkshopEvent>(
  initialState: const CurrentQuestionState(),
  evolve: (state, event) => switch (event) {
    PhraseStruckEvent() => _withTopic(state, 'fact'),
    FactNoteMisplacedEvent() => _withTopic(state, 'order'),
    RuleAttemptRejectedEvent() => _withTopic(state, 'rule'),
    AnswerMissedEvent(:final questionId, :final option, :final topic) => _onMissed(state, questionId, option, topic),
    StageFinishedEvent(:final stage) => _next(
      state,
      switch (_stageQuestions[stage.value]) {
        final q? => QuestionId(q),
        null => null,
      },
    ),
    OpenQuestionHungEvent() => _onOpenQuestionHung(state),
    QuestionAnsweredEvent(:final questionId) => _onAnswered(state, questionId),
    _ => state,
  },
);

CurrentQuestionState _next(
  CurrentQuestionState s,
  QuestionId? questionId, {
  List<Option> struckOptions = const [],
  String? reviewIntro,
  List<String>? topics,
  List<String>? queue,
  int? index,
}) => CurrentQuestionState(
  questionId: questionId,
  struckOptions: struckOptions,
  reviewIntro: reviewIntro,
  mistakeTopics: topics ?? s.mistakeTopics,
  reviewQueue: queue ?? s.reviewQueue,
  reviewIndex: index ?? s.reviewIndex,
);

List<String> _addTopic(List<String> topics, String topic) =>
    topic == 'review' || topics.contains(topic) ? topics : [...topics, topic];

CurrentQuestionState _withTopic(CurrentQuestionState s, String topic) {
  final topics = _addTopic(s.mistakeTopics, topic);
  if (identical(topics, s.mistakeTopics)) return s;
  return _next(s, s.questionId, struckOptions: s.struckOptions, reviewIntro: s.reviewIntro, topics: topics);
}

CurrentQuestionState _onMissed(CurrentQuestionState s, QuestionId qid, Option opt, Topic topic) {
  final topics = _addTopic(s.mistakeTopics, topic.value);
  final struck = qid == s.questionId && !s.struckOptions.contains(opt) ? [...s.struckOptions, opt] : s.struckOptions;
  return _next(s, s.questionId, struckOptions: struck, reviewIntro: s.reviewIntro, topics: topics);
}

CurrentQuestionState _onOpenQuestionHung(CurrentQuestionState s) {
  final hasMistakes = s.mistakeTopics.isNotEmpty;
  final mapped = hasMistakes
      ? s.mistakeTopics.map((t) => _reviewQuestions[t]).whereType<String>().take(4).toList()
      : const ['review_information'];
  final queue = mapped.isEmpty ? const ['review_information'] : mapped;
  final intro = hasMistakes ? _withMistakesIntro : _noMistakesIntro;
  return _next(s, QuestionId(queue.first), reviewIntro: intro, queue: queue, index: 0);
}

CurrentQuestionState _onAnswered(CurrentQuestionState s, QuestionId qid) {
  if (qid.value == 'decision_for_bike_received') return _next(s, QuestionId('decision_for_price_proposed'));
  if (s.reviewQueue.isNotEmpty && s.questionId == qid) {
    final nextIdx = s.reviewIndex + 1;
    final nextQ = nextIdx < s.reviewQueue.length ? QuestionId(s.reviewQueue[nextIdx]) : null;
    return _next(s, nextQ, index: nextIdx);
  }
  return _next(s, null);
}
