import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'repository.dart';

final class HangOpenQuestionService {
  HangOpenQuestionService({required EventStore eventStore}) {
    repository = HangOpenQuestionEventRepository(eventStore);
    aggregate = buildHangOpenQuestionAggregate(repository: repository);
  }

  late final HangOpenQuestionEventRepository repository;
  late final HangOpenQuestionAggregate aggregate;
}
