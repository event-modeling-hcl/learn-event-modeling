import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'command.dart';
import 'repository.dart';

final class StartWorkshopService {
  StartWorkshopService({required EventStore eventStore}) {
    repository = StartWorkshopEventRepository(eventStore);
    aggregate = buildStartWorkshopAggregate(repository: repository);
  }

  late final StartWorkshopEventRepository repository;
  late final StartWorkshopAggregate aggregate;

  Future<List<WorkshopEvent>> handle(StartWorkshopCommand command) => aggregate.handle(command).toList();
}
