state_change "assign_owner_team" {
  description = "Trigger: the developer splits the work between teams after the slice status. Precondition: the slice has a status. Each slice has one owner team, following Conway's law."

  screen "owner_team_form" {
    actor  = actor.developer
    fields = [field_type.delivery.slice_id]
    to     = [command.assign_owner_team]

    field "team_name" {
      type = "String"
    }
  }

  command "assign_owner_team" {
    aggregate = aggregate.delivery.slice
    fields    = [field_type.delivery.slice_id]
    to        = [event.delivery.owner_team_assigned]

    field "team_name" {
      type = "String"
    }
  }

  scenario "planned_slice_gets_its_team" {
    case = "happy_path"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      event = event.delivery.slice_status_set
    }

    when {
      examples = [{
        slice_id  = "rent_bike"
        team_name = "rentals_team"
      }]
      command = command.assign_owner_team
    }

    then {
      examples = [{
        slice_id  = "rent_bike"
        team_name = "rentals_team"
      }]
      event = event.delivery.owner_team_assigned
    }
  }
}
