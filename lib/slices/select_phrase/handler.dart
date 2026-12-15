import '../../bounded_contexts/workshop/api.dart';
import 'command.dart';
import 'dto.dart';
import 'errors.dart';
import 'service.dart';

sealed class SelectPhraseResult {
  const SelectPhraseResult();
}

final class SelectPhraseAccepted extends SelectPhraseResult {
  const SelectPhraseAccepted(this.events);
  final List<WorkshopEvent> events;
}

final class SelectPhraseRejected extends SelectPhraseResult {
  const SelectPhraseRejected(this.error);
  final SelectPhraseError error;
}

final class SelectPhraseHandler {
  const SelectPhraseHandler(this._service);
  final SelectPhraseService _service;
  Future<SelectPhraseResult> handle(SelectPhraseCommand command) async {
    try {
      return SelectPhraseAccepted(await _service.aggregate.handle(command).toList());
    } on SelectPhraseError catch (error) {
      return SelectPhraseRejected(error);
    }
  }

  Future<Map<String, Object?>> handleInput(Map<String, Object?> input) async =>
      switch (await handle(SelectPhraseDto.fromJson(input).toCommand())) {
        SelectPhraseAccepted(:final events) => {'ok': true, 'events': events.map(encodeWorkshopEvent).toList()},
        SelectPhraseRejected(:final error) => {'ok': false, 'error': error.message},
      };
}
