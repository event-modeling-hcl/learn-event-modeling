import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'repository.dart';

final class RestartWorkshopService {
  RestartWorkshopService({required EventStore eventStore}) {
    repository = RestartWorkshopEventRepository(eventStore);
    aggregate = buildRestartWorkshopAggregate(repository: repository);
  }

  late final RestartWorkshopEventRepository repository;
  late final RestartWorkshopAggregate aggregate;
}
