import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';
import 'repository.dart';
import 'state.dart';
import 'view.dart';

final class NotesInHandService {
  NotesInHandService({required EventStore eventStore}) : repository = NotesInHandEphemeralViewRepository(eventStore) {
    ephemeralView = createEphemeralView(
      view: notesInHandView,
      ephemeralViewRepository: repository,
    );
  }

  final NotesInHandEphemeralViewRepository repository;
  late final EphemeralView<NotesInHandState, WorkshopEvent, NotesInHandQuery> ephemeralView;

  Future<NotesInHandState> query(NotesInHandQuery sessionId) => ephemeralView.handle(sessionId);
}
