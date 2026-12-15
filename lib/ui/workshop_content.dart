/// Static domain presentation content for Eve's workshop UI.
library;

const List<String> workshopSteps = [
  'Listen',
  'Order',
  'Decisions',
  'Information',
  'Rule',
  'Open question',
  'Review',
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
        'Orange notes are facts. A decision comes before each fact. In this shop, a person in a role makes it; in other systems, the software can decide. Which decision leads to ',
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
