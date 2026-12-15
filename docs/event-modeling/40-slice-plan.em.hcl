state_view "slice_plan" {
  description = "The slice board: the developer sees the delivery status and the owner team of each slice of the modeled domain."

  readmodel "slice_plan" {
    description = "Slice Status Set adds the row or changes its status. Owner Team Assigned sets the team of the row."
    question    = "Which status and which owner team does each slice have?"
    fields      = [field_type.delivery.slice_id, field_type.delivery.slice_status]
    from        = [event.delivery.slice_status_set, event.delivery.owner_team_assigned]
    to          = [screen.slice_board]

    field "team_name" {
      type     = "String"
      optional = true
    }
  }

  screen "slice_board" {
    actor  = actor.developer
    fields = [field_type.delivery.slice_id, field_type.delivery.slice_status]

    field "team_name" {
      type     = "String"
      optional = true
    }
  }

  scenario "slice_with_status_appears" {
    case = "appear"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      event = event.delivery.slice_status_set
    }

    then {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      readmodel = readmodel.slice_plan
    }
  }

  scenario "owner_team_joins_the_row" {
    case = "change"

    given {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
      }]
      event = event.delivery.slice_status_set
    }

    given {
      examples = [{
        slice_id  = "rent_bike"
        team_name = "rentals_team"
      }]
      event = event.delivery.owner_team_assigned
    }

    then {
      examples = [{
        slice_id     = "rent_bike"
        slice_status = "planned"
        team_name    = "rentals_team"
      }]
      readmodel = readmodel.slice_plan
    }
  }
}
