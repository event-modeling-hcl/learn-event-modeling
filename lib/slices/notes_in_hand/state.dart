import '../../bounded_contexts/workshop/api.dart';

final class NotesInHandState {
  const NotesInHandState({this.notes = const []});

  final List<FactName> notes;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NotesInHandState) return false;
    if (notes.length != other.notes.length) return false;
    for (var i = 0; i < notes.length; i++) {
      if (notes[i] != other.notes[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(notes);

  @override
  String toString() => 'NotesInHandState(notes: $notes)';
}
