state_change "group_chapter" {
  description = "Trigger: the group sees one business process in the events. Precondition: the events exist. A chapter names a whole journey, never an operation, a screen, or an endpoint."

  screen "chapter_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.chapter_id, field_type.modeling.business_name]
    to     = [command.group_chapter]

    field "member_events" {
      type = field_type.modeling.event_list
    }
  }

  command "group_chapter" {
    aggregate         = aggregate.modeling.chapter
    creates_aggregate = true
    fields            = [field_type.modeling.chapter_id, field_type.modeling.business_name]
    to                = [event.modeling.chapter_grouped]

    field "member_events" {
      type = field_type.modeling.event_list
    }
  }

  scenario "journey_becomes_a_chapter" {
    case = "happy_path"

    when {
      examples = [{
        chapter_id    = "renting_a_bike"
        business_name = "Renting a Bike"
        member_events = ["bike_rented", "bike_returned", "late_fee_charged"]
      }]
      command = command.group_chapter
    }

    then {
      examples = [{
        chapter_id    = "renting_a_bike"
        business_name = "Renting a Bike"
        member_events = ["bike_rented", "bike_returned", "late_fee_charged"]
      }]
      event = event.modeling.chapter_grouped
    }
  }
}
