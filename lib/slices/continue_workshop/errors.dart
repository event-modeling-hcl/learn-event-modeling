/// Domain errors for the `continue_workshop` slice.
sealed class ContinueWorkshopError implements Exception {
  const ContinueWorkshopError(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}
