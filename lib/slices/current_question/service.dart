import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';
import 'repository.dart';
import 'state.dart';
import 'view.dart';

final class CurrentQuestionService {
  CurrentQuestionService({required EventStore eventStore})
    : repository = CurrentQuestionEphemeralViewRepository(eventStore) {
    ephemeralView = createEphemeralView(view: currentQuestionView, ephemeralViewRepository: repository);
  }

  final CurrentQuestionEphemeralViewRepository repository;
  late final EphemeralView<CurrentQuestionState, WorkshopEvent, CurrentQuestionQuery> ephemeralView;

  Future<CurrentQuestionState> query(CurrentQuestionQuery sessionId) => ephemeralView.handle(sessionId);
}
