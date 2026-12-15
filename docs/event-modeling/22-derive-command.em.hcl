state_change "derive_command" {
  description = "Trigger: a screen offers an action, or a processor acts inside the system. Precondition: the screens and the lifecycle states exist. Each command has one issuer and one specific role or system actor."

  screen "command_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.command_id, field_type.modeling.business_name, field_type.modeling.role_id, field_type.modeling.field_names]
    to     = [command.derive_command]

    field "issuer_id" {
      type = "String"
    }

    field "success_event_id" {
      type = field_type.modeling.business_event_id
    }
  }

  command "derive_command" {
    aggregate         = aggregate.modeling.command
    creates_aggregate = true
    fields            = [field_type.modeling.command_id, field_type.modeling.business_name, field_type.modeling.role_id, field_type.modeling.field_names]
    to                = [event.modeling.command_derived]

    field "issuer_id" {
      type = "String"
    }

    field "success_event_id" {
      type = field_type.modeling.business_event_id
    }
  }

  scenario "screen_action_becomes_a_command" {
    case = "happy_path"

    when {
      examples = [{
        command_id       = "rent_bike"
        business_name    = "Rent Bike"
        role_id          = "counter_clerk"
        field_names      = ["rental_id", "bike_id", "rider_name", "rented_at"]
        issuer_id        = "rent_bike_page"
        success_event_id = "bike_rented"
      }]
      command = command.derive_command
    }

    then {
      examples = [{
        command_id       = "rent_bike"
        role_id          = "counter_clerk"
        issuer_id        = "rent_bike_page"
        success_event_id = "bike_rented"
      }]
      event = event.modeling.command_derived
    }
  }

  scenario "generic_user_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        command_id    = "rent_bike"
        business_name = "Rent Bike"
        role_id       = "user"
        issuer_id     = "rent_bike_page"
      }]
      command = command.derive_command
    }

    then {
      error = "A command names a specific role or system actor, never a generic User."
    }
  }

  scenario "query_as_command_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        command_id    = "load_rentals"
        business_name = "Load Rentals"
        role_id       = "counter_clerk"
        issuer_id     = "open_rentals_board"
      }]
      command = command.derive_command
    }

    then {
      error = "Load Rentals only reads data. It is a read model, not a command."
    }
  }
}
