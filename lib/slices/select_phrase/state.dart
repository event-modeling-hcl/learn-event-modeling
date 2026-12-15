import '../../bounded_contexts/workshop/api.dart';

final class SelectPhraseState {
  const SelectPhraseState({this.lifecycle, this.selectedPhrases = const {}});
  final SessionLifecycleState? lifecycle;
  final Set<(String, String)> selectedPhrases;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectPhraseState &&
          lifecycle == other.lifecycle &&
          selectedPhrases.length == other.selectedPhrases.length &&
          selectedPhrases.every(other.selectedPhrases.contains);
  @override
  int get hashCode => Object.hash(lifecycle, Object.hashAllUnordered(selectedPhrases));
}
