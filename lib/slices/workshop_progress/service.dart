import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';
import 'repository.dart';
import 'state.dart';
import 'view.dart';

final class WorkshopProgressService {
  WorkshopProgressService({required EventStore eventStore})
    : repository = WorkshopProgressEphemeralViewRepository(eventStore) {
    ephemeralView = createEphemeralView<WorkshopProgressState, WorkshopEvent, WorkshopProgressQuery>(
      view: workshopProgressView,
      ephemeralViewRepository: repository,
    );
  }

  final WorkshopProgressEphemeralViewRepository repository;
  late final EphemeralView<WorkshopProgressState, WorkshopEvent, WorkshopProgressQuery> ephemeralView;

  Future<WorkshopProgressState> query(SessionId sessionId) => ephemeralView.handle(sessionId);
}
