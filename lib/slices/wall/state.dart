import '../../bounded_contexts/workshop/api.dart';

final class WallState {
  const WallState({
    required this.places,
    this.ruleNote = false,
    this.openQuestionNote = false,
    this.automationNote = false,
    this.translationNote = false,
    this.priceProblemAdded = false,
    this.quoteAutomationRemoved = false,
    this.declineSlicesAdded = false,
  });

  static final initial = WallState(
    places: List.unmodifiable([for (var i = 1; i <= 6; i++) WallPlace(place: i)]),
  );

  final List<WallPlace> places;
  final bool ruleNote;
  final bool openQuestionNote;
  final bool automationNote;
  final bool translationNote;
  final bool priceProblemAdded;
  final bool quoteAutomationRemoved;
  final bool declineSlicesAdded;

  WallState copyWith({
    List<WallPlace>? places,
    bool? ruleNote,
    bool? openQuestionNote,
    bool? automationNote,
    bool? translationNote,
    bool? priceProblemAdded,
    bool? quoteAutomationRemoved,
    bool? declineSlicesAdded,
  }) => WallState(
    places: places ?? this.places,
    ruleNote: ruleNote ?? this.ruleNote,
    openQuestionNote: openQuestionNote ?? this.openQuestionNote,
    automationNote: automationNote ?? this.automationNote,
    translationNote: translationNote ?? this.translationNote,
    priceProblemAdded: priceProblemAdded ?? this.priceProblemAdded,
    quoteAutomationRemoved: quoteAutomationRemoved ?? this.quoteAutomationRemoved,
    declineSlicesAdded: declineSlicesAdded ?? this.declineSlicesAdded,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! WallState ||
        ruleNote != other.ruleNote ||
        openQuestionNote != other.openQuestionNote ||
        automationNote != other.automationNote ||
        translationNote != other.translationNote ||
        priceProblemAdded != other.priceProblemAdded ||
        quoteAutomationRemoved != other.quoteAutomationRemoved ||
        declineSlicesAdded != other.declineSlicesAdded) {
      return false;
    }
    if (places.length != other.places.length) return false;
    for (var i = 0; i < places.length; i++) {
      if (places[i] != other.places[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(places),
    ruleNote,
    openQuestionNote,
    automationNote,
    translationNote,
    priceProblemAdded,
    quoteAutomationRemoved,
    declineSlicesAdded,
  );

  @override
  String toString() =>
      'WallState(places: $places, ruleNote: $ruleNote, openQuestionNote: $openQuestionNote, '
      'automationNote: $automationNote, translationNote: $translationNote, '
      'priceProblemAdded: $priceProblemAdded, quoteAutomationRemoved: $quoteAutomationRemoved, '
      'declineSlicesAdded: $declineSlicesAdded)';
}
