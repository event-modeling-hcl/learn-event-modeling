import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef HangOpenQuestionAggregate =
    EventSourcingAggregate<HangOpenQuestionCommand, HangOpenQuestionState, WorkshopEvent, NoMetadata, NoMetadata>;

HangOpenQuestionAggregate buildHangOpenQuestionAggregate({
  required HangOpenQuestionEventRepository repository,
}) => createEventSourcingAggregate(decider: hangOpenQuestionDecider, eventRepository: repository);
