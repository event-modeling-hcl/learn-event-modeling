lifecycle "workshop" {
  aggregate = aggregate.discovery.workshop

  state "planned" {
    path = "main"
  }

  state "followed_up" {
    end  = true
    path = "main"
  }

  transition "plan_workshop" {
    command = command.plan_workshop.plan_workshop
    events  = [event.discovery.workshop_planned]
    before  = []
    after   = state.planned
  }

  transition "send_follow_up" {
    command = command.send_workshop_follow_up.send_workshop_follow_up
    events  = [event.discovery.workshop_followed_up]
    before  = [state.planned]
    after   = state.followed_up
  }
}

lifecycle "chapter" {
  aggregate = aggregate.modeling.chapter

  state "grouped" {
    path = "main"
  }

  state "ordered" {
    path = "main"
  }

  state "summarized" {
    path = "main"
  }

  transition "group_chapter" {
    command = command.group_chapter.group_chapter
    events  = [event.modeling.chapter_grouped]
    before  = []
    after   = state.grouped
  }

  transition "order_story_step" {
    command = command.order_story_step.order_story_step
    events  = [event.modeling.story_step_ordered]
    before  = [state.grouped, state.ordered, state.summarized]
    after   = state.ordered
  }

  transition "summarize_chapter" {
    command = command.summarize_chapter.summarize_chapter
    events  = [event.modeling.chapter_summarized]
    before  = [state.ordered, state.summarized]
    after   = state.summarized
  }

  invalid_transition "summarize_unordered_chapter" {
    command = command.summarize_chapter.summarize_chapter
    reason  = "Only a complete chapter gets a summary. Its steps have no story order yet."
    before  = [state.grouped]
  }
}

lifecycle "stream" {
  aggregate = aggregate.modeling.stream

  state "bounded" {
    path = "main"
  }

  state "states_mapped" {
    path = "main"
  }

  state "moves_mapped" {
    path = "main"
  }

  transition "bound_stream" {
    command = command.bound_stream.bound_stream
    events  = [event.modeling.stream_bounded]
    before  = []
    after   = state.bounded
  }

  transition "map_states" {
    command = command.map_lifecycle_states.map_lifecycle_states
    events  = [event.modeling.lifecycle_states_mapped]
    before  = [state.bounded]
    after   = state.states_mapped
  }

  transition "map_move" {
    command = command.map_lifecycle_move.map_lifecycle_move
    events  = [event.modeling.lifecycle_move_mapped]
    before  = [state.states_mapped, state.moves_mapped]
    after   = state.moves_mapped
  }

  invalid_transition "map_move_before_states" {
    command = command.map_lifecycle_move.map_lifecycle_move
    reason  = "The states of a stream come before its moves."
    before  = [state.bounded]
  }
}

lifecycle "question" {
  aggregate = aggregate.review.question

  state "open" {
    path = "main"
  }

  state "answered" {
    path = "main"
  }

  state "resolved" {
    end  = true
    path = "main"
  }

  transition "raise_question" {
    command = command.raise_question.raise_question
    events  = [event.review.question_raised]
    before  = []
    after   = state.open
  }

  transition "answer_question" {
    command = command.answer_question.answer_question
    events  = [event.review.question_answered]
    before  = [state.open, state.answered]
    after   = state.answered
  }

  transition "apply_answer" {
    command = command.apply_answer.apply_answer
    events  = [event.review.answer_applied]
    before  = [state.answered]
    after   = state.resolved
  }

  invalid_transition "answer_resolved_question" {
    command = command.answer_question.answer_question
    reason  = "This question is resolved. Its answer is already a decision."
    before  = [state.resolved]
  }

  invalid_transition "apply_open_question" {
    command = command.apply_answer.apply_answer
    reason  = "An open question has no answer to apply."
    before  = [state.open]
  }
}

lifecycle "model_change" {
  aggregate = aggregate.collaboration.model_change

  state "proposed" {
    path = "main"
  }

  state "reviewed" {
    path = "main"
  }

  state "accepted" {
    end  = true
    path = "main"
  }

  state "merged_without_proposal" {
    end  = true
    path = "main"
  }

  transition "propose_model_change" {
    command = command.propose_model_change.propose_model_change
    events  = [event.collaboration.model_change_proposed]
    before  = []
    after   = state.proposed
  }

  transition "review_model_change" {
    command = command.review_model_change.review_model_change
    events  = [event.collaboration.model_change_reviewed]
    before  = [state.proposed, state.reviewed]
    after   = state.reviewed
  }

  transition "record_accepted_change" {
    command = command.record_accepted_change.record_accepted_change
    events  = [event.collaboration.model_change_accepted]
    before  = [state.proposed, state.reviewed]
    after   = state.accepted
  }

  transition "record_merge_without_proposal" {
    command = command.record_accepted_change.record_accepted_change
    events  = [event.collaboration.model_change_merged_without_proposal]
    before  = []
    after   = state.merged_without_proposal
  }

  invalid_transition "record_accepted_change_again" {
    command = command.record_accepted_change.record_accepted_change
    reason  = "This change is already accepted."
    before  = [state.accepted]
  }
}
