import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import '../../platform/event_store/event_store.dart';
import 'query.dart';
import 'repository.dart';
import 'state.dart';
import 'view.dart';

final class WallService {
  WallService({required EventStore eventStore}) : repository = WallEphemeralViewRepository(eventStore) {
    ephemeralView = createEphemeralView(view: wallView, ephemeralViewRepository: repository);
  }

  final WallEphemeralViewRepository repository;
  late final EphemeralView<WallState, WorkshopEvent, WallQuery> ephemeralView;

  Future<WallState> query(WallQuery query) => ephemeralView.handle(query);
}
