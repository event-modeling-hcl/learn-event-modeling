sealed class DomainError implements Exception {
  const DomainError(this.message);
  final String message;
  @override
  String toString() => '$runtimeType: $message';
}

final class GoodCaseNotRuleError extends DomainError {
  const GoodCaseNotRuleError() : super('This is true, and it is the good case. Which case protects the money?');
}

final class InvalidRuleInputError extends DomainError {
  const InvalidRuleInputError([super.message = 'Invalid rule selection.']);
}
