import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef WriteRuleAggregate =
    EventSourcingAggregate<WriteRuleCommand, WriteRuleState, WorkshopEvent, NoMetadata, NoMetadata>;

WriteRuleAggregate buildWriteRuleAggregate({required WriteRuleEventRepository repository}) =>
    createEventSourcingAggregate(decider: writeRuleDecider, eventRepository: repository);
