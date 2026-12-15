import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef StartWorkshopAggregate =
    EventSourcingAggregate<StartWorkshopCommand, StartWorkshopState, WorkshopEvent, NoMetadata, NoMetadata>;

StartWorkshopAggregate buildStartWorkshopAggregate({required StartWorkshopEventRepository repository}) =>
    createEventSourcingAggregate(decider: startWorkshopDecider, eventRepository: repository);
