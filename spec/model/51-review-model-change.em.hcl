state_change "review_model_change" {
  description = "Trigger: the reviewer asks for a review of a model review request (em-review). Precondition: the change was proposed. The review validates the head with the merge profile, lists the changed slices, and posts one comment. CI and the reviewer decide the merge."

  screen "review_request_form" {
    actor  = actor.reviewer
    fields = [field_type.collaboration.change_branch]
    to     = [command.review_model_change]
  }

  command "review_model_change" {
    aggregate = aggregate.collaboration.model_change
    fields    = [field_type.collaboration.change_branch]
    to        = [event.collaboration.model_change_reviewed]

    field "changes_model" {
      type      = "Boolean"
      generated = true
    }

    field "passes_merge_profile" {
      type      = "Boolean"
      generated = true
    }

    field "changed_slices" {
      cardinality = "List"
      type        = "String"
      generated   = true
    }

    field "review_notes" {
      cardinality = "List"
      type        = "String"
      generated   = true
    }
  }

  scenario "model_change_is_reviewed" {
    case = "happy_path"

    given {
      examples = [{
        change_branch = "model/late-fee-for-day-rentals"
        draft         = false
      }]
      event = event.collaboration.model_change_proposed
    }

    when {
      examples = [{
        change_branch        = "model/late-fee-for-day-rentals"
        changes_model        = true
        passes_merge_profile = true
        changed_slices       = ["charge_late_fee"]
      }]
      command = command.review_model_change
    }

    then {
      examples = [{
        change_branch        = "model/late-fee-for-day-rentals"
        passes_merge_profile = true
        changed_slices       = ["charge_late_fee"]
      }]
      event = event.collaboration.model_change_reviewed
    }
  }

  scenario "request_without_model_change_gets_no_comment" {
    case = "refused_input"

    given {
      examples = [{
        change_branch = "model/late-fee-for-day-rentals"
      }]
      event = event.collaboration.model_change_proposed
    }

    when {
      examples = [{
        change_branch = "model/late-fee-for-day-rentals"
        changes_model = false
      }]
      command = command.review_model_change
    }

    then {
      error = "This review request does not change the model."
    }
  }
}
