import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef ContinueWorkshopAggregate =
    EventSourcingAggregate<ContinueWorkshopCommand, ContinueWorkshopState, WorkshopEvent, NoMetadata, NoMetadata>;

/// Builds the event-sourcing aggregate for `continue_workshop`.
ContinueWorkshopAggregate buildContinueWorkshopAggregate({required ContinueWorkshopEventRepository repository}) =>
    createEventSourcingAggregate(decider: continueWorkshopDecider, eventRepository: repository);
