import '../../bounded_contexts/workshop/api.dart';

sealed class SelectPhraseError implements Exception {
  const SelectPhraseError(this.message);
  final String message;
  @override
  String toString() => '$runtimeType: $message';
}

final class PhraseAlreadySelectedError extends SelectPhraseError {
  PhraseAlreadySelectedError(Expert expert, Phrase phrase)
    : super('Phrase already selected for ${expert.value}: ${phrase.value}');
}

final class UnknownPhraseError extends SelectPhraseError {
  UnknownPhraseError(Expert expert, Phrase phrase) : super('Unknown phrase for ${expert.value}: ${phrase.value}');
}
