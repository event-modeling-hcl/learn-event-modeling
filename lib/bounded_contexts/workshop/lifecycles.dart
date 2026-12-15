/// The states of a `session` stream in the `workshop` bounded context.
enum SessionLifecycleState {
  /// Asking about the open question path when the customer declines the price.
  askingAboutOpenQuestion,

  /// Asking Idris about the disagreement that reveals the business rule.
  askingAboutRule,

  /// Finding where the phone number on Rosa's list comes from.
  findingInformation,

  /// The review is complete and the learner sees the result and model file.
  finished,

  /// Listening to Rosa and Idris to find the six facts.
  listening,

  /// Naming the decisions before the facts on the wall.
  namingDecisions,

  /// Hanging the six fact notes in time order on the wall.
  ordering,

  /// Terminal cancel state after the learner restarts the workshop.
  restarted,

  /// Reviewing difficult topics (or one question) with another business.
  reviewing,

  /// Writing the open question for the pink note.
  writingOpenQuestion,

  /// Writing the Given-When-Then rule that protects Rosa's money.
  writingRule,
}
