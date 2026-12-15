sealed class DomainError implements Exception {
  const DomainError(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoNoteInHandError extends DomainError {
  const NoNoteInHandError() : super('Which fact do you want to hang there? Take a note first.');
}
