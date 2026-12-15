import '../../platform/event_store/event_store.dart';
import 'aggregate.dart';
import 'repository.dart';

final class HangFactNoteService {
  HangFactNoteService({required EventStore eventStore}) {
    repository = HangFactNoteEventRepository(eventStore);
    aggregate = buildHangFactNoteAggregate(repository: repository);
  }

  late final HangFactNoteEventRepository repository;
  late final HangFactNoteAggregate aggregate;
}
