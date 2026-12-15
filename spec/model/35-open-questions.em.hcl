state_view "open_questions" {
  description = "The question tour: the domain expert walks the open questions of the model in story order."

  readmodel "open_questions" {
    description = "Question Raised adds a row with the element, the category, the wording, and the options. Question Answered removes the row."
    question    = "Which questions about the model wait for an answer?"
    fields      = [field_type.review.question_id, field_type.review.element_id, field_type.review.question_category]
    from        = [event.review.question_raised, event.review.question_answered]
    to          = [screen.question_tour]

    field "wording" {
      type = "String"
    }

    field "options" {
      cardinality = "List"
      type        = "String"
    }
  }

  screen "question_tour" {
    actor  = actor.domain_expert
    fields = [field_type.review.question_id, field_type.review.element_id, field_type.review.question_category]

    field "wording" {
      type = "String"
    }

    field "options" {
      cardinality = "List"
      type        = "String"
    }
  }

  scenario "raised_question_appears" {
    case = "appear"

    given {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
        wording           = "When does a late fee start: at closing time or one hour after it?"
      }]
      event = event.review.question_raised
    }

    then {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
        wording           = "When does a late fee start: at closing time or one hour after it?"
      }]
      readmodel = readmodel.open_questions
    }
  }

  scenario "answered_question_leaves_the_tour" {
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
        answer      = "One hour after closing time"
      }]
      event = event.review.question_answered
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.open_questions
    }
  }
}
