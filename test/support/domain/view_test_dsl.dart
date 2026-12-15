import 'package:fmodel/fmodel.dart';
import 'package:test/test.dart';

/// Shared Given/Then test DSL for fmodel domain [View]s.
extension ViewTestDsl<S, E> on View<S, E> {
  ViewGivenStep<S, E> givenEvents(List<E> history) => ViewGivenStep<S, E>(this, history);
}

final class ViewGivenStep<S, E> {
  const ViewGivenStep(this._view, this._history);

  final View<S, E> _view;
  final List<E> _history;

  void thenState(S expected) {
    final actual = _history.fold<S>(_view.initialState, _view.evolve);
    expect(actual, expected);
  }
}
