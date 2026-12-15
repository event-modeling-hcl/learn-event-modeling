import 'package:fmodel/fmodel.dart';
import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'decider.dart';
import 'repository.dart';
import 'state.dart';

typedef AnswerQuestionAggregate =
    EventSourcingAggregate<AnswerQuestionCommand, AnswerQuestionState, WorkshopEvent, NoMetadata, NoMetadata>;
AnswerQuestionAggregate buildAnswerQuestionAggregate({required AnswerQuestionEventRepository repository}) =>
    createEventSourcingAggregate(decider: answerQuestionDecider, eventRepository: repository);
