import '../../bounded_contexts/workshop/api.dart';
import 'dto.dart';
import 'errors.dart';
import 'service.dart';

final class WriteRuleHandler {
  const WriteRuleHandler(this._service);
  final WriteRuleService _service;
  Future<Map<String, Object?>> handle(Map<String, Object?> input) async {
    try {
      final events = await _service.aggregate.handle(WriteRuleDto.fromMap(input).toCommand()).toList();
      return {'ok': true, 'events': events.map(encodeWorkshopEvent).toList()};
    } on DomainError catch (error) {
      return {'ok': false, 'error': '${error.runtimeType}', 'message': error.message};
    } on FormatException catch (error) {
      return {'ok': false, 'error': 'InvalidInput', 'message': error.message};
    } on ArgumentError catch (error) {
      return {'ok': false, 'error': 'InvalidInput', 'message': '${error.message}'};
    }
  }
}
