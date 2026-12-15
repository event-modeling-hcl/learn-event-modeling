state_change "bound_stream" {
  description = "Trigger: the modeler asks which one thing a group of events happened to. Precondition: the events and the story order exist. A stream has exactly one business identity, never a category."

  screen "stream_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.stream_id]
    to     = [command.bound_stream]

    field "identity_field" {
      type = "String"
    }

    field "member_events" {
      type = field_type.modeling.event_list
    }
  }

  command "bound_stream" {
    aggregate         = aggregate.modeling.stream
    creates_aggregate = true
    fields            = [field_type.modeling.stream_id]
    to                = [event.modeling.stream_bounded]

    field "identity_field" {
      type = "String"
    }

    field "member_events" {
      type = field_type.modeling.event_list
    }
  }

  scenario "rental_stream_is_bounded" {
    case = "happy_path"

    when {
      examples = [{
        stream_id      = "rental"
        identity_field = "rental_id"
        member_events  = ["bike_rented", "bike_returned", "late_fee_charged"]
      }]
      command = command.bound_stream
    }

    then {
      examples = [{
        stream_id      = "rental"
        identity_field = "rental_id"
        member_events  = ["bike_rented", "bike_returned", "late_fee_charged"]
      }]
      event = event.modeling.stream_bounded
    }
  }
}
