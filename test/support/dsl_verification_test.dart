import 'package:fmodel/fmodel.dart';
import 'package:test/test.dart';

import 'application/decider_test_event_sourced_dsl.dart';
import 'application/view_test_dsl.dart';
import 'domain/decider_test_dsl.dart';
import 'domain/view_test_dsl.dart';

final _counterDecider = Decider<String, int, int>(
  initialState: 0,
  decide: (cmd, state) async* {
    if (cmd == 'fail') {
      throw StateError('rejected');
    }
    if (cmd == 'emit_then_fail') {
      yield 1;
      throw StateError('late failure');
    }
    yield state + 1;
  },
  evolve: (state, event) => state + event,
);

final _sumView = View<int, int>(
  initialState: 0,
  evolve: (state, event) => state + event,
);

final class _MemoryCounterRepo
    with EventRepositoryDefaults<String, int>
    implements EventRepository<String, int, NoMetadata, NoMetadata> {
  _MemoryCounterRepo(this.stored);

  final List<int> stored;

  @override
  Stream<int> fetchEvents(String command) => Stream.fromIterable(List<int>.of(stored));

  @override
  Stream<int> save(Stream<int> events) async* {
    await for (final event in events) {
      stored.add(event);
      yield event;
    }
  }
}

final class _MemorySumViewRepo implements EphemeralViewRepository<int, String> {
  _MemorySumViewRepo(this.stored);

  final List<int> stored;

  @override
  Stream<int> fetchEvents(String query) => Stream.fromIterable(List<int>.of(stored));
}

void main() {
  group('fmodel test DSL verification', () {
    test('DeciderTestDsl folds history and asserts only new events', () async {
      await _counterDecider.givenEvents([1, 2]).whenCommand('inc').thenEvents([4]);
      await _counterDecider.givenState(3).whenCommand('inc').thenState(7);
      await _counterDecider.givenEvents(const []).whenCommand('fail').thenError(isA<StateError>());
    });

    test('DeciderTestDsl fails when output precedes rejection', () async {
      await expectLater(
        () => _counterDecider.givenEvents(const []).whenCommand('emit_then_fail').thenError(isA<StateError>()),
        throwsA(isA<TestFailure>()),
      );
    });

    test('ViewTestDsl folds empty and populated history', () {
      _sumView.givenEvents(const []).thenState(0);
      _sumView.givenEvents([2, 5]).thenState(7);
    });

    test('Application DSLs exercise real repositories', () async {
      final repo = _MemoryCounterRepo([2]);
      await _counterDecider.givenEventRepository(repo).whenCommand('inc').thenEvents([3]);
      expect(repo.stored, [2, 3]);

      await _sumView.givenEphemeralRepository(_MemorySumViewRepo([2, 3])).whenQuery('q').thenState(5);
    });
  });
}
