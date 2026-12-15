import '../slices/answer_question/module.dart';
import '../slices/continue_workshop/module.dart';
import '../slices/current_question/module.dart';
import '../slices/hang_fact_note/module.dart';
import '../slices/hang_open_question/module.dart';
import '../slices/notes_in_hand/module.dart';
import '../slices/phrases_heard/module.dart';
import '../slices/restart_workshop/module.dart';
import '../slices/select_phrase/module.dart';
import '../slices/start_workshop/module.dart';
import '../slices/wall/module.dart';
import '../slices/workshop_progress/module.dart';
import '../slices/workshop_result/module.dart';
import '../slices/write_rule/module.dart';
import 'vertical_slice.dart';

/// Returns every registered vertical slice in board order.
List<VerticalSlice> buildSliceRegistry() => const [
  StartWorkshopSlice(),
  WorkshopProgressSlice(),
  PhrasesHeardSlice(),
  SelectPhraseSlice(),
  ContinueWorkshopSlice(),
  NotesInHandSlice(),
  HangFactNoteSlice(),
  WallSlice(),
  CurrentQuestionSlice(),
  AnswerQuestionSlice(),
  WriteRuleSlice(),
  HangOpenQuestionSlice(),
  WorkshopResultSlice(),
  RestartWorkshopSlice(),
];
