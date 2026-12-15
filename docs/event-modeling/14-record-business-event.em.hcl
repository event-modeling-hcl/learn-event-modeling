state_change "record_business_event" {
  description = "Trigger: the group calls out something that happened in the business. Precondition: a cataloged role or system actor causes it. The group names events freely first and filters them afterward."

  screen "event_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.business_event_id, field_type.modeling.business_name]
    to     = [command.record_business_event]

    field "identity_field" {
      type = "String"
    }

    field "key_facts" {
      cardinality = "List"
      type        = "String"
    }
  }

  command "record_business_event" {
    aggregate         = aggregate.modeling.business_event
    creates_aggregate = true
    fields            = [field_type.modeling.business_event_id, field_type.modeling.business_name]
    to                = [event.modeling.business_event_recorded]

    field "identity_field" {
      type = "String"
    }

    field "key_facts" {
      cardinality = "List"
      type        = "String"
    }
  }

  scenario "past_tense_business_fact_is_recorded" {
    case = "happy_path"

    when {
      examples = [{
        business_event_id = "bike_rented"
        business_name     = "Bike Rented"
        identity_field    = "rental_id"
        key_facts         = ["bike_id", "rented_at"]
      }]
      command = command.record_business_event
    }

    then {
      examples = [{
        business_event_id = "bike_rented"
        business_name     = "Bike Rented"
        identity_field    = "rental_id"
        key_facts         = ["bike_id", "rented_at"]
      }]
      event = event.modeling.business_event_recorded
    }
  }

  scenario "record_change_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        business_event_id = "rental_updated"
        business_name     = "Rental Updated"
      }]
      command = command.record_business_event
    }

    then {
      error = "An event is a business moment, never a change of a record such as Rental Updated."
    }
  }

  scenario "screen_action_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        business_event_id = "menu_opened"
        business_name     = "Menu Opened"
      }]
      command = command.record_business_event
    }

    then {
      error = "A screen action such as Menu Opened is not a business fact."
    }
  }

  scenario "waiting_state_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        business_event_id = "payment_pending"
        business_name     = "Payment Pending"
      }]
      command = command.record_business_event
    }

    then {
      error = "Name the step that happened, such as Payment Requested, not a waiting state such as Payment Pending."
    }
  }
}
