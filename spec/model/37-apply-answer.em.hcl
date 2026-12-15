automation "apply_answer" {
  description = "Worker. Each answer becomes a decision with the person as its source, a request on the element for the part that must change, and a resolved question. An answer that contradicts the model changes nothing and goes back to the person as a question."

  readmodel "answers_to_apply" {
    description = "Question Raised supplies the element and the category of the row. Question Answered opens the row with the answer. Answer Applied closes it."
    question    = "Which answered questions still wait for their decision?"
    fields      = [field_type.review.question_id, field_type.review.element_id, field_type.review.question_category]
    from        = [event.review.question_raised, event.review.question_answered, event.review.answer_applied]
    to          = [processor.answer_applier]

    field "answer" {
      type = "String"
    }
  }

  processor "answer_applier" {
    fields = [field_type.review.question_id, field_type.review.element_id, field_type.review.question_category]
    to     = [command.apply_answer]

    field "answer" {
      type = "String"
    }
  }

  command "apply_answer" {
    aggregate = aggregate.review.question
    fields    = [field_type.review.question_id]
    to        = [event.review.answer_applied]

    field "decision_statement" {
      type = "String"
    }

    field "requested_part" {
      type = "String"
    }
  }

  field_source {
    description = "The answer, stated as a decision in business words."
    inputs      = [processor.answer_applier.field.answer]
    target      = command.apply_answer.field.decision_statement
  }

  field_source {
    description = "rule and example ask for command scenarios or read model scenarios; data asks for screens, commands, events, or read models by its element; next asks for screens, events and story order, or automations; view asks for read models; action asks for commands; who asks for roles; time asks for command scenarios, or automations for work that starts by itself."
    inputs      = [processor.answer_applier.field.question_category]
    target      = command.apply_answer.field.requested_part
  }

  scenario "answer_becomes_a_decision" {
    case = "happy_path"

    given {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
      }]
      event = event.review.question_raised
    }

    given {
      examples = [{
        question_id = "late_fee_deadline"
        answer      = "One hour after closing time"
        answered_by = "Ana Lima"
      }]
      event = event.review.question_answered
    }

    when {
      processor = processor.answer_applier
    }

    then {
      examples = [{
        question_id        = "late_fee_deadline"
        decision_statement = "A late fee starts one hour after closing time."
        requested_part     = "command scenarios"
      }]
      event = event.review.answer_applied
    }
  }

  scenario "contradicting_answer_goes_back_to_the_person" {
    case = "refused_input"

    given {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
      }]
      event = event.review.question_raised
    }

    given {
      examples = [{
        question_id = "late_fee_deadline"
        answer      = "No late fee on any rental"
      }]
      event = event.review.question_answered
    }

    when {
      examples = [{
        question_id        = "late_fee_deadline"
        decision_statement = "No rental pays a late fee."
      }]
      command = command.apply_answer
    }

    then {
      error = "The answer contradicts the model. The person gets a question back with both statements as options."
    }

    comment {
      description = "The model already holds the rule that Charge Late Fee charges rentals that pass closing time."
    }
  }

  scenario "open_question_has_no_answer_to_apply" {
    case = "state_violation"

    given {
      examples = [{
        question_id = "late_fee_deadline"
      }]
      event = event.review.question_raised
    }

    when {
      examples = [{
        question_id = "late_fee_deadline"
      }]
      command = command.apply_answer
    }

    then {
      error = "An open question has no answer to apply."
    }
  }

  scenario "answered_question_waits_for_its_decision" {
    case = "appear"

    given {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
      }]
      event = event.review.question_raised
    }

    given {
      examples = [{
        question_id = "late_fee_deadline"
        answer      = "One hour after closing time"
      }]
      event = event.review.question_answered
    }

    then {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
        answer            = "One hour after closing time"
      }]
      readmodel = readmodel.answers_to_apply
    }
  }

  scenario "applied_answer_leaves_the_list" {
    case = "disappear"

    given {
      examples = [{
        question_id = "late_fee_deadline"
      }]
      event = event.review.question_raised
    }

    given {
      examples = [{
        question_id = "late_fee_deadline"
      }]
      event = event.review.question_answered
    }

    given {
      examples = [{
        question_id = "late_fee_deadline"
      }]
      event = event.review.answer_applied
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.answers_to_apply
    }
  }
}
