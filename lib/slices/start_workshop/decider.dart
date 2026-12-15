import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'state.dart';

// Assumption: `start_workshop` has `before = []` and no `invalid_transition` in `spec/eve_workshop.em.hcl`,
// so `decide` emits `WorkshopStartedEvent` without extra rejections.
final startWorkshopDecider = Decider<StartWorkshopCommand, StartWorkshopState, WorkshopEvent>(
  initialState: const StartWorkshopState(),
  decide: (command, state) async* {
    yield WorkshopStartedEvent(sessionId: command.sessionId);
  },
  evolve: (state, event) {
    return switch (event) {
      WorkshopStartedEvent() => const StartWorkshopState(lifecycle: SessionLifecycleState.listening),
      WorkshopRestartedEvent() => const StartWorkshopState(lifecycle: SessionLifecycleState.restarted),
      _ => state,
    };
  },
);
