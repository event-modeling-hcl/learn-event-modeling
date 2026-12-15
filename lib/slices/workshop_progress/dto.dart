import '../../bounded_contexts/workshop/api.dart';
import 'query.dart';
import 'state.dart';

// Assumption: UI/API callers pass `'sessionId'` as a non-empty String.
WorkshopProgressQuery parseWorkshopProgressQuery(Map<String, Object?> input) {
  final raw = input['sessionId'];
  if (raw is! String) {
    throw ArgumentError.value(raw, 'sessionId', 'Expected String');
  }
  return SessionId(raw);
}

// Assumption: screen fields map 1-to-1 to `'currentStep'` and `'doneSteps'` in JSON.
Map<String, Object?> encodeWorkshopProgressState(WorkshopProgressState state) => {
  'currentStep': state.currentStep.value,
  'doneSteps': [for (final step in state.doneSteps) step.value],
};
