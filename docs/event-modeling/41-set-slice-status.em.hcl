state_change "set_slice_status" {
  description = "Trigger: the developer plans the build after the reviews. Precondition: the slice is not done, or a person approved its reopening. A status of planned or later locks the slice against edits without named approval."

  screen "slice_status_form" {
    actor  = actor.developer
    fields = [field_type.delivery.slice_id, field_type.delivery.slice_status]
    to     = [command.set_slice_status]
  }

  command "set_slice_status" {
    aggregate = aggregate.delivery.slice
    fields    = [field_type.delivery.slice_id, field_type.delivery.slice_status]
    to        = [event.delivery.slice_status_set]
  }

  scenario "reviewed_slice_is_planned" {
    case = "happy_path"

    when {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      command = command.set_slice_status
    }

    then {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      event = event.delivery.slice_status_set
    }
  }

  scenario "unknown_status_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "started"
      }]
      command = command.set_slice_status
    }

    then {
      error = "A slice status is created, planned, assigned, in_progress, review, blocked, done, or informational."
    }
  }

  scenario "same_status_again_is_refused" {
    case = "business_duplicate"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      event = event.delivery.slice_status_set
    }

    when {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      command = command.set_slice_status
    }

    then {
      error = "The slice already has this status."
    }
  }

  scenario "done_slice_is_locked" {
    case = "state_violation"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "done"
      }]
      event = event.delivery.slice_status_set
    }

    when {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "in_progress"
      }]
      command = command.set_slice_status
    }

    then {
      error = "This slice is done. It changes only after a person approves its reopening by name."
    }
  }

  scenario "reopened_slice_takes_a_new_status" {
    case = "alternative_path"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "done"
      }]
      event = event.delivery.slice_status_set
    }

    given {
      examples = [{
        slice_id        = "rent_bike"
        approved_change = "Add the deposit field to Rent Bike"
      }]
      event = event.delivery.slice_reopened
    }

    when {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "in_progress"
      }]
      command = command.set_slice_status
    }

    then {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "in_progress"
      }]
      event = event.delivery.slice_status_set
    }
  }
}
