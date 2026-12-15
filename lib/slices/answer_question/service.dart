import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'repository.dart';

final class AnswerQuestionService {
  AnswerQuestionService({required EventStore eventStore}) {
    repository = AnswerQuestionEventRepository(eventStore);
    aggregate = buildAnswerQuestionAggregate(repository: repository);
  }
  late final AnswerQuestionEventRepository repository;
  late final AnswerQuestionAggregate aggregate;
}
