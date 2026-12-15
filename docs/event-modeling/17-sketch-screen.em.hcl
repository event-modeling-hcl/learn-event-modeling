state_change "sketch_screen" {
  description = "Trigger: at a step of the story, a person looks at the state and decides what to do next. Precondition: the story order and the role exist. The screen describes content, never layout."

  screen "screen_sketch_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.screen_id, field_type.modeling.role_id]
    to     = [command.sketch_screen]

    field "shown_fields" {
      type = field_type.modeling.field_names
    }

    field "entered_fields" {
      type = field_type.modeling.field_names
    }

    field "actions" {
      cardinality = "List"
      type        = "String"
    }
  }

  command "sketch_screen" {
    aggregate         = aggregate.modeling.screen
    creates_aggregate = true
    fields            = [field_type.modeling.screen_id, field_type.modeling.role_id]
    to                = [event.modeling.screen_sketched]

    field "shown_fields" {
      type = field_type.modeling.field_names
    }

    field "entered_fields" {
      type = field_type.modeling.field_names
    }

    field "actions" {
      cardinality = "List"
      type        = "String"
    }
  }

  scenario "screen_with_one_action_is_sketched" {
    case = "happy_path"

    when {
      examples = [{
        screen_id      = "rent_bike_page"
        role_id        = "counter_clerk"
        shown_fields   = ["bike_id", "daily_rate"]
        entered_fields = ["rider_name"]
        actions        = ["Rent Bike"]
      }]
      command = command.sketch_screen
    }

    then {
      examples = [{
        screen_id = "rent_bike_page"
        role_id   = "counter_clerk"
        actions   = ["Rent Bike"]
      }]
      event = event.modeling.screen_sketched
    }
  }

  scenario "screen_that_only_shows_data_is_sketched" {
    case = "variant"

    when {
      examples = [{
        screen_id      = "open_rentals_board"
        role_id        = "counter_clerk"
        shown_fields   = ["rental_id", "bike_id", "due_at"]
        entered_fields = []
        actions        = []
      }]
      command = command.sketch_screen
    }

    then {
      examples = [{
        screen_id = "open_rentals_board"
        actions   = []
      }]
      event = event.modeling.screen_sketched
    }
  }

  scenario "screen_with_two_actions_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        screen_id = "return_bike_page"
        role_id   = "counter_clerk"
        actions   = ["Return Bike", "Report Damage"]
      }]
      command = command.sketch_screen
    }

    then {
      error = "A person on one screen makes one decision. Make one screen for each action."
    }
  }
}
