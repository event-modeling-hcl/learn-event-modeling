import '../../bounded_contexts/workshop/api.dart';

final class WallState {
  const WallState({required this.places, this.ruleNote = false, this.openQuestionNote = false});

  static final initial = WallState(
    places: List.unmodifiable([for (var i = 1; i <= 6; i++) WallPlace(place: i)]),
  );

  final List<WallPlace> places;
  final bool ruleNote;
  final bool openQuestionNote;

  WallState copyWith({List<WallPlace>? places, bool? ruleNote, bool? openQuestionNote}) => WallState(
    places: places ?? this.places,
    ruleNote: ruleNote ?? this.ruleNote,
    openQuestionNote: openQuestionNote ?? this.openQuestionNote,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WallState || ruleNote != other.ruleNote || openQuestionNote != other.openQuestionNote) return false;
    if (places.length != other.places.length) return false;
    for (var i = 0; i < places.length; i++) {
      if (places[i] != other.places[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(places), ruleNote, openQuestionNote);

  @override
  String toString() => 'WallState(places: $places, ruleNote: $ruleNote, openQuestionNote: $openQuestionNote)';
}
