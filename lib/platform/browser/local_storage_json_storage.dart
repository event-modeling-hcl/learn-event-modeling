import 'package:web/web.dart' as web;

import '../event_store/json_event_store.dart';

/// Browser `localStorage` adapter for [JsonEventStore].
final class LocalStorageJsonStorage implements JsonStorage {
  const LocalStorageJsonStorage({this.key = 'eve-workshop-1'});

  final String key;

  @override
  String? read() {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  @override
  void write(String json) {
    try {
      web.window.localStorage.setItem(key, json);
    } catch (_) {
      // Ignore storage quota or private-mode restrictions.
    }
  }

  @override
  void clear() {
    try {
      web.window.localStorage.removeItem(key);
    } catch (_) {
      // Ignore storage access restrictions.
    }
  }
}
