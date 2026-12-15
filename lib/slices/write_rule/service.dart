import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'repository.dart';

final class WriteRuleService {
  WriteRuleService({required EventStore eventStore}) : repository = WriteRuleEventRepository(eventStore) {
    aggregate = buildWriteRuleAggregate(repository: repository);
  }
  final WriteRuleEventRepository repository;
  late final WriteRuleAggregate aggregate;
}
