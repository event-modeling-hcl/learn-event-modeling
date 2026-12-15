import 'dart:async';

import 'event_store.dart';

typedef EventTagExtractor = List<({String tag, String value})> Function(Object event);

/// Array-backed in-memory [EventStore] implementation.
final class InMemoryEventStore implements EventStore {
  InMemoryEventStore({
    required EventTagExtractor extractTags,
    Iterable<Object> initialEvents = const [],
  }) : _extractTags = extractTags,
       _events = List<Object>.of(initialEvents);

  final EventTagExtractor _extractTags;
  final List<Object> _events;
  final StreamController<List<Object>> _changes = StreamController<List<Object>>.broadcast();

  List<Object> get events => List<Object>.unmodifiable(_events);

  Stream<List<Object>> get changes => _changes.stream;

  void seed(Iterable<Object> events) {
    _events.addAll(events);
  }

  void clear() {
    _events.clear();
    if (!_changes.isClosed) {
      _changes.add(const []);
    }
  }

  @override
  Stream<Object> append(Stream<Object> events) async* {
    final appended = <Object>[];
    await for (final event in events) {
      _events.add(event);
      appended.add(event);
      yield event;
    }
    if (appended.isNotEmpty && !_changes.isClosed) {
      _changes.add(List<Object>.unmodifiable(appended));
    }
  }

  @override
  Stream<Object> streamFor({
    required String tag,
    required String value,
    required List<Type> eventTypes,
  }) async* {
    final allowed = eventTypes.toSet();
    for (final event in List<Object>.of(_events)) {
      if (!allowed.contains(event.runtimeType)) continue;
      if (_matchesTag(event, tag, value)) {
        yield event;
      }
    }
  }

  @override
  Stream<Object> streamForQueries(
    List<({String tag, String value, Type eventType})> queries,
  ) async* {
    for (final event in List<Object>.of(_events)) {
      final matches = queries.any(
        (query) => event.runtimeType == query.eventType && _matchesTag(event, query.tag, query.value),
      );
      if (matches) {
        yield event;
      }
    }
  }

  bool _matchesTag(Object event, String tag, String value) {
    return _extractTags(event).any((t) => t.tag == tag && t.value == value);
  }

  Future<void> close() => _changes.close();
}
