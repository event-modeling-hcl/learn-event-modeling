state_change "write_command_scenario" {
  description = "Trigger: the group walks the cases of one command: happy path, variant, refused input, state violation, business duplicate, limit, authorization, alternative path, external failure, and compensation. Precondition: the command and its lifecycle moves exist."

  screen "command_scenario_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.scenario_id, field_type.modeling.command_id]
    to     = [command.write_command_scenario]

    field "case" {
      type = "String"
    }

    field "given_facts" {
      cardinality = "List"
      type        = "String"
    }

    field "outcome" {
      type = "String"
    }
  }

  command "write_command_scenario" {
    aggregate         = aggregate.modeling.scenario
    creates_aggregate = true
    fields            = [field_type.modeling.scenario_id, field_type.modeling.command_id]
    to                = [event.modeling.command_scenario_written]

    field "case" {
      type = "String"
    }

    field "given_facts" {
      cardinality = "List"
      type        = "String"
    }

    field "outcome" {
      type = "String"
    }
  }

  scenario "state_violation_with_readable_reason_is_written" {
    case = "happy_path"

    when {
      examples = [{
        scenario_id = "closed_shop_takes_no_rental"
        command_id  = "rent_bike"
        case        = "state_violation"
        given_facts = ["Shop Closed at 18:00"]
        outcome     = "A closed shop takes no new rentals."
      }]
      command = command.write_command_scenario
    }

    then {
      examples = [{
        scenario_id = "closed_shop_takes_no_rental"
        command_id  = "rent_bike"
        case        = "state_violation"
        outcome     = "A closed shop takes no new rentals."
      }]
      event = event.modeling.command_scenario_written
    }
  }

  scenario "placeholder_reason_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        scenario_id = "closed_shop_takes_no_rental"
        command_id  = "rent_bike"
        case        = "state_violation"
        outcome     = "ERR_SHOP_42"
      }]
      command = command.write_command_scenario
    }

    then {
      error = "A rejection reason is a short sentence that a user can read, never an identifier or a placeholder."
    }
  }
}
