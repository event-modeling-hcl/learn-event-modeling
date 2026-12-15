import 'package:fmodel/fmodel.dart';

import '../../bounded_contexts/workshop/api.dart';
import 'state.dart';

const handOrder = [
  'Price accepted',
  'Bike received',
  'Bike returned',
  'Repair started',
  'Price proposed',
  'Repair finished',
];

final notesInHandView = View<NotesInHandState, WorkshopEvent>(
  initialState: const NotesInHandState(),
  evolve: (state, event) => switch (event) {
    FactFoundEvent(:final factName) => _addAndOrder(state.notes, factName),
    FactNoteHungEvent(:final factName) => NotesInHandState(
      notes: List.unmodifiable(state.notes.where((n) => n != factName)),
    ),
    _ => state,
  },
);

NotesInHandState _addAndOrder(List<FactName> current, FactName factName) {
  final updated = current.contains(factName) ? current : [...current, factName];
  final known = [
    for (final name in handOrder)
      if (updated.any((n) => n.value == name)) FactName(name),
  ];
  final unknown = [
    for (final n in updated)
      if (!handOrder.contains(n.value)) n,
  ];
  return NotesInHandState(notes: List.unmodifiable([...known, ...unknown]));
}
