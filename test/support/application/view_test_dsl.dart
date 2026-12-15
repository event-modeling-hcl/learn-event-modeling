import 'package:fmodel/fmodel.dart';
import 'package:test/test.dart';

/// Shared Given/When/Then application test DSL for ephemeral [View]s.
extension ViewApplicationTestDsl<S, E> on View<S, E> {
  ViewEphemeralRepositoryGivenStep<S, E, Q> givenEphemeralRepository<Q>(
    EphemeralViewRepository<E, Q> repository,
  ) => ViewEphemeralRepositoryGivenStep<S, E, Q>(this, repository);
}

final class ViewEphemeralRepositoryGivenStep<S, E, Q> {
  const ViewEphemeralRepositoryGivenStep(this._view, this._repository);

  final View<S, E> _view;
  final EphemeralViewRepository<E, Q> _repository;

  ViewEphemeralRepositoryWhenStep<S, E, Q> whenQuery(Q query) =>
      ViewEphemeralRepositoryWhenStep<S, E, Q>(_view, _repository, query);
}

final class ViewEphemeralRepositoryWhenStep<S, E, Q> {
  const ViewEphemeralRepositoryWhenStep(this._view, this._repository, this._query);

  final View<S, E> _view;
  final EphemeralViewRepository<E, Q> _repository;
  final Q _query;

  /// Deferred execution: builds an [EphemeralView], executes [_query], and compares state.
  Future<void> thenState(S expected) async {
    final ephemeralView = createEphemeralView<S, E, Q>(
      view: _view,
      ephemeralViewRepository: _repository,
    );
    final actual = await ephemeralView.handle(_query);
    expect(actual, expected);
  }
}
