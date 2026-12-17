import '../../bounded_contexts/workshop/api.dart';
import 'query.dart';
import 'state.dart';

// Assumption: UI/API callers pass `'sessionId'` as a non-empty String.
WallQuery parseWallQuery(Map<String, Object?> input) {
  final raw = input['sessionId'];
  if (raw is! String) throw ArgumentError.value(raw, 'sessionId', 'Expected String');
  return SessionId(raw);
}

Map<String, Object?> encodeWallState(WallState state) => {
  'places': [
    for (final p in state.places)
      {
        'place': p.place,
        'factName': p.factName,
        'decisionName': p.decisionName,
        'decisionActor': p.decisionActor,
        'listName': p.listName,
      },
  ],
  'ruleNote': state.ruleNote,
  'openQuestionNote': state.openQuestionNote,
  'automationNote': state.automationNote,
  'translationNote': state.translationNote,
  'priceProblemAdded': state.priceProblemAdded,
  'quoteAutomationRemoved': state.quoteAutomationRemoved,
  'declineSlicesAdded': state.declineSlicesAdded,
};
