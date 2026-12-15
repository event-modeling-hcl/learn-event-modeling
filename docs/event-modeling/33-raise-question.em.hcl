state_change "raise_question" {
  description = "Trigger: the modeler reads the model as a fresh business analyst and finds something unclear or missing. Precondition: the model shows the reason for the question. Questions follow the story order and use business words."

  screen "question_draft" {
    actor  = actor.modeler
    fields = [field_type.review.question_id, field_type.review.element_id, field_type.review.question_category]
    to     = [command.raise_question]

    field "wording" {
      type = "String"
    }

    field "options" {
      cardinality = "List"
      type        = "String"
    }
  }

  command "raise_question" {
    aggregate         = aggregate.review.question
    creates_aggregate = true
    fields            = [field_type.review.question_id, field_type.review.element_id, field_type.review.question_category]
    to                = [event.review.question_raised]

    field "wording" {
      type = "String"
    }

    field "options" {
      cardinality = "List"
      type        = "String"
    }
  }

  scenario "rule_question_is_raised" {
    case = "happy_path"

    when {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
        wording           = "When does a late fee start: at closing time or one hour after it?"
        options           = ["At closing time", "One hour after closing time", "Leave it"]
      }]
      command = command.raise_question
    }

    then {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "rule"
      }]
      event = event.review.question_raised
    }
  }

  scenario "question_in_model_words_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "next"
        wording           = "Which event follows the Charge Late Fee command?"
      }]
      command = command.raise_question
    }

    then {
      error = "A question uses business words, never model words such as event, command, or read model."
    }
  }

  scenario "unknown_category_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        question_id       = "late_fee_deadline"
        element_id        = "charge_late_fee"
        question_category = "other"
        wording           = "When does a late fee start?"
      }]
      command = command.raise_question
    }

    then {
      error = "A question has one of eight categories: action, data, next, rule, example, view, who, or time."
    }
  }
}
