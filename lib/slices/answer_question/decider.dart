import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'errors.dart';
import 'state.dart';

const _correct = <String, (String, String, String)>{
  'decision_for_bike_received': (
    'command',
    'Receive the bike',
    'Yes. It is an order in the present. The fact is in the past.',
  ),
  'decision_for_price_proposed': (
    'command',
    'Propose a price',
    'Yes. You understand it. I write the other four blue notes for you.',
  ),
  'source_of_phone_number': (
    'information',
    'Rosa writes the number down when she receives the bike',
    'Yes. A list shows only what a fact holds. '
        'Now the fact Bike received holds the phone number, and the list is complete.',
  ),
  'question_for_disagreement': (
    'rule',
    'What happened the last time when somebody started without a yes?',
    'Idris says: “The customer refused to pay 180 euros. Rosa lost the money.” One real case shows the rule.',
  ),
  'customer_declines_price': (
    'open_question',
    'I ask Rosa',
    'Rosa says: “Hm. I never thought about it. I must talk with Idris first.” So nobody knows the answer today.',
  ),
  'review_fact': ('review', 'Appointment canceled', 'Yes. It happened, and it matters to the practice.'),
  'review_order': ('review', 'Invoice sent', 'Yes. Each later event needs this one.'),
  'review_command': ('review', 'Cancel the appointment', 'Yes. A person wants it, and it can still be refused.'),
  'review_information': (
    'review',
    'I find the moment when somebody says it',
    'Yes. Each field on a list starts in a fact.',
  ),
  'review_rule': ('review', 'When did this go wrong the last time?', 'Yes. A real case shows the rule and its price.'),
  'review_open_question': (
    'review',
    'A pink note with the question',
    'Yes. An open question is honest, and somebody can answer it.',
  ),
};

const _wrong = <(String, String), String>{
  ('decision_for_bike_received', 'Open the form'): 'Is anything decided when a form opens?',
  ('decision_for_bike_received', 'Bike received'): 'This already happened. What did Rosa want to do one moment before?',
  ('decision_for_price_proposed', 'Save the price in the database'): 'Does Idris talk about a database? Use his words.',
  ('decision_for_price_proposed', 'Look at the bike'): 'To look changes nothing. What does Idris do after the look?',
  ('source_of_phone_number', 'The list gets the number from the database'):
      'And who told the database? Look at the orange notes. Which one holds a phone number?',
  ('source_of_phone_number', 'Rosa remembers the number'): 'What happens on the day when Rosa is ill?',
  ('question_for_disagreement', 'Who of you is right?'):
      'Then one of them must lose. Which question gives you a fact and not an opinion?',
  ('question_for_disagreement', 'Shall the software decide it?'):
      'The software knows only the rules that you give it. Where does the rule come from?',
  ('customer_declines_price', 'The customer pays 20 euros for the check'):
      'Who said 20 euros? A guess on the wall looks like a fact.',
  ('customer_declines_price', 'The customer pays nothing'): 'It is possible. But did Rosa say it, or do you hope it?',
  ('review_fact', 'Calendar opened'): 'What is different in the practice after that?',
  ('review_fact', 'Patient is afraid'): 'It is true, but can the practice record it as a change?',
  ('review_order', 'Reminder sent'): 'What does a reminder remind of?',
  ('review_order', 'Invoice paid'): 'What does the customer pay?',
  ('review_command', 'Appointment canceled'): 'Is this a wish, or did it already happen?',
  ('review_command', 'Appointments of today'): 'This shows something. Does it change something?',
  ('review_information', 'I leave the field empty'): 'Who needed the birthday, and why?',
  ('review_information', 'I take it from the database'): 'And how did it come into the database?',
  ('review_rule', 'How does it work normally?'): 'Both experts already told you that. When do rules become visible?',
  ('review_rule', 'Do we need this rule?'): 'They can only say yes or no. What do you learn?',
  ('review_open_question', 'The most probable answer'): 'How does the next reader see that it is a guess?',
  ('review_open_question', 'Nothing'): 'Who remembers the question in three months?',
};

/// Decider for the `answer_question` slice; resolves feedback and rejects struck or unknown options.
final answerQuestionDecider = Decider<AnswerQuestionCommand, AnswerQuestionState, WorkshopEvent>(
  initialState: const AnswerQuestionState(),
  decide: (cmd, state) async* {
    final c = _correct[cmd.questionId.value];
    if (c == null) throw UnknownQuestionOptionError(cmd.questionId, cmd.option);
    final (topic, correctOption, eveReply) = c;
    final isCorrect = cmd.option.value == correctOption;
    final eveQuestion = _wrong[(cmd.questionId.value, cmd.option.value)];
    if (!isCorrect && eveQuestion == null) throw UnknownQuestionOptionError(cmd.questionId, cmd.option);
    if (state.isStruck(cmd.questionId, cmd.option)) throw OptionAlreadyStruckError(cmd.questionId, cmd.option);
    yield isCorrect
        ? QuestionAnsweredEvent(
            sessionId: cmd.sessionId,
            questionId: cmd.questionId,
            option: cmd.option,
            eveReply: EveReply(eveReply),
          )
        : AnswerMissedEvent(
            sessionId: cmd.sessionId,
            questionId: cmd.questionId,
            option: cmd.option,
            topic: Topic(topic),
            eveQuestion: EveQuestion(eveQuestion!),
          );
  },
  evolve: (state, event) => switch (event) {
    AnswerMissedEvent(:final questionId, :final option) => AnswerQuestionState(
      struckOptions: {...state.struckOptions, (questionId.value, option.value)},
    ),
    _ => state,
  },
);
