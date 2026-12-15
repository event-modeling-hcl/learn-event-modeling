import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'repository.dart';

/// Application service wiring the `continue_workshop` repository and aggregate.
final class ContinueWorkshopService {
  ContinueWorkshopService({required EventStore eventStore}) {
    repository = ContinueWorkshopEventRepository(eventStore);
    aggregate = buildContinueWorkshopAggregate(repository: repository);
  }

  late final ContinueWorkshopEventRepository repository;
  late final ContinueWorkshopAggregate aggregate;
}
