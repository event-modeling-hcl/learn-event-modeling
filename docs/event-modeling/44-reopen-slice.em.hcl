state_change "reopen_slice" {
  description = "Trigger: a person approves a change to a done slice. Precondition: the slice is done. The approval names the slice and the change; an unclear ok is not approval, and approval for one slice does not unlock its siblings."

  screen "reopen_request" {
    actor  = actor.developer
    fields = [field_type.delivery.slice_id]
    to     = [command.reopen_slice]

    field "approved_change" {
      type = "String"
    }

    field "approved_by" {
      type = "String"
      pii  = true
    }
  }

  command "reopen_slice" {
    aggregate = aggregate.delivery.slice
    fields    = [field_type.delivery.slice_id]
    to        = [event.delivery.slice_reopened]

    field "approved_change" {
      type = "String"
    }

    field "approved_by" {
      type = "String"
      pii  = true
    }
  }

  scenario "named_approval_reopens_the_slice" {
    case = "happy_path"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "done"
      }]
      event = event.delivery.slice_status_set
    }

    when {
      examples = [{
        slice_id        = "rent_bike"
        approved_change = "Add the deposit field to Rent Bike"
        approved_by     = "Ana Lima"
      }]
      command = command.reopen_slice
    }

    then {
      examples = [{
        slice_id        = "rent_bike"
        approved_change = "Add the deposit field to Rent Bike"
        approved_by     = "Ana Lima"
      }]
      event = event.delivery.slice_reopened
    }
  }

  scenario "unclear_ok_is_not_approval" {
    case = "refused_input"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "done"
      }]
      event = event.delivery.slice_status_set
    }

    when {
      examples = [{
        slice_id        = "rent_bike"
        approved_change = "ok"
        approved_by     = "Ana Lima"
      }]
      command = command.reopen_slice
    }

    then {
      error = "An unclear ok is not approval. Name the slice and the change."
    }
  }
}
