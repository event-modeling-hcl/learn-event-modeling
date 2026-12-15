/// Event store port used by vertical slice repositories.
library;

abstract interface class EventStore {
  Stream<Object> append(Stream<Object> events);

  Stream<Object> streamFor({
    required String tag,
    required String value,
    required List<Type> eventTypes,
  });

  Stream<Object> streamForQueries(
    List<({String tag, String value, Type eventType})> queries,
  );
}
