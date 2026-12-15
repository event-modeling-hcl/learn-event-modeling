sealed class StartWorkshopError implements Exception {
  const StartWorkshopError(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}
