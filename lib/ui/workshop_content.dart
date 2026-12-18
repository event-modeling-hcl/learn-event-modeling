/// Static domain presentation content for Eve's workshop UI.
library;

const List<String> workshopSteps = [
  'Listen',
  'Order',
  'Decisions',
  'Information',
  'Rule',
  'Automations',
  'Open question',
  'Review',
  'Iter 2',
  'Iter 3',
];

const Map<String, String> speakerNames = {
  'eve': 'Eve',
  'rosa': 'Rosa, owner of the shop',
  'idris': 'Idris, mechanic',
  'you': 'You',
};

const String welcomePromptPrefix =
    'Welcome. I am Eve. This shop repairs bicycles, and it wants software. We write no code today. We find out ';
const String welcomePromptBold = 'what happens here';
const String welcomePromptSuffix =
    '. Three roles act in this shop: the shop owner, Rosa; the mechanic, Idris; and the customer, who brings a bike.';

const String wallExplanation =
    'Time. The left end is the first moment, and the right end is the last one. You walk through time when you walk along it.';

const String domainAndEventExplanation =
    'A domain is the real-world business area you study — here, Rosa’s bicycle repair shop, its people, and its rules. '
    'A domain event is one concrete fact that happened inside that domain and changed something important, written in the past tense — like “Bike received” or “Price accepted”.';

const String restartEventStoreExplanation =
    'Session restarted! An Event Store is append-only, so Restart records a new WorkshopRestartedEvent instead of erasing past facts. '
    'To empty the browser log completely, open Events or ? How to play and select “Clear local storage”.';

const String defaultOpenQuestion = 'What happens when the customer declines the price?';

sealed class TalkSegment {
  const TalkSegment();
}

final class TalkText extends TalkSegment {
  const TalkText(this.text);

  final String text;
}

final class TalkPhrase extends TalkSegment {
  const TalkPhrase(this.phrase);

  final String phrase;
}

const Map<String, List<TalkSegment>> expertTalks = {
  'rosa': [
    TalkText('A customer comes in and '),
    TalkPhrase('is often in a hurry'),
    TalkText('. Then '),
    TalkPhrase('I receive the bike'),
    TalkText('. Later, '),
    TalkPhrase('the customer accepts the price'),
    TalkText('. Each evening, '),
    TalkPhrase('I look into my book'),
    TalkText('. At the end, '),
    TalkPhrase('I give the bike back'),
    TalkText('.'),
  ],
  'idris': [
    TalkText('First, '),
    TalkPhrase('I put on my gloves'),
    TalkText('. Then '),
    TalkPhrase('I tell the customer the price'),
    TalkText('. My '),
    TalkPhrase('screen turns green'),
    TalkText(', and '),
    TalkPhrase('I start the repair'),
    TalkText('. After an hour or a day, '),
    TalkPhrase('I finish it'),
    TalkText('.'),
  ],
};

final class QuestionPromptSpec {
  const QuestionPromptSpec({
    required this.speaker,
    required this.parts,
    required this.options,
  });

  final String speaker;
  final List<(String text, bool bold)> parts;
  final List<String> options;
}

const Map<String, QuestionPromptSpec> questionPrompts = {
  'decision_for_bike_received': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      (
        'Orange notes are facts. Above each fact, an actor uses a screen to trigger a blue command (read models feed screens, never commands directly). Which decision leads to ',
        false,
      ),
      ('Bike received', true),
      ('?', false),
    ],
    options: ['Open the form', 'Receive the bike', 'Bike received'],
  ),
  'decision_for_price_proposed': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('And which decision leads to ', false),
      ('Price proposed', true),
      ('?', false),
    ],
    options: ['Save the price in the database', 'Look at the bike', 'Propose a price'],
  ),
  'source_of_phone_number': QuestionPromptSpec(
    speaker: 'rosa',
    parts: [
      ('When a bike is ready, I look at my list and ', false),
      ('call the customer', true),
      ('. The list must show me the phone number.', false),
    ],
    options: [
      'The list gets the number from the database',
      'Rosa writes the number down when she receives the bike',
      'Rosa remembers the number',
    ],
  ),
  'question_for_disagreement': QuestionPromptSpec(
    speaker: 'idris',
    parts: [
      ('Rosa says that I can start when the bike is here. ', false),
      ('I do not agree.', true),
      (' I start when the customer says yes.', false),
    ],
    options: [
      'Who of you is right?',
      'Shall the software decide it?',
      'What happened the last time when somebody started without a yes?',
    ],
  ),
  'customer_declines_price': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('One path is still dark. ', false),
      ('What happens when the customer says no to the price?', true),
      (' No expert told us.', false),
    ],
    options: [
      'The customer pays 20 euros for the check',
      'The customer pays nothing',
      'I ask Rosa',
    ],
  ),
  'review_fact': QuestionPromptSpec(
    speaker: 'eve',
    parts: [('Now a dentist. Which one is an ', false), ('event', true), ('?', false)],
    options: ['Calendar opened', 'Appointment canceled', 'Patient is afraid'],
  ),
  'review_order': QuestionPromptSpec(
    speaker: 'eve',
    parts: [('Now an invoice. Which event comes ', false), ('first', true), ('?', false)],
    options: ['Reminder sent', 'Invoice paid', 'Invoice sent'],
  ),
  'review_command': QuestionPromptSpec(
    speaker: 'eve',
    parts: [('Now a dentist. Which one is a ', false), ('command', true), ('?', false)],
    options: ['Cancel the appointment', 'Appointment canceled', 'Appointments of today'],
  ),
  'review_information': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('A list must show the birthday of a patient. ', false),
      ('No event holds it.', true),
      (' What do you do?', false),
    ],
    options: [
      'I find the moment when somebody says it',
      'I leave the field empty',
      'I take it from the database',
    ],
  ),
  'review_rule': QuestionPromptSpec(
    speaker: 'eve',
    parts: [('Two experts do not agree. Which question helps ', false), ('first', true), ('?', false)],
    options: ['How does it work normally?', 'When did this go wrong the last time?', 'Do we need this rule?'],
  ),
  'review_open_question': QuestionPromptSpec(
    speaker: 'eve',
    parts: [('An expert does not know the answer. What goes ', false), ('on the wall', true), ('?', false)],
    options: ['The most probable answer', 'A pink note with the question', 'Nothing'],
  ),
  'automation_for_quote': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('Idris writes a price. The customer should get an SMS quote automatically without Rosa typing it. ', false),
      ('How does an automation work on the wall?', true),
    ],
    options: [
      'A todo list feeds a processor gear, which sends a command',
      'Draw an arrow directly from the green list to the blue command',
      'Idris sends the SMS inside the Propose a price command',
    ],
  ),
  'translation_for_payment': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('At pickup, an external card terminal emits ', false),
      ('payment_captured (amount_cents = 18000)', true),
      ('. How does a translation bring external facts into the shop?', false),
    ],
    options: [
      'Store the external gateway payload directly inside the shop read models',
      'External event fills a read model, then a translating automation runs Record payment',
      'Let Rosa type the card receipt into the computer by hand',
    ],
  ),
  'review_automation': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('Now a hotel. After a booking is confirmed, an email must go out automatically. ', false),
      ('What sits on the wall?', true),
    ],
    options: [
      'An arrow directly from the read model to the command',
      'A todo list, a processor gear, a command, and an event',
      'A screen for the hotel receptionist',
    ],
  ),
  'review_translation': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('A shipping carrier sends a webhook with foreign tracking codes. ', false),
      ('How does your model receive it?', true),
    ],
    options: [
      'Every local read model subscribes straight to the carrier webhook',
      'A read model collects external events, then a translating automation sends a local command',
      'Ignore duplicate webhooks and trust the network',
    ],
  ),
  'iter2_information_completeness': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('Iteration 2! Samira complains: “My price card only shows €180 — what problem are you fixing?” ', false),
      ('To show problem on price_card, do we need a new input form?', true),
    ],
    options: [
      'Yes — ask Idris to type the problem again when proposing a price',
      'No — Bike received already recorded problem in the Event Store',
      'Yes — query the Bikes to check read model from another slice',
    ],
  ),
  'iter2_bounded_slice': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      (
        'In a Vertical Slice app, slices never import each other — domain events in the Event Store are the only interface. ',
        false,
      ),
      ('Which slice folder must the AI agent rebuild to fix Samira’s screen?', true),
    ],
    options: [
      'Rebuild receive_bike, propose_price, and price_to_accept together',
      'Only the price_to_accept slice — zero other slices change',
      'Edit a shared BikeService class that all ten slices import',
    ],
  ),
  'iter3_delete_slice': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('Iteration 3! Rosa stops sending SMS quotes, so we delete the ', false),
      ('send_price_quote slice', true),
      ('. What happens to past quote_sent events in the Event Store?', false),
    ],
    options: [
      'Run a SQL DELETE to erase all quote_sent rows from the event store',
      'Delete the slice folder; historical quote_sent events stay in the Event Store',
      'Keep the dead automation code forever in case another slice imports it',
    ],
  ),
  'iter3_add_decline': QuestionPromptSpec(
    speaker: 'eve',
    parts: [
      ('Rosa and Idris answer the Iteration 1 pink hotspot: declining a price gives free pickup. ', false),
      ('How do we add decline_price and declined_bikes?', true),
    ],
    options: [
      'Modify start_repair and return_bike to handle declined prices inside them',
      'Add two new isolated slice folders reading existing events from the Event Store',
      'Migrate the whole database schema before adding the decline button',
    ],
  ),
};

const List<({String heading, List<String> options})> gwtRuleColumns = [
  (
    heading: 'Given',
    options: [
      'The price is proposed. The customer has not answered.',
      'The customer has accepted the price.',
      'Idris has time.',
    ],
  ),
  (
    heading: 'When',
    options: [
      'Idris starts the repair.',
      'Rosa opens her list.',
    ],
  ),
  (
    heading: 'Then',
    options: [
      'Refused: “The customer has not accepted the price.”',
      'Repair started.',
      'A red warning appears.',
    ],
  ),
];

const String ruleSuccessReply = 'Yes. Each person reads it in the same way, and a machine can test it.';
