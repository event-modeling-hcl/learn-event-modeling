import 'package:fmodel/fmodel.dart';
import 'package:test/test.dart';

/// Shared Given/When/Then test DSL for fmodel [Decider]s.
extension DeciderTestDsl<C, S, E> on Decider<C, S, E> {
  DeciderEventsGivenStep<C, S, E> givenEvents(List<E> history) => DeciderEventsGivenStep<C, S, E>(this, history);

  DeciderStateGivenStep<C, S, E> givenState(S state) => DeciderStateGivenStep<C, S, E>(this, state);
}

final class DeciderEventsGivenStep<C, S, E> {
  const DeciderEventsGivenStep(this._decider, this._history);

  final Decider<C, S, E> _decider;
  final List<E> _history;

  DeciderEventsWhenStep<C, S, E> whenCommand(C command) => DeciderEventsWhenStep<C, S, E>(_decider, _history, command);
}

final class DeciderEventsWhenStep<C, S, E> {
  const DeciderEventsWhenStep(this._decider, this._history, this._command);

  final Decider<C, S, E> _decider;
  final List<E> _history;
  final C _command;

  /// Deferred execution: folds [_history], runs `decide`, and compares emitted events.
  Future<void> thenEvents(List<E> expected) async {
    final state = _history.fold<S>(_decider.initialState, _decider.evolve);
    final actual = await _decider.decide(_command, state).toList();
    expect(actual, expected);
  }

  /// Deferred execution: asserts zero emitted events and a rejection matching [error].
  Future<void> thenError(Matcher error) async {
    final state = _history.fold<S>(_decider.initialState, _decider.evolve);
    final emitted = <E>[];
    Object? caught;
    try {
      await for (final event in _decider.decide(_command, state)) {
        emitted.add(event);
      }
    } catch (err) {
      caught = err;
    }
    expect(emitted, isEmpty, reason: 'Expected no emitted events before rejection.');
    expect(caught, isNotNull, reason: 'Expected decider to reject the command.');
    expect(caught, error);
  }
}

final class DeciderStateGivenStep<C, S, E> {
  const DeciderStateGivenStep(this._decider, this._state);

  final Decider<C, S, E> _decider;
  final S _state;

  DeciderStateWhenStep<C, S, E> whenCommand(C command) => DeciderStateWhenStep<C, S, E>(_decider, _state, command);
}

final class DeciderStateWhenStep<C, S, E> {
  const DeciderStateWhenStep(this._decider, this._state, this._command);

  final Decider<C, S, E> _decider;
  final S _state;
  final C _command;

  /// Deferred execution: runs `decide` on [_state], folds emitted events, and compares state.
  Future<void> thenState(S expected) async {
    final emitted = await _decider.decide(_command, _state).toList();
    final actual = emitted.fold<S>(_state, _decider.evolve);
    expect(actual, expected);
  }

  /// Deferred execution: asserts zero emitted events and a rejection matching [error].
  Future<void> thenError(Matcher error) async {
    final emitted = <E>[];
    Object? caught;
    try {
      await for (final event in _decider.decide(_command, _state)) {
        emitted.add(event);
      }
    } catch (err) {
      caught = err;
    }
    expect(emitted, isEmpty, reason: 'Expected no emitted events before rejection.');
    expect(caught, isNotNull, reason: 'Expected decider to reject the command.');
    expect(caught, error);
  }
}
