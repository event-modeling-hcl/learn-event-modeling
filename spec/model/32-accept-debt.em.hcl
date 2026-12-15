state_change "accept_debt" {
  description = "Trigger: the domain expert declines the fix of a finding and accepts it as debt. Precondition: a review reported the finding. The decision names the finding and its signal when one exists."

  screen "debt_acceptance" {
    actor  = actor.domain_expert
    fields = [field_type.review.element_id]
    to     = [command.accept_debt]

    field "statement" {
      type = "String"
    }

    field "reason" {
      type = "String"
    }

    field "signal" {
      type     = "String"
      optional = true
    }
  }

  command "accept_debt" {
    aggregate         = aggregate.review.decision
    creates_aggregate = true
    fields            = [field_type.review.element_id]
    to                = [event.review.debt_accepted]

    field "statement" {
      type = "String"
    }

    field "reason" {
      type = "String"
    }

    field "signal" {
      type     = "String"
      optional = true
    }
  }

  scenario "finding_is_accepted_as_debt" {
    case = "happy_path"

    when {
      examples = [{
        element_id = "open_rentals"
        statement  = "Open Rentals keeps four feeding events."
        reason     = "The clerk reads one list of open rentals."
        signal     = "EM403"
      }]
      command = command.accept_debt
    }

    then {
      examples = [{
        decision_id = "keep_open_rentals_fan_in"
        element_id  = "open_rentals"
        signal      = "EM403"
      }]
      event = event.review.debt_accepted
    }
  }

  scenario "debt_without_reason_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        element_id = "open_rentals"
        statement  = "Open Rentals keeps four feeding events."
        reason     = ""
      }]
      command = command.accept_debt
    }

    then {
      error = "A decision states its choice and its reason."
    }
  }
}
