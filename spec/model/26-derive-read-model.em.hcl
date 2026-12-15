state_change "derive_read_model" {
  description = "Trigger: an area of a screen shows prior state. Precondition: the screen and the streams exist. One read model serves one area and answers its natural query in business words."

  screen "read_model_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.read_model_id, field_type.modeling.business_name, field_type.modeling.screen_id]
    to     = [command.derive_read_model]

    field "question" {
      type = "String"
    }

    field "feeding_events" {
      type = field_type.modeling.event_list
    }

    field "freshness" {
      type = "String"
    }
  }

  command "derive_read_model" {
    aggregate         = aggregate.modeling.read_model
    creates_aggregate = true
    fields            = [field_type.modeling.read_model_id, field_type.modeling.business_name, field_type.modeling.screen_id]
    to                = [event.modeling.read_model_derived]

    field "question" {
      type = "String"
    }

    field "feeding_events" {
      type = field_type.modeling.event_list
    }

    field "freshness" {
      type = "String"
    }
  }

  scenario "read_model_for_a_screen_area_is_derived" {
    case = "happy_path"

    when {
      examples = [{
        read_model_id  = "open_rentals"
        business_name  = "Open Rentals"
        screen_id      = "open_rentals_board"
        question       = "Which rentals of this shop are open now?"
        feeding_events = ["bike_rented", "bike_returned"]
        freshness      = "a few seconds"
      }]
      command = command.derive_read_model
    }

    then {
      examples = [{
        read_model_id  = "open_rentals"
        screen_id      = "open_rentals_board"
        question       = "Which rentals of this shop are open now?"
        feeding_events = ["bike_rented", "bike_returned"]
      }]
      event = event.modeling.read_model_derived
    }
  }

  scenario "machinery_name_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        read_model_id = "rental_projector"
        business_name = "Rental Projector"
        screen_id     = "open_rentals_board"
      }]
      command = command.derive_read_model
    }

    then {
      error = "A read model is named for its data, such as Open Rentals, never for its machinery, such as Rental Projector."
    }
  }
}
