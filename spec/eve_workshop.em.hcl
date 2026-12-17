# Eve's workshop: the game as an event model.
# Source: Eve's workshop.html. Language: Event Modeling HCL v0.8.0.
# The companion model bike_repair_shop.em.hcl holds what the game teaches.

board {
  workflows = [
    workflow.start_workshop,
    workflow.workshop_progress,
    workflow.phrases_heard,
    workflow.select_phrase,
    workflow.continue_workshop,
    workflow.notes_in_hand,
    workflow.hang_fact_note,
    workflow.wall,
    workflow.current_question,
    workflow.answer_question,
    workflow.write_rule,
    workflow.hang_open_question,
    workflow.workshop_result,
    workflow.restart_workshop,
  ]
}

chapter "one_play_through" {
  description = <<-EOT
    A learner opens Eve's workshop, a side-scrolling game about event
    modeling across three iterations of a bicycle repair shop. In Iteration 1,
    the learner listens to Rosa and Idris, orders six facts, connects screens
    and actors to commands and read models (never drawing a read model directly
    to a command), checks information completeness, writes a Given-When-Then
    rule, adds an automation (send_price_quote) and a translation
    (translate_payment), hangs an open question, reviews hard topics, and sees
    the full board, generated shop UI, and Vertical Slice + Event Store
    architecture. In Iteration 2, customer feedback drives a bounded fix inside
    one single slice (price_to_accept) shown on the board. In Iteration 3, the
    learner deletes an obsolete slice (send_price_quote) while keeping its event
    history in the Event Store, and adds decline_price + declined_bikes to
    resolve the open hotspot, with added and removed slices shown on the board.
    Ten steps: Listen, Order, Decisions, Information, Rule, Automations, Open
    question, Review, Iter 2, Iter 3.
  EOT
  workflows = [
    workflow.start_workshop,
    workflow.workshop_progress,
    workflow.phrases_heard,
    workflow.select_phrase,
    workflow.continue_workshop,
    workflow.notes_in_hand,
    workflow.hang_fact_note,
    workflow.wall,
    workflow.current_question,
    workflow.answer_question,
    workflow.write_rule,
    workflow.hang_open_question,
    workflow.workshop_result,
  ]
}

chapter "starting_again" {
  description = "The learner restarts the game at any time. The session ends, and Eve says welcome again."
  workflows   = [workflow.restart_workshop]
}

actor "learner" {
  description   = "The person who plays the game. Selects words in a talk, hangs notes, answers questions, writes a rule and an open question, and copies the model file. Cannot change what Eve, Rosa, and Idris say."
  auth_required = false
}

bounded_context "workshop" {
  description = "One play of Eve's workshop: the facts that the learner finds, the notes on the wall, the answers, the rule, the open question, and the mistakes."

  aggregate "session" {
    description = "One play-through by one learner, from the welcome to the result. The browser keeps it under the key eve-workshop-1, so a reload continues it."
    identity    = field_type.session_id
  }

  field_type "session_id" {
    type         = "String"
    id_attribute = true
    example      = "session-1"
  }

  field_type "expert" {
    type    = "String"
    example = "rosa"
  }

  field_type "phrase" {
    type    = "String"
    example = "I receive the bike"
  }

  field_type "fact_name" {
    type    = "String"
    example = "Bike received"
  }

  field_type "place" {
    type    = "Int"
    example = 1
  }

  field_type "question_id" {
    type    = "String"
    example = "decision_for_bike_received"
  }

  field_type "option" {
    type    = "String"
    example = "Receive the bike"
  }

  field_type "topic" {
    type    = "String"
    example = "command"
  }

  field_type "eve_question" {
    type    = "String"
    example = "Is anything decided when a form opens?"
  }

  field_type "eve_reply" {
    type    = "String"
    example = "Yes. It is an order in the present. The fact is in the past."
  }

  field_type "given_case" {
    type    = "String"
    example = "The price is proposed. The customer has not answered."
  }

  field_type "when_action" {
    type    = "String"
    example = "Idris starts the repair."
  }

  field_type "then_outcome" {
    type    = "String"
    example = "Refused: “The customer has not accepted the price.”"
  }

  field_type "open_question" {
    type    = "String"
    example = "What happens when the customer declines the price?"
  }

  field_type "stage" {
    type    = "String"
    example = "listening"
  }

  field_type "step_name" {
    type    = "String"
    example = "Listen"
  }

  field_type "heard_phrase" {
    type = "Custom"

    subfield "phrase" {
      type = "String"
    }

    subfield "fact_name" {
      type     = "String"
      optional = true
    }

    subfield "struck" {
      type = "Boolean"
    }
  }

  field_type "wall_place" {
    type = "Custom"

    subfield "place" {
      type = "Int"
    }

    subfield "fact_name" {
      type     = "String"
      optional = true
    }

    subfield "decision_name" {
      type     = "String"
      optional = true
    }

    subfield "decision_actor" {
      type     = "String"
      optional = true
    }

    subfield "list_name" {
      type     = "String"
      optional = true
    }
  }

  event "workshop_started" {
    aggregate = aggregate.session
    fields    = [field_type.session_id]
  }

  event "fact_found" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.expert, field_type.phrase, field_type.fact_name]
  }

  event "phrase_struck" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.expert, field_type.phrase, field_type.eve_question]
  }

  event "stage_finished" {
    aggregate = aggregate.session
    fields    = [field_type.session_id]

    field "stage" {
      type      = field_type.stage
      generated = true
    }
  }

  event "fact_note_hung" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.fact_name, field_type.place]
  }

  event "fact_note_misplaced" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.fact_name, field_type.place]

    field "eve_question" {
      type      = field_type.eve_question
      generated = true
    }
  }

  event "question_answered" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.question_id, field_type.option]

    field "eve_reply" {
      type      = field_type.eve_reply
      generated = true
    }
  }

  event "answer_missed" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.question_id, field_type.option, field_type.topic]

    field "eve_question" {
      type      = field_type.eve_question
      generated = true
    }
  }

  event "rule_written" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.given_case, field_type.when_action, field_type.then_outcome]
  }

  event "rule_attempt_rejected" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.given_case, field_type.when_action, field_type.then_outcome]

    field "eve_question" {
      type      = field_type.eve_question
      generated = true
    }
  }

  event "open_question_hung" {
    aggregate = aggregate.session
    fields    = [field_type.session_id, field_type.open_question]
  }

  event "workshop_restarted" {
    aggregate = aggregate.session
    fields    = [field_type.session_id]
  }
}

lifecycle "session" {
  aggregate = aggregate.workshop.session

  state "listening" {
    path = "main"
  }

  state "ordering" {
    path = "main"
  }

  state "naming_decisions" {
    path = "main"
  }

  state "finding_information" {
    path = "main"
  }

  state "asking_about_rule" {
    path = "main"
  }

  state "writing_rule" {
    path = "main"
  }

  state "learning_automations" {
    path = "main"
  }

  state "asking_about_open_question" {
    path = "main"
  }

  state "writing_open_question" {
    path = "main"
  }

  state "reviewing" {
    path = "main"
  }

  state "finished" {
    path = "main"
  }

  state "iteration_two" {
    path = "main"
  }

  state "iteration_three" {
    path = "main"
  }

  state "completed" {
    path = "main"
  }

  state "restarted" {
    end  = true
    path = "cancel"
  }

  transition "start" {
    command = command.start_workshop.start_workshop
    events  = [event.workshop.workshop_started]
    before  = []
    after   = state.listening
  }

  transition "select_phrase" {
    command = command.select_phrase.select_phrase
    events  = [event.workshop.fact_found, event.workshop.phrase_struck]
    before  = [state.listening]
    after   = state.listening
  }

  transition "finish_listening" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.listening]
    after   = state.ordering
  }

  transition "hang_fact_note" {
    command = command.hang_fact_note.hang_fact_note
    events  = [event.workshop.fact_note_hung, event.workshop.fact_note_misplaced]
    before  = [state.ordering]
    after   = state.ordering
  }

  transition "finish_ordering" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.ordering]
    after   = state.naming_decisions
  }

  transition "answer_decision_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.naming_decisions]
    after   = state.naming_decisions
  }

  transition "finish_naming_decisions" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.naming_decisions]
    after   = state.finding_information
  }

  transition "answer_information_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.finding_information]
    after   = state.finding_information
  }

  transition "finish_finding_information" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.finding_information]
    after   = state.asking_about_rule
  }

  transition "answer_rule_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.asking_about_rule]
    after   = state.asking_about_rule
  }

  transition "finish_asking_about_rule" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.asking_about_rule]
    after   = state.writing_rule
  }

  transition "write_rule" {
    command = command.write_rule.write_rule
    events  = [event.workshop.rule_written, event.workshop.rule_attempt_rejected]
    before  = [state.writing_rule]
    after   = state.writing_rule
  }

  transition "finish_writing_rule" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.writing_rule]
    after   = state.learning_automations
  }

  transition "answer_automation_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.learning_automations]
    after   = state.learning_automations
  }

  transition "finish_learning_automations" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.learning_automations]
    after   = state.asking_about_open_question
  }

  transition "answer_open_question_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.asking_about_open_question]
    after   = state.asking_about_open_question
  }

  transition "finish_asking_about_open_question" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.asking_about_open_question]
    after   = state.writing_open_question
  }

  transition "hang_open_question" {
    command = command.hang_open_question.hang_open_question
    events  = [event.workshop.open_question_hung]
    before  = [state.writing_open_question]
    after   = state.reviewing
  }

  transition "answer_review_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.reviewing]
    after   = state.reviewing
  }

  transition "finish_review" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.reviewing]
    after   = state.finished
  }

  transition "start_iteration_two" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.finished]
    after   = state.iteration_two
  }

  transition "answer_iteration_two_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.iteration_two]
    after   = state.iteration_two
  }

  transition "finish_iteration_two" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.iteration_two]
    after   = state.iteration_three
  }

  transition "answer_iteration_three_question" {
    command = command.answer_question.answer_question
    events  = [event.workshop.question_answered, event.workshop.answer_missed]
    before  = [state.iteration_three]
    after   = state.iteration_three
  }

  transition "finish_iteration_three" {
    command = command.continue_workshop.continue_workshop
    events  = [event.workshop.stage_finished]
    before  = [state.iteration_three]
    after   = state.completed
  }

  transition "restart" {
    command = command.restart_workshop.restart_workshop
    events  = [event.workshop.workshop_restarted]
    before = [
      state.listening,
      state.ordering,
      state.naming_decisions,
      state.finding_information,
      state.asking_about_rule,
      state.writing_rule,
      state.learning_automations,
      state.asking_about_open_question,
      state.writing_open_question,
      state.reviewing,
      state.finished,
      state.iteration_two,
      state.iteration_three,
      state.completed,
    ]
    after = state.restarted
  }
}

state_change "start_workshop" {
  description = "Trigger: the learner opens the game. Eve says: “Welcome. I am Eve. This shop repairs bicycles, and it wants software. We write no code today. We find out what happens here. Three roles act in this shop: the shop owner, Rosa; the mechanic, Idris; and the customer, who brings a bike.” The learner selects “I am ready”. Before that, the learner can ask “What is the paper on the wall?”, and Eve answers that the wall is time, from the first moment on the left to the last one on the right. That answer records nothing. Precondition: no session runs. A reload continues the running session."
  status      = "done"

  screen "welcome" {
    actor = actor.learner
    to    = [command.start_workshop]
  }

  command "start_workshop" {
    aggregate         = aggregate.workshop.session
    creates_aggregate = true
    to                = [event.workshop.workshop_started]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }
  }

  scenario "learner_is_ready" {
    case = "happy_path"

    when {
      command = command.start_workshop
    }

    then {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_started
    }
  }
}

state_view "workshop_progress" {
  status = "done"

  readmodel "workshop_progress" {
    question = "In which of the ten steps is the learner, and which steps are done?"
    from     = [event.workshop.workshop_started, event.workshop.stage_finished, event.workshop.open_question_hung]
    to       = [screen.step_bar]

    field "current_step" {
      type = field_type.workshop.step_name
    }

    field "done_steps" {
      cardinality = "List"
      type        = field_type.workshop.step_name
    }
  }

  screen "step_bar" {
    description = "The seven steps, the current step, and the steps that are done."
    actor       = actor.learner

    field "current_step" {
      type = field_type.workshop.step_name
    }

    field "done_steps" {
      cardinality = "List"
      type        = field_type.workshop.step_name
    }
  }

  field_source {
    description = "The step of the session stage: listening is Listen, ordering is Order, naming_decisions is Decisions, finding_information is Information, asking_about_rule and writing_rule are Rule, learning_automations is Automations, asking_about_open_question and writing_open_question are Open question, reviewing and finished are Review, iteration_two is Iter 2, iteration_three and completed are Iter 3. Before the start, the step is Listen."
    inputs      = [event.workshop.workshop_started.field.session_id, event.workshop.stage_finished.field.stage, event.workshop.open_question_hung.field.session_id]
    target      = readmodel.workshop_progress.field.current_step
  }

  field_source {
    description = "Each step before the current step, in the order Listen, Order, Decisions, Information, Rule, Automations, Open question, Review, Iter 2, Iter 3. When finished, the first eight steps are done; when completed, all ten steps are done."
    inputs      = [event.workshop.stage_finished.field.stage, event.workshop.open_question_hung.field.session_id]
    target      = readmodel.workshop_progress.field.done_steps
  }

  scenario "before_the_start" {
    case          = "appear"
    empty_history = true

    then {
      examples  = [{ current_step = "Listen", done_steps = [] }]
      readmodel = readmodel.workshop_progress
    }
  }

  scenario "listening_is_done" {
    case = "change"

    given {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_started
    }

    given {
      examples = [{ session_id = "session-1", stage = "listening" }]
      event    = event.workshop.stage_finished
    }

    then {
      examples  = [{ current_step = "Order", done_steps = ["Listen"] }]
      readmodel = readmodel.workshop_progress
    }
  }

  scenario "the_open_question_leads_to_the_review" {
    case = "change"

    given {
      examples = [{ session_id = "session-1", stage = "asking_about_open_question" }]
      event    = event.workshop.stage_finished
    }

    given {
      examples = [{ session_id = "session-1", open_question = "What happens when the customer declines the price?" }]
      event    = event.workshop.open_question_hung
    }

    then {
      examples  = [{ current_step = "Review", done_steps = ["Listen", "Order", "Decisions", "Information", "Rule", "Automations", "Open question"] }]
      readmodel = readmodel.workshop_progress
    }
  }
}

state_view "phrases_heard" {
  status = "done"

  readmodel "phrases_heard" {
    question = "Which phrases of an expert has the learner found as facts or struck, and how many facts of the expert are still hidden?"
    from     = [event.workshop.fact_found, event.workshop.phrase_struck]
    to       = [screen.talk_highlights]

    field "expert" {
      type = field_type.workshop.expert
    }

    field "heard" {
      cardinality = "List"
      type        = field_type.workshop.heard_phrase
    }

    field "hidden_fact_count" {
      type = "Int"
    }
  }

  screen "talk_highlights" {
    description = "The talk of the expert. Each found phrase with its fact name. Each struck phrase as struck. Then: “<N> are still hidden.”"
    actor       = actor.learner

    field "expert" {
      type = field_type.workshop.expert
    }

    field "heard" {
      cardinality = "List"
      type        = field_type.workshop.heard_phrase
    }

    field "hidden_fact_count" {
      type = "Int"
    }
  }

  field_source {
    description = "Each selected phrase of the expert, in the order of selection: a found phrase with its fact name, a struck phrase with struck true."
    inputs      = [event.workshop.fact_found.field.phrase, event.workshop.fact_found.field.fact_name, event.workshop.phrase_struck.field.phrase]
    target      = readmodel.phrases_heard.field.heard
  }

  field_source {
    description = "Each expert holds three facts. The count is three minus the facts found in the talk of this expert."
    inputs      = [event.workshop.fact_found.field.expert]
    target      = readmodel.phrases_heard.field.hidden_fact_count
  }

  scenario "rosa_tells_nothing_yet" {
    case          = "appear"
    empty_history = true

    then {
      examples  = [{ expert = "rosa", heard = [], hidden_fact_count = 3 }]
      readmodel = readmodel.phrases_heard
    }
  }

  scenario "a_found_fact_and_a_struck_phrase" {
    case = "change"

    given {
      examples = [{ session_id = "session-1", expert = "rosa", phrase = "is often in a hurry", eve_question = "A mood is real, but the shop does not record it. What changes in the shop?" }]
      event    = event.workshop.phrase_struck
    }

    given {
      examples = [{ session_id = "session-1", expert = "rosa", phrase = "I receive the bike", fact_name = "Bike received" }]
      event    = event.workshop.fact_found
    }

    then {
      examples = [{
        expert = "rosa"
        heard = [
          { phrase = "is often in a hurry", struck = true },
          { phrase = "I receive the bike", fact_name = "Bike received", struck = false },
        ]
        hidden_fact_count = 2
      }]
      readmodel = readmodel.phrases_heard
    }
  }
}

state_change "select_phrase" {
  description = <<-EOT
    Trigger: the learner stands near an expert and reads the talk. Each
    underlined group of words can be selected. Eve asks the learner to
    select the words that tell a fact: something happened, and it changed
    the shop. Precondition: the session listens. Rosa talks first. Idris
    talks when Rosa has no hidden fact left. A found or struck phrase cannot
    be selected again.
    Rosa: “A customer comes in and [is often in a hurry]. Then [I receive
    the bike]. Later, [the customer accepts the price]. Each evening, [I
    look into my book]. At the end, [I give the bike back].”
    Idris: “First, [I put on my gloves]. Then [I tell the customer the
    price]. My [screen turns green], and [I start the repair]. After an
    hour or a day, [I finish it].”
    A struck phrase is a mistake about the topic fact.
  EOT
  status      = "done"

  screen "expert_talk" {
    actor  = actor.learner
    fields = [field_type.workshop.expert, field_type.workshop.phrase]
    to     = [command.select_phrase]
  }

  command "select_phrase" {
    aggregate = aggregate.workshop.session
    fields    = [field_type.workshop.expert, field_type.workshop.phrase]
    to        = [event.workshop.fact_found, event.workshop.phrase_struck]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }
  }

  field_source {
    description = "Each fact phrase names one fact: “I receive the bike” is Bike received, “the customer accepts the price” is Price accepted, “I give the bike back” is Bike returned, “I tell the customer the price” is Price proposed, “I start the repair” is Repair started, and “I finish it” is Repair finished."
    inputs      = [command.select_phrase.field.phrase]
    target      = event.workshop.fact_found.field.fact_name
  }

  field_source {
    description = "Eve's question for each phrase that tells no fact: “is often in a hurry” gives “A mood is real, but the shop does not record it. What changes in the shop?”; “I look into my book” gives “What is different after a look into a book?”; “I put on my gloves” gives “Does Rosa ask about this next week?”; “screen turns green” gives “A color is how it looks. What happened in the shop?”"
    inputs      = [command.select_phrase.field.phrase]
    target      = event.workshop.phrase_struck.field.eve_question
  }

  scenario "a_phrase_tells_a_fact" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_started
    }

    when {
      examples = [{ expert = "rosa", phrase = "I receive the bike" }]
      command  = command.select_phrase
    }

    then {
      examples = [{ session_id = "session-1", expert = "rosa", phrase = "I receive the bike", fact_name = "Bike received" }]
      event    = event.workshop.fact_found
    }
  }

  scenario "a_mood_is_not_a_fact" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_started
    }

    when {
      examples = [{ expert = "rosa", phrase = "is often in a hurry" }]
      command  = command.select_phrase
    }

    then {
      examples = [{ session_id = "session-1", expert = "rosa", phrase = "is often in a hurry", eve_question = "A mood is real, but the shop does not record it. What changes in the shop?" }]
      event    = event.workshop.phrase_struck
    }
  }

  scenario "a_color_is_not_a_fact" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_started
    }

    when {
      examples = [{ expert = "idris", phrase = "screen turns green" }]
      command  = command.select_phrase
    }

    then {
      examples = [{ session_id = "session-1", expert = "idris", phrase = "screen turns green", eve_question = "A color is how it looks. What happened in the shop?" }]
      event    = event.workshop.phrase_struck
    }
  }
}

state_change "continue_workshop" {
  description = <<-EOT
    Trigger: Eve offers the button that ends a stage. Advances listening ->
    ordering -> naming_decisions -> finding_information -> asking_about_rule ->
    writing_rule -> learning_automations -> asking_about_open_question ->
    writing_open_question, and reviewing -> finished -> iteration_two ->
    iteration_three -> completed.
    A Continue that only closes Eve's reply inside a stage records nothing.
  EOT
  status      = "done"

  screen "eve_continue" {
    actor = actor.learner
    to    = [command.continue_workshop]
  }

  command "continue_workshop" {
    aggregate = aggregate.workshop.session
    to        = [event.workshop.stage_finished]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }
  }

  scenario "six_facts_go_to_the_wall" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_started
    }

    given {
      examples = [
        { session_id = "session-1", expert = "rosa", phrase = "I receive the bike", fact_name = "Bike received" },
        { session_id = "session-1", expert = "rosa", phrase = "the customer accepts the price", fact_name = "Price accepted" },
        { session_id = "session-1", expert = "rosa", phrase = "I give the bike back", fact_name = "Bike returned" },
        { session_id = "session-1", expert = "idris", phrase = "I tell the customer the price", fact_name = "Price proposed" },
        { session_id = "session-1", expert = "idris", phrase = "I start the repair", fact_name = "Repair started" },
        { session_id = "session-1", expert = "idris", phrase = "I finish it", fact_name = "Repair finished" },
      ]
      event = event.workshop.fact_found
    }

    when {
      command = command.continue_workshop
    }

    then {
      examples = [{ session_id = "session-1", stage = "listening" }]
      event    = event.workshop.stage_finished
    }
  }
}

state_view "notes_in_hand" {
  status = "done"

  readmodel "notes_in_hand" {
    question = "Which fact notes does the learner still hold in the hand?"
    from     = [event.workshop.fact_found, event.workshop.fact_note_hung]
    to       = [screen.hand_of_notes]

    field "notes" {
      cardinality = "List"
      type        = field_type.workshop.fact_name
    }
  }

  screen "hand_of_notes" {
    description = "Eve: “Time goes from left to right along the wall. Take a note, then select its place.” The fact notes in the hand."
    actor       = actor.learner

    field "notes" {
      cardinality = "List"
      type        = field_type.workshop.fact_name
    }
  }

  field_source {
    description = "The found facts that do not hang on the wall yet, always in this order: Price accepted, Bike received, Bike returned, Repair started, Price proposed, Repair finished."
    inputs      = [event.workshop.fact_found.field.fact_name, event.workshop.fact_note_hung.field.fact_name]
    target      = readmodel.notes_in_hand.field.notes
  }

  scenario "six_notes_in_the_hand" {
    case = "appear"

    given {
      examples = [
        { session_id = "session-1", expert = "rosa", phrase = "I receive the bike", fact_name = "Bike received" },
        { session_id = "session-1", expert = "rosa", phrase = "the customer accepts the price", fact_name = "Price accepted" },
        { session_id = "session-1", expert = "rosa", phrase = "I give the bike back", fact_name = "Bike returned" },
        { session_id = "session-1", expert = "idris", phrase = "I tell the customer the price", fact_name = "Price proposed" },
        { session_id = "session-1", expert = "idris", phrase = "I start the repair", fact_name = "Repair started" },
        { session_id = "session-1", expert = "idris", phrase = "I finish it", fact_name = "Repair finished" },
      ]
      event = event.workshop.fact_found
    }

    then {
      examples  = [{ notes = ["Price accepted", "Bike received", "Bike returned", "Repair started", "Price proposed", "Repair finished"] }]
      readmodel = readmodel.notes_in_hand
    }
  }

  scenario "a_hung_note_leaves_the_hand" {
    case = "disappear"

    given {
      examples = [
        { session_id = "session-1", expert = "rosa", phrase = "I receive the bike", fact_name = "Bike received" },
        { session_id = "session-1", expert = "rosa", phrase = "the customer accepts the price", fact_name = "Price accepted" },
      ]
      event = event.workshop.fact_found
    }

    given {
      examples = [{ session_id = "session-1", fact_name = "Bike received", place = 1 }]
      event    = event.workshop.fact_note_hung
    }

    then {
      examples  = [{ notes = ["Price accepted"] }]
      readmodel = readmodel.notes_in_hand
    }
  }
}

state_change "hang_fact_note" {
  description = <<-EOT
    Trigger: the learner takes a note from the hand and selects a place on
    the wall, or stands at a place and selects “Hang it here, at place N”.
    Precondition: the session orders the facts. The correct place of each
    fact is its moment in time: 1 Bike received, 2 Price proposed, 3 Price
    accepted, 4 Repair started, 5 Repair finished, 6 Bike returned. A hung
    note lights its place.
    A note at a wrong place stays in the hand, and Eve asks a question.
    Too early: Price proposed “Can Idris tell a price before the bike is in
    the shop?”; Price accepted “Can a customer accept a price that nobody
    proposed?”; Repair started “What must the customer say before the
    repair starts?”; Repair finished “Can a repair finish before it
    starts?”; Bike returned “Is the repair finished at this point?”.
    Too late: Bike received “What can happen in the shop before the bike is
    there?”; Price proposed “What does the customer accept if there is no
    price yet?”; Price accepted “May Idris repair the bike before this?”;
    Repair started “What does Idris finish if he did not start?”; Repair
    finished “Is the bike still in the shop after its return?”.
    A misplaced note is a mistake about the topic order.
  EOT
  status      = "done"

  screen "wall_place" {
    actor = actor.learner
    to    = [command.hang_fact_note]

    field "fact_name" {
      type     = field_type.workshop.fact_name
      optional = true
    }

    field "place" {
      type = field_type.workshop.place
    }
  }

  command "hang_fact_note" {
    aggregate = aggregate.workshop.session
    to        = [event.workshop.fact_note_hung, event.workshop.fact_note_misplaced]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }

    field "fact_name" {
      type     = field_type.workshop.fact_name
      optional = true
    }

    field "place" {
      type = field_type.workshop.place
    }
  }

  scenario "a_note_at_its_moment" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1", stage = "listening" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ fact_name = "Bike received", place = 1 }]
      command  = command.hang_fact_note
    }

    then {
      examples = [{ session_id = "session-1", fact_name = "Bike received", place = 1 }]
      event    = event.workshop.fact_note_hung
    }
  }

  scenario "a_note_too_early" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1", stage = "listening" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ fact_name = "Price accepted", place = 1 }]
      command  = command.hang_fact_note
    }

    then {
      examples = [{ session_id = "session-1", fact_name = "Price accepted", place = 1, eve_question = "Can a customer accept a price that nobody proposed?" }]
      event    = event.workshop.fact_note_misplaced
    }
  }

  scenario "a_note_too_late" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1", stage = "listening" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ fact_name = "Bike received", place = 2 }]
      command  = command.hang_fact_note
    }

    then {
      examples = [{ session_id = "session-1", fact_name = "Bike received", place = 2, eve_question = "What can happen in the shop before the bike is there?" }]
      event    = event.workshop.fact_note_misplaced
    }
  }

  scenario "no_note_in_the_hand" {
    case = "refused_input"

    given {
      examples = [{ session_id = "session-1", stage = "listening" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ place = 3 }]
      command  = command.hang_fact_note
    }

    then {
      error = "Which fact do you want to hang there? Take a note first."
    }
  }
}

state_view "wall" {
  status = "planned"

  readmodel "wall" {
    question = "What does the paper wall show now?"
    from     = [event.workshop.fact_note_hung, event.workshop.question_answered, event.workshop.stage_finished, event.workshop.rule_written, event.workshop.open_question_hung]
    to       = [screen.paper_wall]

    field "places" {
      cardinality = "List"
      type        = field_type.workshop.wall_place
    }

    field "rule_note" {
      type = "Boolean"
    }

    field "open_question_note" {
      type = "Boolean"
    }

    field "automation_note" {
      type = "Boolean"
    }

    field "translation_note" {
      type = "Boolean"
    }

    field "price_problem_added" {
      type = "Boolean"
    }

    field "quote_automation_removed" {
      type = "Boolean"
    }

    field "decline_slices_added" {
      type = "Boolean"
    }
  }

  screen "paper_wall" {
    description = "Six places in time order. Read models connect up to screens with attached actor stickies, and commands start down from screens with attached actor stickies (never directly from a read model to a command). Translations flow from an external event to a read model, then to a translating automation gear, then to a local command and event. Also shows Iteration 2 updated slice (price_to_accept) and Iteration 3 removed (send_price_quote) and added (decline_price, declined_bikes) slices directly on the board."
    actor       = actor.learner

    field "places" {
      cardinality = "List"
      type        = field_type.workshop.wall_place
    }

    field "rule_note" {
      type = "Boolean"
    }

    field "open_question_note" {
      type = "Boolean"
    }

    field "automation_note" {
      type = "Boolean"
    }

    field "translation_note" {
      type = "Boolean"
    }

    field "price_problem_added" {
      type = "Boolean"
    }

    field "quote_automation_removed" {
      type = "Boolean"
    }

    field "decline_slices_added" {
      type = "Boolean"
    }
  }

  field_source {
    description = <<-EOT
      Six places. A place has its fact name when the note hangs there.
      Decision of each place, with its role: 1 Receive the bike (Shop owner,
      Rosa), 2 Propose a price (Mechanic, Idris), 3 Accept the price
      (Customer), 4 Start the repair (Mechanic, Idris), 5 Finish the repair
      (Mechanic, Idris), 6 Return the bike (Shop owner, Rosa). The decision
      of place 1 shows after decision_for_bike_received is answered, and of
      place 2 after decision_for_price_proposed. When the stage
      naming_decisions ends, Eve writes all six. List names show after
      source_of_phone_number is answered: Bikes to check after place 1,
      Repairs to start after place 3, Bikes to return after place 5.
    EOT
    inputs      = [event.workshop.fact_note_hung.field.fact_name, event.workshop.question_answered.field.question_id, event.workshop.stage_finished.field.stage]
    target      = readmodel.wall.field.places
  }

  field_source {
    description = "True when the rule is written. The note reads: Rule. No repair without an accepted price."
    inputs      = [event.workshop.rule_written.field.session_id]
    target      = readmodel.wall.field.rule_note
  }

  field_source {
    description = "True when the open question hangs. The pink note on the wall always reads “Customer says no?”, whatever the learner wrote."
    inputs      = [event.workshop.open_question_hung.field.session_id]
    target      = readmodel.wall.field.open_question_note
  }

  field_source {
    description = "True when automation_for_quote is answered. Shows quotes_to_send -> quote_sender gear -> send_price_quote -> Quote sent."
    inputs      = [event.workshop.question_answered.field.question_id]
    target      = readmodel.wall.field.automation_note
  }

  field_source {
    description = "True when translation_for_payment is answered. Shows external payment_captured -> captured_payments_to_record read model -> payment_translator automation gear -> record_payment -> Repair paid."
    inputs      = [event.workshop.question_answered.field.question_id]
    target      = readmodel.wall.field.translation_note
  }

  field_source {
    description = "True when iter2_bounded_slice is answered. Highlights the single updated price_to_accept slice (+ problem from Bike received) on the board."
    inputs      = [event.workshop.question_answered.field.question_id]
    target      = readmodel.wall.field.price_problem_added
  }

  field_source {
    description = "True when iter3_delete_slice is answered. Marks the removed send_price_quote automation slice on the board while keeping historical Quote sent in the Event Store."
    inputs      = [event.workshop.question_answered.field.question_id]
    target      = readmodel.wall.field.quote_automation_removed
  }

  field_source {
    description = "True when iter3_add_decline is answered. Replaces the open hotspot on the board with the newly added decline_price and declined_bikes slices."
    inputs      = [event.workshop.question_answered.field.question_id]
    target      = readmodel.wall.field.decline_slices_added
  }

  scenario "the_first_note_lights_its_place" {
    case = "appear"

    given {
      examples = [{ session_id = "session-1", fact_name = "Bike received", place = 1 }]
      event    = event.workshop.fact_note_hung
    }

    then {
      examples = [{
        places = [
          { place = 1, fact_name = "Bike received" },
          { place = 2 },
          { place = 3 },
          { place = 4 },
          { place = 5 },
          { place = 6 },
        ]
        rule_note          = false
        open_question_note = false
      }]
      readmodel = readmodel.wall
    }
  }

  scenario "eve_writes_the_other_decisions" {
    case = "change"

    given {
      examples = [
        { session_id = "session-1", fact_name = "Bike received", place = 1 },
        { session_id = "session-1", fact_name = "Price proposed", place = 2 },
        { session_id = "session-1", fact_name = "Price accepted", place = 3 },
        { session_id = "session-1", fact_name = "Repair started", place = 4 },
        { session_id = "session-1", fact_name = "Repair finished", place = 5 },
        { session_id = "session-1", fact_name = "Bike returned", place = 6 },
      ]
      event = event.workshop.fact_note_hung
    }

    given {
      examples = [{ session_id = "session-1", stage = "naming_decisions" }]
      event    = event.workshop.stage_finished
    }

    then {
      examples = [{
        places = [
          { place = 1, fact_name = "Bike received", decision_name = "Receive the bike", decision_actor = "Shop owner, Rosa" },
          { place = 2, fact_name = "Price proposed", decision_name = "Propose a price", decision_actor = "Mechanic, Idris" },
          { place = 3, fact_name = "Price accepted", decision_name = "Accept the price", decision_actor = "Customer" },
          { place = 4, fact_name = "Repair started", decision_name = "Start the repair", decision_actor = "Mechanic, Idris" },
          { place = 5, fact_name = "Repair finished", decision_name = "Finish the repair", decision_actor = "Mechanic, Idris" },
          { place = 6, fact_name = "Bike returned", decision_name = "Return the bike", decision_actor = "Shop owner, Rosa" },
        ]
        rule_note          = false
        open_question_note = false
      }]
      readmodel = readmodel.wall
    }
  }

  scenario "the_rule_note_hangs" {
    case = "change"

    given {
      examples = [{ session_id = "session-1", given_case = "The price is proposed. The customer has not answered.", when_action = "Idris starts the repair.", then_outcome = "Refused: “The customer has not accepted the price.”" }]
      event    = event.workshop.rule_written
    }

    then {
      examples = [{
        places = [
          { place = 1 },
          { place = 2 },
          { place = 3 },
          { place = 4 },
          { place = 5 },
          { place = 6 },
        ]
        rule_note          = true
        open_question_note = false
      }]
      readmodel = readmodel.wall
    }
  }
}

state_view "current_question" {
  status = "done"

  readmodel "current_question" {
    question = "Which question does the learner answer now, and which of its options are already struck?"
    from     = [event.workshop.stage_finished, event.workshop.question_answered, event.workshop.answer_missed, event.workshop.open_question_hung, event.workshop.phrase_struck, event.workshop.fact_note_misplaced, event.workshop.rule_attempt_rejected]
    to       = [screen.question_prompt]

    field "question_id" {
      type     = field_type.workshop.question_id
      optional = true
    }

    field "struck_options" {
      cardinality = "List"
      type        = field_type.workshop.option
    }

    field "review_intro" {
      type     = "String"
      optional = true
    }
  }

  screen "question_prompt" {
    description = "The speaker, the question, and three options. A struck option cannot be selected."
    actor       = actor.learner

    field "question_id" {
      type     = field_type.workshop.question_id
      optional = true
    }

    field "struck_options" {
      cardinality = "List"
      type        = field_type.workshop.option
    }

    field "review_intro" {
      type     = "String"
      optional = true
    }
  }

  field_source {
    description = <<-EOT
      The first unanswered question of the stage. naming_decisions:
      decision_for_bike_received, then decision_for_price_proposed.
      finding_information: source_of_phone_number. asking_about_rule:
      question_for_disagreement. learning_automations: automation_for_quote,
      then translation_for_payment. asking_about_open_question:
      customer_declines_price. reviewing: up to four mistake topics from fact,
      order, command, information, rule, automation, translation, open_question
      (or review_information if none). iteration_two:
      iter2_information_completeness, then iter2_bounded_slice.
      iteration_three: iter3_delete_slice, then iter3_add_decline. Other stages
      have no question.
    EOT
    inputs      = [event.workshop.stage_finished.field.stage, event.workshop.question_answered.field.question_id, event.workshop.open_question_hung.field.session_id, event.workshop.phrase_struck.field.session_id, event.workshop.fact_note_misplaced.field.session_id, event.workshop.answer_missed.field.topic, event.workshop.rule_attempt_rejected.field.session_id]
    target      = readmodel.current_question.field.question_id
  }

  field_source {
    description = "The missed options of the current question. A new question starts with none."
    inputs      = [event.workshop.answer_missed.field.option, event.workshop.question_answered.field.question_id, event.workshop.stage_finished.field.stage]
    target      = readmodel.current_question.field.struck_options
  }

  field_source {
    description = "Only with the first review question. After any mistake: “Some answers were not easy for you. I ask again, with another business.” Without a mistake: “Each first answer was correct. One more question, with another business.”"
    inputs      = [event.workshop.open_question_hung.field.session_id, event.workshop.phrase_struck.field.session_id, event.workshop.fact_note_misplaced.field.session_id, event.workshop.answer_missed.field.topic, event.workshop.rule_attempt_rejected.field.session_id]
    target      = readmodel.current_question.field.review_intro
  }

  scenario "the_first_decision_question" {
    case = "appear"

    given {
      examples = [{ session_id = "session-1", stage = "ordering" }]
      event    = event.workshop.stage_finished
    }

    then {
      examples  = [{ question_id = "decision_for_bike_received", struck_options = [] }]
      readmodel = readmodel.current_question
    }
  }

  scenario "a_missed_option_is_struck" {
    case = "change"

    given {
      examples = [{ session_id = "session-1", stage = "ordering" }]
      event    = event.workshop.stage_finished
    }

    given {
      examples = [{ session_id = "session-1", question_id = "decision_for_bike_received", option = "Open the form", topic = "command", eve_question = "Is anything decided when a form opens?" }]
      event    = event.workshop.answer_missed
    }

    then {
      examples  = [{ question_id = "decision_for_bike_received", struck_options = ["Open the form"] }]
      readmodel = readmodel.current_question
    }
  }

  scenario "the_review_asks_about_hard_topics" {
    case = "change"

    given {
      examples = [{ session_id = "session-1", fact_name = "Price accepted", place = 1, eve_question = "Can a customer accept a price that nobody proposed?" }]
      event    = event.workshop.fact_note_misplaced
    }

    given {
      examples = [{ session_id = "session-1", question_id = "source_of_phone_number", option = "Rosa remembers the number", topic = "information", eve_question = "What happens on the day when Rosa is ill?" }]
      event    = event.workshop.answer_missed
    }

    given {
      examples = [{ session_id = "session-1", open_question = "What happens when the customer declines the price?" }]
      event    = event.workshop.open_question_hung
    }

    then {
      examples  = [{ question_id = "review_order", struck_options = [], review_intro = "Some answers were not easy for you. I ask again, with another business." }]
      readmodel = readmodel.current_question
    }
  }

  scenario "no_mistake_gives_one_review_question" {
    case = "change"

    given {
      examples = [{ session_id = "session-1", open_question = "What happens when the customer declines the price?" }]
      event    = event.workshop.open_question_hung
    }

    then {
      examples  = [{ question_id = "review_information", struck_options = [], review_intro = "Each first answer was correct. One more question, with another business." }]
      readmodel = readmodel.current_question
    }
  }
}

state_change "answer_question" {
  description = <<-EOT
    Trigger: the speaker asks a question with three options, and the
    learner selects one. Precondition: the session is in a question stage,
    and the option is not struck. A correct option gives Eve's reply. A
    wrong option is struck, gives Eve's question, and is a mistake about
    the topic of the question. The question content:
    decision_for_bike_received (Eve, topic command): “Orange notes are
    facts. A decision comes before each fact. In this shop, a person in a
    role makes it; in other systems, the software can decide. Which
    decision leads to Bike received?” Open the form: “Is anything decided
    when a form opens?” / Receive the bike, correct: “Yes. It is an order in the
    present. The fact is in the past.” / Bike received: “This already
    happened. What did Rosa want to do one moment before?”
    decision_for_price_proposed (Eve, topic command): “And which decision
    leads to Price proposed?” Save the price in the database: “Does Idris
    talk about a database? Use his words.” / Look at the bike: “To look
    changes nothing. What does Idris do after the look?” / Propose a
    price, correct: “Yes. You understand it. I write the other four blue
    notes for you.”
    source_of_phone_number (Rosa, topic information): “When a bike is
    ready, I look at my list and call the customer. The list must show me
    the phone number.” The list gets the number from the database: “And
    who told the database? Look at the orange notes. Which one holds a
    phone number?” / Rosa writes the number down when she receives the
    bike, correct: “Yes. A list shows only what a fact holds. Now the fact
    Bike received holds the phone number, and the list is complete.” /
    Rosa remembers the number: “What happens on the day when Rosa is ill?”
    question_for_disagreement (Idris, topic rule): “Rosa says that I can
    start when the bike is here. I do not agree. I start when the customer
    says yes.” Who of you is right?: “Then one of them must lose. Which
    question gives you a fact and not an opinion?” / Shall the software
    decide it?: “The software knows only the rules that you give it. Where
    does the rule come from?” / What happened the last time when somebody
    started without a yes?, correct: “Idris says: The customer refused to
    pay 180 euros. Rosa lost the money. One real case shows the rule.”
    customer_declines_price (Eve, topic open_question): “One path is still
    dark. What happens when the customer says no to the price? No expert
    told us.” The customer pays 20 euros for the check: “Who said 20
    euros? A guess on the wall looks like a fact.” / The customer pays
    nothing: “It is possible. But did Rosa say it, or do you hope it?” / I
    ask Rosa, correct: “Rosa says: Hm. I never thought about it. I must
    talk with Idris first. So nobody knows the answer today.”
    Review questions (Eve, topic review; a review mistake is never asked
    again): review_fact “Now a dentist. Which one is an event?” Calendar
    opened / Appointment canceled, correct / Patient is afraid.
    review_order “Now an invoice. Which event comes first?” Reminder sent /
    Invoice paid / Invoice sent, correct. review_command “Now a dentist.
    Which one is a command?” Cancel the appointment, correct / Appointment
    canceled / Appointments of today. review_information “A list must show
    the birthday of a patient. No event holds it. What do you do?” I find
    the moment when somebody says it, correct / I leave the field empty /
    I take it from the database. review_rule “Two experts do not agree.
    Which question helps first?” How does it work normally? / When did
    this go wrong the last time?, correct / Do we need this rule?
    review_open_question “An expert does not know the answer. What goes on
    the wall?” The most probable answer / A pink note with the question,
    correct / Nothing.
  EOT
  status      = "planned"

  screen "question_card" {
    actor  = actor.learner
    fields = [field_type.workshop.question_id, field_type.workshop.option]
    to     = [command.answer_question]
  }

  command "answer_question" {
    aggregate = aggregate.workshop.session
    fields    = [field_type.workshop.question_id, field_type.workshop.option]
    to        = [event.workshop.question_answered, event.workshop.answer_missed]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }
  }

  field_source {
    description = "decision_for_bike_received and decision_for_price_proposed: command. source_of_phone_number: information. question_for_disagreement: rule. automation_for_quote: automation. translation_for_payment: translation. customer_declines_price: open_question. iter2_* and iter3_* and review_*: review."
    inputs      = [command.answer_question.field.question_id]
    target      = event.workshop.answer_missed.field.topic
  }

  scenario "the_decision_before_the_fact" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1", stage = "ordering" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ question_id = "decision_for_bike_received", option = "Receive the bike" }]
      command  = command.answer_question
    }

    then {
      examples = [{ session_id = "session-1", question_id = "decision_for_bike_received", option = "Receive the bike", eve_reply = "Yes. It is an order in the present. The fact is in the past." }]
      event    = event.workshop.question_answered
    }
  }

  scenario "a_form_decides_nothing" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1", stage = "ordering" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ question_id = "decision_for_bike_received", option = "Open the form" }]
      command  = command.answer_question
    }

    then {
      examples = [{ session_id = "session-1", question_id = "decision_for_bike_received", option = "Open the form", topic = "command", eve_question = "Is anything decided when a form opens?" }]
      event    = event.workshop.answer_missed
    }
  }

  scenario "the_phone_number_starts_in_a_fact" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1", stage = "naming_decisions" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ question_id = "source_of_phone_number", option = "Rosa writes the number down when she receives the bike" }]
      command  = command.answer_question
    }

    then {
      examples = [{ session_id = "session-1", question_id = "source_of_phone_number", option = "Rosa writes the number down when she receives the bike", eve_reply = "Yes. A list shows only what a fact holds. Now the fact Bike received holds the phone number, and the list is complete." }]
      event    = event.workshop.question_answered
    }
  }

  scenario "a_guess_looks_like_a_fact" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1", stage = "learning_automations" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ question_id = "customer_declines_price", option = "The customer pays 20 euros for the check" }]
      command  = command.answer_question
    }

    then {
      examples = [{ session_id = "session-1", question_id = "customer_declines_price", option = "The customer pays 20 euros for the check", topic = "open_question", eve_question = "Who said 20 euros? A guess on the wall looks like a fact." }]
      event    = event.workshop.answer_missed
    }
  }
}

state_change "write_rule" {
  description = <<-EOT
    Trigger: Eve says “Now write the rule, so that nobody can read it in
    two ways. Protect Rosa's money.” The learner selects one Given, one
    When, and one Then, and selects “Try the rule” when all three are
    selected. Precondition: the session writes the rule.
    Given: “The price is proposed. The customer has not answered.” / “The
    customer has accepted the price.” / “Idris has time.”
    When: “Idris starts the repair.” / “Rosa opens her list.”
    Then: “Refused: “The customer has not accepted the price.”” /
    “Repair started.” / “A red warning appears.”
    Eve checks in this order. When Rosa opens her list: “To open a list
    changes nothing. Which action costs money?” Given Idris has time:
    “Which orange note tells you that Idris has time?” Then a red warning:
    “A color is not a rule. Does the repair start, or not?” Given no answer
    and Then repair started: “Then Rosa loses 180 euros again. Do you want
    that?” Given accepted and Then refused: “The customer said yes. Why do
    you stop Idris?” Each of these is a mistake about the topic rule.
    Given accepted, When Idris starts, Then repair started is true but is
    not the rule; it is no mistake. Given no answer, When Idris starts,
    Then refused is the rule: “Yes. Each person reads it in the same way,
    and a machine can test it.”
  EOT
  status      = "done"

  screen "rule_editor" {
    actor  = actor.learner
    fields = [field_type.workshop.given_case, field_type.workshop.when_action, field_type.workshop.then_outcome]
    to     = [command.write_rule]
  }

  command "write_rule" {
    aggregate = aggregate.workshop.session
    fields    = [field_type.workshop.given_case, field_type.workshop.when_action, field_type.workshop.then_outcome]
    to        = [event.workshop.rule_written, event.workshop.rule_attempt_rejected]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }
  }

  scenario "the_rule_protects_the_money" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1", stage = "asking_about_rule" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ given_case = "The price is proposed. The customer has not answered.", when_action = "Idris starts the repair.", then_outcome = "Refused: “The customer has not accepted the price.”" }]
      command  = command.write_rule
    }

    then {
      examples = [{ session_id = "session-1", given_case = "The price is proposed. The customer has not answered.", when_action = "Idris starts the repair.", then_outcome = "Refused: “The customer has not accepted the price.”" }]
      event    = event.workshop.rule_written
    }
  }

  scenario "rosa_loses_the_money_again" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1", stage = "asking_about_rule" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ given_case = "The price is proposed. The customer has not answered.", when_action = "Idris starts the repair.", then_outcome = "Repair started." }]
      command  = command.write_rule
    }

    then {
      examples = [{ session_id = "session-1", given_case = "The price is proposed. The customer has not answered.", when_action = "Idris starts the repair.", then_outcome = "Repair started.", eve_question = "Then Rosa loses 180 euros again. Do you want that?" }]
      event    = event.workshop.rule_attempt_rejected
    }
  }

  scenario "a_list_changes_nothing" {
    case = "alternative_path"

    given {
      examples = [{ session_id = "session-1", stage = "asking_about_rule" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ given_case = "The customer has accepted the price.", when_action = "Rosa opens her list.", then_outcome = "Repair started." }]
      command  = command.write_rule
    }

    then {
      examples = [{ session_id = "session-1", given_case = "The customer has accepted the price.", when_action = "Rosa opens her list.", then_outcome = "Repair started.", eve_question = "To open a list changes nothing. Which action costs money?" }]
      event    = event.workshop.rule_attempt_rejected
    }
  }

  scenario "the_good_case_is_not_the_rule" {
    case = "refused_input"

    given {
      examples = [{ session_id = "session-1", stage = "asking_about_rule" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ given_case = "The customer has accepted the price.", when_action = "Idris starts the repair.", then_outcome = "Repair started." }]
      command  = command.write_rule
    }

    then {
      error = "This is true, and it is the good case. Which case protects the money?"
    }

    comment {
      description = "Eve asks, but the game records no mistake for the good case."
    }
  }
}

state_change "hang_open_question" {
  description = "Trigger: Eve says “A good wall shows what nobody knows. Write the question, in your own words.” The editor starts with “What happens when the customer declines the price?” and takes at most 180 characters. The learner selects “Hang the pink note”. Precondition: the session writes the open question. The review starts at once."
  status      = "done"

  screen "pink_note" {
    actor  = actor.learner
    fields = [field_type.workshop.open_question]
    to     = [command.hang_open_question]
  }

  command "hang_open_question" {
    aggregate = aggregate.workshop.session
    fields    = [field_type.workshop.open_question]
    to        = [event.workshop.open_question_hung]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }
  }

  field_source {
    description = "The text without leading and trailing spaces, cut after 180 characters. An empty text becomes “What happens when the customer declines the price?”."
    inputs      = [command.hang_open_question.field.open_question]
    target      = event.workshop.open_question_hung.field.open_question
  }

  scenario "the_question_in_own_words" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1", stage = "asking_about_open_question" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ open_question = "  Does a customer who says no pay for the check?  " }]
      command  = command.hang_open_question
    }

    then {
      examples = [{ session_id = "session-1", open_question = "Does a customer who says no pay for the check?" }]
      event    = event.workshop.open_question_hung
    }
  }

  scenario "an_empty_note_keeps_the_first_question" {
    case = "variant"

    given {
      examples = [{ session_id = "session-1", stage = "asking_about_open_question" }]
      event    = event.workshop.stage_finished
    }

    when {
      examples = [{ open_question = "" }]
      command  = command.hang_open_question
    }

    then {
      examples = [{ session_id = "session-1", open_question = "What happens when the customer declines the price?" }]
      event    = event.workshop.open_question_hung
    }
  }
}

state_view "workshop_result" {
  status = "done"

  readmodel "workshop_result" {
    question = "What must the learner think about again, and what is the event model file of the shop?"
    from     = [event.workshop.stage_finished, event.workshop.phrase_struck, event.workshop.fact_note_misplaced, event.workshop.answer_missed, event.workshop.rule_attempt_rejected, event.workshop.open_question_hung]
    to       = [screen.result_panel]

    field "topics_to_rethink" {
      cardinality = "List"
      type        = "String"
    }

    field "model_file" {
      type = "String"
    }
  }

  screen "result_panel" {
    description = "Eve: “The wall is lit. Think again tomorrow about <topics>.” or “You made no mistake.”, then “This is the event model of the shop, and it is a real file.” “Copy the .em.hcl file” copies the file. When the browser blocks the copy, the file text opens for selection. “Read the file” shows it. “The shop and its people are invented.” The whole wall."
    actor       = actor.learner

    field "topics_to_rethink" {
      cardinality = "List"
      type        = "String"
    }

    field "model_file" {
      type = "String"
    }
  }

  field_source {
    description = "After the review: each topic with a mistake, in the order of its first mistake. fact: what an event is. order: the order of events. command: what a command is. information: where information comes from. rule: how to find a rule. open_question: what to do with an open question. Review mistakes are not listed."
    inputs      = [event.workshop.stage_finished.field.stage, event.workshop.phrase_struck.field.session_id, event.workshop.fact_note_misplaced.field.session_id, event.workshop.answer_missed.field.topic, event.workshop.rule_attempt_rejected.field.session_id]
    target      = readmodel.workshop_result.field.topics_to_rethink
  }

  field_source {
    description = "The model of bike_repair_shop.em.hcl. The question of hotspot customer_declines_the_price is the open question of the learner, with each run of white space as one space, and escaped as an HCL string."
    inputs      = [event.workshop.open_question_hung.field.open_question]
    target      = readmodel.workshop_result.field.model_file
  }

  scenario "the_result_after_two_mistakes" {
    case = "appear"

    given {
      examples = [{ session_id = "session-1", fact_name = "Price accepted", place = 1, eve_question = "Can a customer accept a price that nobody proposed?" }]
      event    = event.workshop.fact_note_misplaced
    }

    given {
      examples = [{ session_id = "session-1", question_id = "source_of_phone_number", option = "Rosa remembers the number", topic = "information", eve_question = "What happens on the day when Rosa is ill?" }]
      event    = event.workshop.answer_missed
    }

    given {
      examples = [{ session_id = "session-1", open_question = "What happens when the customer declines the price?" }]
      event    = event.workshop.open_question_hung
    }

    given {
      examples = [{ session_id = "session-1", stage = "reviewing" }]
      event    = event.workshop.stage_finished
    }

    then {
      examples  = [{ topics_to_rethink = ["the order of events", "where information comes from"] }]
      readmodel = readmodel.workshop_result
    }
  }

  scenario "the_result_without_a_mistake" {
    case = "appear"

    given {
      examples = [{ session_id = "session-1", open_question = "What happens when the customer declines the price?" }]
      event    = event.workshop.open_question_hung
    }

    given {
      examples = [{ session_id = "session-1", stage = "reviewing" }]
      event    = event.workshop.stage_finished
    }

    then {
      examples  = [{ topics_to_rethink = [] }]
      readmodel = readmodel.workshop_result
    }
  }
}

state_change "restart_workshop" {
  description = "Trigger: the learner selects Restart at any time, or “Play again” on the result. Precondition: a session runs. The session ends, and Eve says welcome again. A new session starts when the learner is ready."
  status      = "done"

  screen "restart_button" {
    actor = actor.learner
    to    = [command.restart_workshop]
  }

  command "restart_workshop" {
    aggregate = aggregate.workshop.session
    to        = [event.workshop.workshop_restarted]

    field "session_id" {
      type      = field_type.workshop.session_id
      generated = true
    }
  }

  scenario "restart_in_the_middle" {
    case = "happy_path"

    given {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_started
    }

    when {
      command = command.restart_workshop
    }

    then {
      examples = [{ session_id = "session-1" }]
      event    = event.workshop.workshop_restarted
    }
  }
}

evidence_source "game_file" {
  kind     = "application"
  location = "Eve's workshop.html"
}

evidence "talk_of_the_experts" {
  certainty = "stated"
  location  = "script: const TALK, const N"
  source    = evidence_source.game_file
  on        = workflow.select_phrase
}

evidence "order_questions" {
  certainty = "stated"
  location  = "script: const EARLY, const LATE, function hang"
  source    = evidence_source.game_file
  on        = workflow.hang_fact_note
}

evidence "question_content" {
  certainty = "stated"
  location  = "script: const Q, const R"
  source    = evidence_source.game_file
  on        = workflow.answer_question
}

evidence "rule_checks" {
  certainty = "stated"
  location  = "script: const GWT, action rule"
  source    = evidence_source.game_file
  on        = workflow.write_rule
}

evidence "review_selection" {
  certainty = "stated"
  location  = "script: action pink, function panel step 6"
  source    = evidence_source.game_file
  on        = workflow.current_question
}

decision "presentation_is_not_recorded" {
  statement = "Walking along the wall, the camera, the voice of the browser, the animations, the copy to the clipboard, and a Continue that only closes Eve's reply record no fact."
  reason    = "They change only what the learner sees now. A reload of the game shows the same session without them."
}

decision "roles_before_facts" {
  statement = "Eve names the three roles in the welcome, before the learner listens: the shop owner (Rosa), the mechanic (Idris), and the customer. The wall shows the role before the name of the person."
  reason    = "The method starts at roles. The game keeps seven steps, so Eve catalogs the roles, and the learner meets them before the first fact."
  on        = workflow.start_workshop
}

decision "facts_filtered_at_selection" {
  statement = "Eve answers each selected phrase at once: a fact gets its name, and any other phrase is struck with a question."
  reason    = "The talk of the experts is the free brainstorm, and one learner selects from it. An answer at once teaches what a fact is before the next selection. A group workshop names events freely first and filters them afterwards."
  on        = workflow.select_phrase
}

decision "screens_hold_content_only" {
  statement = "The screens of this model name what the learner sees. The look of the game, such as the colors of the notes, the lamps, the marks, and the zoom, stays in the game file."
  reason    = "A screen describes content, never layout."
}

decision "continue_only_when_ready" {
  statement = "Continue has no refusal message."
  reason    = "The game shows the button that ends a stage only when the task of the stage is done, so the learner never meets a refusal."
  on        = workflow.continue_workshop
}
