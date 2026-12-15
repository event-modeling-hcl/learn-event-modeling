state_change "answer_question" {
  description = "Trigger: on the question tour, the domain expert picks an option or writes an answer. Precondition: the question is open, or its earlier answer came back as a contradiction."

  screen "answer_form" {
    actor  = actor.domain_expert
    fields = [field_type.review.question_id]
    to     = [command.answer_question]

    field "answer" {
      type = "String"
    }
  }

  command "answer_question" {
    aggregate = aggregate.review.question
    fields    = [field_type.review.question_id]
    to        = [event.review.question_answered]

    field "answer" {
      type = "String"
    }

    field "answered_by" {
      type      = "String"
      generated = true
      pii       = true
    }
  }

  scenario "open_question_is_answered" {
    case = "happy_path"

    given {
      examples = [{
        question_id       = "late_fee_deadline"
        question_category = "rule"
      }]
      event = event.review.question_raised
    }

    when {
      examples = [{
        question_id = "late_fee_deadline"
        answer      = "One hour after closing time"
        answered_by = "Ana Lima"
      }]
      command = command.answer_question
    }

    then {
      examples = [{
        question_id = "late_fee_deadline"
        answer      = "One hour after closing time"
        answered_by = "Ana Lima"
      }]
      event = event.review.question_answered
    }
  }

  scenario "resolved_question_takes_no_new_answer" {
    case = "state_violation"

    given {
      examples = [{
        question_id = "late_fee_deadline"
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

    given {
      examples = [{
        question_id        = "late_fee_deadline"
        decision_statement = "A late fee starts one hour after closing time."
      }]
      event = event.review.answer_applied
    }

    when {
      examples = [{
        question_id = "late_fee_deadline"
        answer      = "At closing time"
      }]
      command = command.answer_question
    }

    then {
      error = "This question is resolved. Its answer is already a decision."
    }
  }
}
