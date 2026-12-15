import '../../composition/vertical_slice.dart';
import 'handler.dart';
import 'serialization.dart';
import 'service.dart';

final class WriteRuleSlice implements VerticalSlice {
  const WriteRuleSlice();
  static const route = 'command:write_rule';
  @override
  String get name => 'write_rule';
  @override
  void registerApi(ApiRegistry registry, AppContext context) =>
      registry.register(route, WriteRuleHandler(WriteRuleService(eventStore: context.eventStore)).handle);
  @override
  void registerSerialization(SerializationRegistry registry) => registerWriteRuleSerialization(registry);
}
