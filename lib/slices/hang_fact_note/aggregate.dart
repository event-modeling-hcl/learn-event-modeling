import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef HangFactNoteAggregate =
    EventSourcingAggregate<HangFactNoteCommand, HangFactNoteState, WorkshopEvent, NoMetadata, NoMetadata>;

HangFactNoteAggregate buildHangFactNoteAggregate({required HangFactNoteEventRepository repository}) {
  return createEventSourcingAggregate(decider: hangFactNoteDecider, eventRepository: repository);
}
