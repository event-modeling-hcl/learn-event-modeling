import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'repository.dart';

final class SelectPhraseService {
  SelectPhraseService({required EventStore eventStore}) {
    repository = SelectPhraseEventRepository(eventStore);
    aggregate = buildSelectPhraseAggregate(repository: repository);
  }
  late final SelectPhraseEventRepository repository;
  late final SelectPhraseAggregate aggregate;
}
