state_change "send_workshop_follow_up" {
  description = "Trigger: the session ended, and each of its results is in the model. Precondition: the workshop was planned. The facilitator sends the summary within two days: participants, decisions, open questions, the first gate that still fails, and each next step with a person and a date."

  screen "follow_up_form" {
    actor  = actor.facilitator
    fields = [field_type.discovery.workshop_id]
    to     = [command.send_workshop_follow_up]

    field "first_failing_gate" {
      type = "String"
    }

    field "next_steps" {
      cardinality = "List"
      type        = "String"
    }
  }

  command "send_workshop_follow_up" {
    aggregate = aggregate.discovery.workshop
    fields    = [field_type.discovery.workshop_id]
    to        = [event.discovery.workshop_followed_up]

    field "first_failing_gate" {
      type = "String"
    }

    field "next_steps" {
      cardinality = "List"
      type        = "String"
    }

    field "sent_on" {
      type      = "Date"
      generated = true
    }
  }

  scenario "follow_up_names_the_next_session" {
    case = "happy_path"

    given {
      examples = [{
        workshop_id = "renting_workshop_1"
        held_on     = "2026-12-10"
      }]
      event = event.discovery.workshop_planned
    }

    when {
      examples = [{
        workshop_id        = "renting_workshop_1"
        first_failing_gate = "read models"
        next_steps         = ["Ana answers the late fee question by 2026-12-12"]
        sent_on            = "2026-12-11"
      }]
      command = command.send_workshop_follow_up
    }

    then {
      examples = [{
        workshop_id        = "renting_workshop_1"
        first_failing_gate = "read models"
        sent_on            = "2026-12-11"
      }]
      event = event.discovery.workshop_followed_up
    }
  }
}
