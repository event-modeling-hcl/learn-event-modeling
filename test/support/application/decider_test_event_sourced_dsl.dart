import 'package:fmodel/fmodel.dart';
import 'package:test/test.dart';

/// Shared Given/When/Then application test DSL for event-sourced aggregates.
extension DeciderEventSourcedTestDsl<C, S, E> on Decider<C, S, E> {
  DeciderEventRepositoryGivenStep<C, S, E> givenEventRepository(
    EventRepository<C, E, NoMetadata, NoMetadata> repository,
  ) => DeciderEventRepositoryGivenStep<C, S, E>(this, repository);
}

final class DeciderEventRepositoryGivenStep<C, S, E> {
  const DeciderEventRepositoryGivenStep(this._decider, this._repository);

  final Decider<C, S, E> _decider;
  final EventRepository<C, E, NoMetadata, NoMetadata> _repository;

  DeciderEventRepositoryWhenStep<C, S, E> whenCommand(C command) =>
      DeciderEventRepositoryWhenStep<C, S, E>(_decider, _repository, command);
}

final class DeciderEventRepositoryWhenStep<C, S, E> {
  const DeciderEventRepositoryWhenStep(this._decider, this._repository, this._command);

  final Decider<C, S, E> _decider;
  final EventRepository<C, E, NoMetadata, NoMetadata> _repository;
  final C _command;

  /// Deferred execution: builds the aggregate, handles [_command], and compares emitted events.
  Future<void> thenEvents(List<E> expected) async {
    final aggregate = createEventSourcingAggregate<C, S, E, NoMetadata, NoMetadata>(
      decider: _decider,
      eventRepository: _repository,
    );
    final actual = await aggregate.handle(_command).toList();
    expect(actual, expected);
  }

  /// Deferred execution: asserts zero emitted events and a rejection matching [error].
  Future<void> thenError(Matcher error) async {
    final aggregate = createEventSourcingAggregate<C, S, E, NoMetadata, NoMetadata>(
      decider: _decider,
      eventRepository: _repository,
    );
    final emitted = <E>[];
    Object? caught;
    try {
      await for (final event in aggregate.handle(_command)) {
        emitted.add(event);
      }
    } catch (err) {
      caught = err;
    }
    expect(emitted, isEmpty, reason: 'Expected no emitted events before rejection.');
    expect(caught, isNotNull, reason: 'Expected aggregate to reject the command.');
    expect(caught, error);
  }
}
