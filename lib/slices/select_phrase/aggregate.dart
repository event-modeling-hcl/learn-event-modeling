import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef SelectPhraseAggregate =
    EventSourcingAggregate<SelectPhraseCommand, SelectPhraseState, WorkshopEvent, NoMetadata, NoMetadata>;

SelectPhraseAggregate buildSelectPhraseAggregate({required SelectPhraseEventRepository repository}) =>
    createEventSourcingAggregate(decider: selectPhraseDecider, eventRepository: repository);
