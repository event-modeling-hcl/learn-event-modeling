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
  'automation_for_quote': (
    'automation',
    'A todo list feeds a processor gear, which sends a command',
    'Yes. Price proposed updates the todo list Quotes to send. '
        'The Quote sender gear reads it and runs Send price quote, producing Quote sent.',
  ),
  'translation_for_payment': (
    'translation',
    'External event fills a read model, then a translating automation runs Record payment',
    'Yes. External Payment captured fills the Payments to record read model, then the translating automation '
        'converts cents to euros, deduplicates, and runs Record payment to emit Repair paid.',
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
  'review_automation': (
    'review',
    'A todo list, a processor gear, a command, and an event',
    'Yes. An automation reads a pending-work list and issues a command.',
  ),
  'review_translation': (
    'review',
    'A read model collects external events, then a translating automation sends a local command',
    'Yes. A translation flows from an external event into a read model, then to a translating automation that keeps foreign shapes outside your domain.',
  ),
  'review_open_question': (
    'review',
    'A pink note with the question',
    'Yes. An open question is honest, and somebody can answer it.',
  ),
  'iter2_information_completeness': (
    'review',
    'No — Bike received already recorded problem in the Event Store',
    'Yes! Information completeness passes. Rosa already recorded problem in Bike received, '
        'so the Event Store holds it for every bike.',
  ),
  'iter2_bounded_slice': (
    'review',
    'Only the price_to_accept slice — zero other slices change',
    'Yes! Because domain events are the only interface between slices, the fix is completely bounded '
        'to one slice. No coupling, no ripple effect.',
  ),
  'iter3_delete_slice': (
    'review',
    'Delete the slice folder; historical quote_sent events stay in the Event Store',
    'Yes! Event sourcing keeps history append-only. Deleting an obsolete slice folder removes dead code '
        'cleanly without breaking anything else.',
  ),
  'iter3_add_decline': (
    'review',
    'Add two new isolated slice folders reading existing events from the Event Store',
    'Yes! Each new slice reads existing events from the Event Store and emits Price declined. '
        'Zero existing slices need edits.',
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
  ('automation_for_quote', 'Draw an arrow directly from the green list to the blue command'):
      'A read model never calls a command by itself. Who or what reads the list and acts?',
  ('automation_for_quote', 'Idris sends the SMS inside the Propose a price command'):
      'If the SMS fails, should Idris lose the proposed price? Keep side effects in their own automation slice.',
  ('translation_for_payment', 'Store the external gateway payload directly inside the shop read models'):
      'What happens to your shop views when the card terminal changes its JSON format?',
  ('translation_for_payment', 'Let Rosa type the card receipt into the computer by hand'):
      'The terminal already sent the fact. Why ask a human to copy data that a translator can map?',
  ('review_automation', 'An arrow directly from the read model to the command'):
      'A read model only shows data. What turns pending work into a command?',
  ('review_automation', 'A screen for the hotel receptionist'): 'Who clicks that screen at three in the morning?',
  ('review_translation', 'Every local read model subscribes straight to the carrier webhook'):
      'How many slices break when the carrier renames one field?',
  ('review_translation', 'Ignore duplicate webhooks and trust the network'):
      'Networks deliver webhooks twice. Where do you stop a duplicate from running twice?',
  ('iter2_information_completeness', 'Yes — ask Idris to type the problem again when proposing a price'):
      'Check the orange events in the Event Store. Did somebody already write the problem down?',
  ('iter2_information_completeness', 'Yes — query the Bikes to check read model from another slice'):
      'Slices never import or query another slice. Where do read models get their data?',
  ('iter2_bounded_slice', 'Rebuild receive_bike, propose_price, and price_to_accept together'):
      'Did receive_bike or propose_price change any field or rule? Look at the event store.',
  ('iter2_bounded_slice', 'Edit a shared BikeService class that all ten slices import'):
      'A shared service couples every slice together. What is the only interface between vertical slices?',
  ('iter3_delete_slice', 'Run a SQL DELETE to erase all quote_sent rows from the event store'):
      'An event store is an immutable history of facts. Did those quotes stop having happened in the past?',
  ('iter3_delete_slice', 'Keep the dead automation code forever in case another slice imports it'):
      'Does any other slice import send_price_quote? Remember: slices only share domain events.',
  ('iter3_add_decline', 'Modify start_repair and return_bike to handle declined prices inside them'):
      'Why tangle unrelated slices when a new state_change and state_view slice can live side by side?',
  (
    'iter3_add_decline',
    'Migrate the whole database schema before adding the decline button',
  ): 'The Event Store already keeps every domain event as append-only facts. Do existing events need a table migration?',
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
