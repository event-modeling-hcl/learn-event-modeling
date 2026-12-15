state_change "plan_workshop" {
  description = "Trigger: the facilitator prepares a session for a group. Precondition: none. The plan starts at the first gate that fails in the model, or at roles when no model exists."

  screen "session_plan_form" {
    actor  = actor.facilitator
    fields = [field_type.discovery.workshop_id]
    to     = [command.plan_workshop]

    field "domain" {
      type = "String"
    }

    field "goal" {
      type = "String"
    }

    field "held_on" {
      type = "Date"
    }

    field "length_minutes" {
      type = "Int"
    }

    field "format" {
      type = "String"
    }

    field "participant_roles" {
      cardinality = "List"
      type        = "String"
    }
  }

  command "plan_workshop" {
    aggregate         = aggregate.discovery.workshop
    creates_aggregate = true
    fields            = [field_type.discovery.workshop_id]
    to                = [event.discovery.workshop_planned]

    field "domain" {
      type = "String"
    }

    field "goal" {
      type = "String"
    }

    field "held_on" {
      type = "Date"
    }

    field "length_minutes" {
      type = "Int"
    }

    field "format" {
      type = "String"
    }

    field "participant_roles" {
      cardinality = "List"
      type        = "String"
    }
  }

  scenario "session_with_every_required_role_is_planned" {
    case = "happy_path"

    when {
      examples = [{
        workshop_id       = "renting_workshop_1"
        held_on           = "2026-12-10"
        format            = "room"
        participant_roles = ["product owner", "developer", "developer", "tester", "facilitator"]
      }]
      command = command.plan_workshop
    }

    then {
      examples = [{
        workshop_id       = "renting_workshop_1"
        held_on           = "2026-12-10"
        format            = "room"
        participant_roles = ["product owner", "developer", "developer", "tester", "facilitator"]
      }]
      event = event.discovery.workshop_planned
    }
  }

  scenario "session_without_domain_expert_is_moved" {
    case = "refused_input"

    when {
      examples = [{
        workshop_id       = "renting_workshop_1"
        participant_roles = ["developer", "developer", "tester", "facilitator"]
      }]
      command = command.plan_workshop
    }

    then {
      error = "The session needs a product owner or a domain expert. Move the session until one can join."
    }
  }
}
