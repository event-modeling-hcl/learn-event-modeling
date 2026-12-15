import 'dart:async';
import 'dart:convert';

import 'event_store.dart';
import 'in_memory_event_store.dart';

/// Persistence port for storing a serialized JSON array of events.
abstract interface class JsonStorage {
  String? read();

  void write(String json);

  void clear();
}

typedef EventEncoder = Map<String, Object?> Function(Object event);
typedef EventDecoder = Object Function(Map<String, Object?> json);

/// Local array-backed [EventStore] synchronized to JSON storage.
final class JsonEventStore implements EventStore {
  JsonEventStore({
    required JsonStorage storage,
    required EventTagExtractor extractTags,
    required EventEncoder encode,
    required EventDecoder decode,
  }) : _storage = storage,
       _encode = encode,
       _inner = InMemoryEventStore(
         extractTags: extractTags,
         initialEvents: _loadInitial(storage, decode),
       );

  final JsonStorage _storage;
  final EventEncoder _encode;
  final InMemoryEventStore _inner;

  List<Object> get events => _inner.events;

  Stream<List<Object>> get changes => _inner.changes;

  String toJsonString() => jsonEncode(_inner.events.map(_encode).toList());

  void clear() {
    _inner.clear();
    _storage.clear();
  }

  @override
  Stream<Object> append(Stream<Object> events) async* {
    var wrote = false;
    await for (final event in _inner.append(events)) {
      wrote = true;
      yield event;
    }
    if (wrote) {
      _storage.write(toJsonString());
    }
  }

  @override
  Stream<Object> streamFor({
    required String tag,
    required String value,
    required List<Type> eventTypes,
  }) => _inner.streamFor(tag: tag, value: value, eventTypes: eventTypes);

  @override
  Stream<Object> streamForQueries(
    List<({String tag, String value, Type eventType})> queries,
  ) => _inner.streamForQueries(queries);

  Future<void> close() => _inner.close();

  static List<Object> _loadInitial(JsonStorage storage, EventDecoder decode) {
    final raw = storage.read();
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, Object?>) decode(item),
      ];
    } catch (_) {
      return const [];
    }
  }
}
