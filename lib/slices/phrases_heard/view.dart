import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'state.dart';

/// Builds the [View] folding [FactFoundEvent] and [PhraseStruckEvent] for [expert].
View<PhrasesHeardState, WorkshopEvent> buildPhrasesHeardView(Expert expert) {
  return View<PhrasesHeardState, WorkshopEvent>(
    initialState: PhrasesHeardState(expert: expert, heard: const [], hiddenFactCount: 3),
    evolve: (state, event) => switch (event) {
      FactFoundEvent(:final expert, :final phrase, :final factName) when expert == state.expert => PhrasesHeardState(
        expert: state.expert,
        heard: List.unmodifiable([
          ...state.heard,
          HeardPhrase(phrase: phrase.value, factName: factName.value, struck: false),
        ]),
        hiddenFactCount: (state.hiddenFactCount - 1).clamp(0, 3),
      ),
      PhraseStruckEvent(:final expert, :final phrase) when expert == state.expert => PhrasesHeardState(
        expert: state.expert,
        heard: List.unmodifiable([...state.heard, HeardPhrase(phrase: phrase.value, struck: true)]),
        hiddenFactCount: state.hiddenFactCount,
      ),
      _ => state,
    },
  );
}
