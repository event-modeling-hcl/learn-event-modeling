import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';
import 'repository.dart';
import 'state.dart';
import 'view.dart';

final class WorkshopResultService {
  WorkshopResultService({required EventStore eventStore})
    : repository = WorkshopResultEphemeralViewRepository(eventStore) {
    ephemeralView = createEphemeralView(view: workshopResultView, ephemeralViewRepository: repository);
  }

  final WorkshopResultEphemeralViewRepository repository;
  late final EphemeralView<WorkshopResultState, WorkshopEvent, WorkshopResultQuery> ephemeralView;

  Future<WorkshopResultState> query(WorkshopResultQuery query) => ephemeralView.handle(query);
}
