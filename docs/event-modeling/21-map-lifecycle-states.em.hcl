state_change "map_lifecycle_states" {
  description = "Trigger: the modeler names the states that one stream can be in. Precondition: the stream is bounded. States come before the commands; the moves follow once the commands exist."

  screen "lifecycle_states_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.stream_id]
    to     = [command.map_lifecycle_states]

    field "states" {
      cardinality = "List"
      type        = "Custom"

      subfield "name" {
        type = "String"
      }

      subfield "path" {
        type = "String"
      }

      subfield "end" {
        type = "Boolean"
      }
    }
  }

  command "map_lifecycle_states" {
    aggregate = aggregate.modeling.stream
    fields    = [field_type.modeling.stream_id]
    to        = [event.modeling.lifecycle_states_mapped]

    field "states" {
      cardinality = "List"
      type        = "Custom"

      subfield "name" {
        type = "String"
      }

      subfield "path" {
        type = "String"
      }

      subfield "end" {
        type = "Boolean"
      }
    }
  }

  scenario "states_of_a_rental_are_mapped" {
    case = "happy_path"

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.stream_bounded
    }

    when {
      examples = [{
        stream_id = "rental"
        states = [
          { name = "Rented", path = "main", end = false },
          { name = "Returned", path = "main", end = true },
        ]
      }]
      command = command.map_lifecycle_states
    }

    then {
      examples = [{
        stream_id = "rental"
        states = [
          { name = "Rented", path = "main", end = false },
          { name = "Returned", path = "main", end = true },
        ]
      }]
      event = event.modeling.lifecycle_states_mapped
    }
  }

  scenario "technical_flag_as_state_is_refused" {
    case = "refused_input"

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.stream_bounded
    }

    when {
      examples = [{
        stream_id = "rental"
        states = [
          { name = "isProcessed", path = "main", end = false },
        ]
      }]
      command = command.map_lifecycle_states
    }

    then {
      error = "A state has a business name such as Returned, never a technical flag such as isProcessed."
    }
  }
}
