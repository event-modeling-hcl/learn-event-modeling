import '../../bounded_contexts/workshop/api.dart';

final class WorkshopProgressState {
  const WorkshopProgressState({required this.currentStep, required this.doneSteps});

  final StepName currentStep;
  final List<StepName> doneSteps;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkshopProgressState && currentStep == other.currentStep && _listEquals(doneSteps, other.doneSteps);

  @override
  int get hashCode => Object.hash(currentStep, Object.hashAll(doneSteps));

  @override
  String toString() => 'WorkshopProgressState(currentStep: $currentStep, doneSteps: $doneSteps)';
}

bool _listEquals(List<StepName> a, List<StepName> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
