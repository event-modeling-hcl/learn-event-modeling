state_change "propose_model_change" {
  description = "Trigger: the modeler asks in plain words for a change to the shared model (em-change). Precondition: the repository has its configuration. The change starts from the default branch, goes to a new branch, and opens a review request. It never writes to the default branch. The change description goes into the review request; the validation results decide only whether the change leaves and whether it is a draft."

  screen "change_request" {
    actor  = actor.modeler
    fields = [field_type.collaboration.repository]
    to     = [command.propose_model_change]

    field "change_description" {
      type = "String"
    }
  }

  command "propose_model_change" {
    aggregate         = aggregate.collaboration.model_change
    creates_aggregate = true
    fields            = [field_type.collaboration.repository]
    to                = [event.collaboration.model_change_proposed]

    field "change_branch" {
      type      = field_type.collaboration.change_branch
      generated = true
    }

    field "change_description" {
      type = "String"
    }

    field "model_changed" {
      type      = "Boolean"
      generated = true
    }

    field "has_core_errors" {
      type      = "Boolean"
      generated = true
    }

    field "passes_merge_profile" {
      type      = "Boolean"
      generated = true
    }
  }

  field_source {
    description = "The review request is a draft when the changed model fails the merge profile of the repository."
    inputs      = [command.propose_model_change.field.passes_merge_profile]
    target      = event.collaboration.model_change_proposed.field.draft
  }

  scenario "valid_change_opens_a_review_request" {
    case = "happy_path"

    when {
      examples = [{
        repository           = "acme/bike-rental"
        change_description   = "Charge a late fee one hour after closing time."
        change_branch        = "model/late-fee-for-day-rentals"
        model_changed        = true
        has_core_errors      = false
        passes_merge_profile = true
      }]
      command = command.propose_model_change
    }

    then {
      examples = [{
        change_branch      = "model/late-fee-for-day-rentals"
        repository         = "acme/bike-rental"
        review_request_url = "https://gitlab.example.com/acme/bike-rental/-/merge_requests/42"
        draft              = false
      }]
      event = event.collaboration.model_change_proposed
    }
  }

  scenario "change_that_fails_merge_profile_is_a_draft" {
    case = "variant"

    when {
      examples = [{
        repository           = "acme/bike-rental"
        change_description   = "Ask when a deposit applies to day rentals."
        change_branch        = "model/deposit-question"
        model_changed        = true
        has_core_errors      = false
        passes_merge_profile = false
      }]
      command = command.propose_model_change
    }

    then {
      examples = [{
        change_branch = "model/deposit-question"
        draft         = true
      }]
      event = event.collaboration.model_change_proposed
    }

    comment {
      description = "An open question in the model fails the strict merge profile, so a person must decide it before the request leaves draft."
    }
  }

  scenario "model_with_core_errors_stays_local" {
    case = "refused_input"

    when {
      examples = [{
        repository      = "acme/bike-rental"
        model_changed   = true
        has_core_errors = true
      }]
      command = command.propose_model_change
    }

    then {
      error = "A model with core errors never leaves Claude."
    }
  }

  scenario "request_that_changes_nothing_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        repository    = "acme/bike-rental"
        model_changed = false
      }]
      command = command.propose_model_change
    }

    then {
      error = "The request leaves the model unchanged. No review request opens."
    }
  }
}
