import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';
import 'repository.dart';
import 'state.dart';
import 'view.dart';

final class PhrasesHeardService {
  PhrasesHeardService({required EventStore eventStore}) : repository = PhrasesHeardEphemeralViewRepository(eventStore);

  final PhrasesHeardEphemeralViewRepository repository;

  Future<PhrasesHeardState> query(PhrasesHeardQuery query) {
    return createEphemeralView<PhrasesHeardState, WorkshopEvent, PhrasesHeardQuery>(
      view: buildPhrasesHeardView(query.expert),
      ephemeralViewRepository: repository,
    ).handle(query);
  }
}
