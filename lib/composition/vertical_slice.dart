import '../platform/event_store/event_store.dart';

typedef RouteHandler = Future<Object?> Function(Map<String, Object?> input);

final class ApiRegistry {
  final Map<String, RouteHandler> _routes = {};

  Map<String, RouteHandler> get routes => Map<String, RouteHandler>.unmodifiable(_routes);

  void register(String route, RouteHandler handler) {
    _routes[route] = handler;
  }
}

typedef EventCodecEntry = ({
  Map<String, Object?> Function(Object event) encode,
  Object Function(Map<String, Object?> json) decode,
});

final class SerializationRegistry {
  final Map<String, EventCodecEntry> _codecs = {};

  Map<String, EventCodecEntry> get codecs => Map<String, EventCodecEntry>.unmodifiable(_codecs);

  void register(String eventType, EventCodecEntry codec) {
    _codecs[eventType] = codec;
  }
}

final class AppContext {
  const AppContext({required this.eventStore});

  final EventStore eventStore;
}

abstract interface class VerticalSlice {
  String get name;

  void registerApi(ApiRegistry registry, AppContext context);

  void registerSerialization(SerializationRegistry registry);
}
