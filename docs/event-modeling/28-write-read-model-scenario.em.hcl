state_change "write_read_model_scenario" {
  description = "Trigger: the group asks which fact makes an item appear, change, or disappear in a view or a todo list. Precondition: the read model exists. A list carries its expected rows, or states that it is empty."

  screen "read_model_scenario_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.scenario_id, field_type.modeling.read_model_id]
    to     = [command.write_read_model_scenario]

    field "case" {
      type = "String"
    }

    field "given_facts" {
      cardinality = "List"
      type        = "String"
    }

    field "expected_rows" {
      cardinality = "List"
      type        = "String"
    }

    field "empty_list" {
      type = "Boolean"
    }
  }

  command "write_read_model_scenario" {
    aggregate         = aggregate.modeling.scenario
    creates_aggregate = true
    fields            = [field_type.modeling.scenario_id, field_type.modeling.read_model_id]
    to                = [event.modeling.read_model_scenario_written]

    field "case" {
      type = "String"
    }

    field "given_facts" {
      cardinality = "List"
      type        = "String"
    }

    field "expected_rows" {
      cardinality = "List"
      type        = "String"
    }

    field "empty_list" {
      type = "Boolean"
    }
  }

  scenario "row_that_appears_is_written" {
    case = "happy_path"

    when {
      examples = [{
        scenario_id   = "rented_bike_is_open"
        read_model_id = "open_rentals"
        case          = "appear"
        given_facts   = ["Bike Rented: rental r-17, bike b-4"]
        expected_rows = ["rental r-17, bike b-4"]
        empty_list    = false
      }]
      command = command.write_read_model_scenario
    }

    then {
      examples = [{
        scenario_id   = "rented_bike_is_open"
        read_model_id = "open_rentals"
        case          = "appear"
        expected_rows = ["rental r-17, bike b-4"]
      }]
      event = event.modeling.read_model_scenario_written
    }
  }

  scenario "intentionally_empty_list_is_written" {
    case = "variant"

    when {
      examples = [{
        scenario_id   = "returned_bike_leaves_the_list"
        read_model_id = "open_rentals"
        case          = "disappear"
        given_facts   = ["Bike Rented: rental r-17", "Bike Returned: rental r-17"]
        expected_rows = []
        empty_list    = true
      }]
      command = command.write_read_model_scenario
    }

    then {
      examples = [{
        scenario_id = "returned_bike_leaves_the_list"
        case        = "disappear"
        empty_list  = true
      }]
      event = event.modeling.read_model_scenario_written
    }
  }

  scenario "list_without_rows_or_empty_statement_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        scenario_id   = "returned_bike_leaves_the_list"
        read_model_id = "open_rentals"
        case          = "disappear"
        expected_rows = []
        empty_list    = false
      }]
      command = command.write_read_model_scenario
    }

    then {
      error = "A list shows its expected rows, or it states that the list is empty."
    }
  }
}
