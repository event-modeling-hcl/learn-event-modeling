import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef RestartWorkshopAggregate =
    EventSourcingAggregate<RestartWorkshopCommand, RestartWorkshopState, WorkshopEvent, NoMetadata, NoMetadata>;

RestartWorkshopAggregate buildRestartWorkshopAggregate({required RestartWorkshopEventRepository repository}) {
  return createEventSourcingAggregate(decider: restartWorkshopDecider, eventRepository: repository);
}
