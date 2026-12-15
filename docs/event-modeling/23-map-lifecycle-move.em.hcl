state_change "map_lifecycle_move" {
  description = "Trigger: a command of the stream exists. Precondition: the states of the stream are mapped. A move names its command, its states before and after; a refused move names the states where the business refuses the command and a business reason."

  screen "lifecycle_move_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.stream_id, field_type.modeling.command_id]
    to     = [command.map_lifecycle_move]

    field "move_kind" {
      type = "String"
    }

    field "states_before" {
      cardinality = "List"
      type        = "String"
    }

    field "state_after" {
      type     = "String"
      optional = true
    }

    field "reason" {
      type     = "String"
      optional = true
    }
  }

  command "map_lifecycle_move" {
    aggregate = aggregate.modeling.stream
    fields    = [field_type.modeling.stream_id, field_type.modeling.command_id]
    to        = [event.modeling.lifecycle_move_mapped]

    field "move_kind" {
      type = "String"
    }

    field "states_before" {
      cardinality = "List"
      type        = "String"
    }

    field "state_after" {
      type     = "String"
      optional = true
    }

    field "reason" {
      type     = "String"
      optional = true
    }
  }

  scenario "move_of_a_rental_is_mapped" {
    case = "happy_path"

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.stream_bounded
    }

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.lifecycle_states_mapped
    }

    when {
      examples = [{
        stream_id     = "rental"
        command_id    = "return_bike"
        move_kind     = "move"
        states_before = ["Rented"]
        state_after   = "Returned"
      }]
      command = command.map_lifecycle_move
    }

    then {
      examples = [{
        stream_id     = "rental"
        command_id    = "return_bike"
        move_kind     = "move"
        states_before = ["Rented"]
        state_after   = "Returned"
      }]
      event = event.modeling.lifecycle_move_mapped
    }
  }

  scenario "refused_move_with_business_reason_is_mapped" {
    case = "variant"

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.stream_bounded
    }

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.lifecycle_states_mapped
    }

    when {
      examples = [{
        stream_id     = "rental"
        command_id    = "return_bike"
        move_kind     = "refused move"
        states_before = ["Returned"]
        reason        = "A returned bike cannot be returned again."
      }]
      command = command.map_lifecycle_move
    }

    then {
      examples = [{
        stream_id  = "rental"
        command_id = "return_bike"
        move_kind  = "refused move"
        reason     = "A returned bike cannot be returned again."
      }]
      event = event.modeling.lifecycle_move_mapped
    }
  }

  scenario "refused_move_without_business_reason_is_refused" {
    case = "refused_input"

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.stream_bounded
    }

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.lifecycle_states_mapped
    }

    when {
      examples = [{
        stream_id     = "rental"
        command_id    = "return_bike"
        move_kind     = "refused move"
        states_before = ["Returned"]
        reason        = "Not allowed"
      }]
      command = command.map_lifecycle_move
    }

    then {
      error = "A refused move needs a business reason. Not allowed is not a reason."
    }
  }

  scenario "move_before_states_is_refused" {
    case = "state_violation"

    given {
      examples = [{
        stream_id = "rental"
      }]
      event = event.modeling.stream_bounded
    }

    when {
      examples = [{
        stream_id     = "rental"
        command_id    = "return_bike"
        move_kind     = "move"
        states_before = ["Rented"]
        state_after   = "Returned"
      }]
      command = command.map_lifecycle_move
    }

    then {
      error = "The states of a stream come before its moves."
    }
  }
}
