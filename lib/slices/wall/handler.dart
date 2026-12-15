import 'dto.dart';
import 'service.dart';

final class WallHandler {
  const WallHandler(this._service);

  final WallService _service;

  Future<Map<String, Object?>> handle(Map<String, Object?> input) async =>
      encodeWallState(await _service.query(parseWallQuery(input)));
}
