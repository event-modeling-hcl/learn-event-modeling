# Event model of a bicycle repair shop: Iteration 3 (delete obsolete slice, add new capability).
# Language: Event Modeling HCL v0.8.0.

board {
  workflows = [workflow.receive_bike, workflow.bikes_to_check, workflow.propose_price, workflow.price_to_accept, workflow.accept_price, workflow.decline_price, workflow.declined_bikes, workflow.repairs_to_start, workflow.start_repair, workflow.finish_repair, workflow.translate_payment, workflow.bikes_to_return, workflow.return_bike]
}

chapter "iteration_3_evolve_and_delete" {
  description = "Deletes obsolete send_price_quote while retaining quote_sent in the Event Store history, and adds decline_price + declined_bikes to resolve the open hotspot."
  workflows   = [workflow.receive_bike, workflow.bikes_to_check, workflow.propose_price, workflow.price_to_accept, workflow.accept_price, workflow.decline_price, workflow.declined_bikes, workflow.repairs_to_start, workflow.start_repair, workflow.finish_repair, workflow.translate_payment, workflow.bikes_to_return, workflow.return_bike]
}

actor "shop_owner" {
  description   = "Rosa. Receives and returns bikes, including declined bikes."
  auth_required = true
}

actor "mechanic" {
  description   = "Idris. Checks bikes, proposes prices, and runs accepted repairs."
  auth_required = true
}

actor "customer" {
  description   = "Brings a bike and accepts or declines the proposed price."
  auth_required = false
}

system "card_terminal" {
  description = "External payment terminal emitting payment_captured webhooks."
  external    = true
}

bounded_context "payment_gateway" {
  owner    = system.card_terminal
  external = true

  field_type "gateway_tx_id" {
    type         = "String"
    id_attribute = true
    example      = "tx-901"
  }

  field_type "external_ticket_ref" {
    type    = "String"
    example = "T-17"
  }

  field_type "amount_cents" {
    type    = "Int"
    example = 18000
  }

  event "payment_captured" {
    field "gateway_tx_id" {
      type              = field_type.gateway_tx_id
      deduplication_key = true
    }

    field "external_ticket_ref" {
      type            = field_type.external_ticket_ref
      correlation_key = true
    }

    field "amount_cents" {
      type = field_type.amount_cents
    }
  }
}

bounded_context "repair_shop" {
  aggregate "repair" {
    identity = field_type.ticket_number
  }

  field_type "ticket_number" {
    type         = "String"
    id_attribute = true
    example      = "T-17"
  }

  field_type "customer_name" {
    type    = "String"
    pii     = true
    example = "Samira"
  }

  field_type "customer_phone" {
    type    = "String"
    pii     = true
    example = "555-0142"
  }

  field_type "problem" {
    type    = "String"
    example = "The brake makes a noise."
  }

  field_type "price" {
    type    = "Decimal"
    example = 180
  }

  field_type "payment_reference" {
    type    = "String"
    example = "tx-901"
  }

  event "bike_received" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number, field_type.customer_name, field_type.customer_phone, field_type.problem]
  }

  event "price_proposed" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number, field_type.price]
  }

  event "quote_sent" {
    description = "Retained historical event in the Event Store even after workflow.send_price_quote is deleted."
    aggregate   = aggregate.repair
    fields      = [field_type.ticket_number, field_type.customer_phone, field_type.price]
  }

  event "price_accepted" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number]
  }

  event "price_declined" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number]
  }

  event "repair_started" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number]
  }

  event "repair_finished" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number]
  }

  event "repair_paid" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number, field_type.price, field_type.payment_reference]
  }

  event "bike_returned" {
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number]
  }
}

decision "delete_slice_keep_event_history" {
  statement = "Delete the send_price_quote slice cleanly; keep quote_sent in the Event Store because past quotes really happened."
  reason    = "Because slices share no code imports and communicate only via domain events, deleting an obsolete slice folder breaks nothing while event sourcing preserves full history."
}

hotspot "customer_declines_the_price" {
  description = "Resolved: the customer pays nothing; decline_price records price_declined, and Rosa sees the bike on declined_bikes to return it."
  status      = "resolved"
  kind        = "question"
  question    = "What happens when the customer declines the price?"
  on          = workflow.decline_price
}

state_change "receive_bike" {
  screen "receive_bike_form" {
    actor  = actor.shop_owner
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_name, field_type.repair_shop.customer_phone, field_type.repair_shop.problem]
    to     = [command.receive_bike]
  }

  command "receive_bike" {
    aggregate         = aggregate.repair_shop.repair
    creates_aggregate = true
    fields            = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_name, field_type.repair_shop.customer_phone, field_type.repair_shop.problem]
    to                = [event.repair_shop.bike_received]
  }
}

state_view "bikes_to_check" {
  readmodel "bikes_to_check" {
    question = "Which received bikes still need a price from Idris?"
    fields   = [field_type.repair_shop.ticket_number, field_type.repair_shop.problem]
    from     = [event.repair_shop.bike_received, event.repair_shop.price_proposed]
    to       = [screen.bikes_to_check_list]
  }

  screen "bikes_to_check_list" {
    actor  = actor.mechanic
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.problem]
  }
}

state_change "propose_price" {
  screen "propose_price_form" {
    actor  = actor.mechanic
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.price]
    to     = [command.propose_price]
  }

  command "propose_price" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number, field_type.repair_shop.price]
    to        = [event.repair_shop.price_proposed]
  }
}

state_view "price_to_accept" {
  readmodel "price_to_accept" {
    question = "What price and bike problem must the customer see before deciding?"
    fields   = [field_type.repair_shop.ticket_number, field_type.repair_shop.problem, field_type.repair_shop.price]
    from     = [event.repair_shop.bike_received, event.repair_shop.price_proposed, event.repair_shop.price_accepted, event.repair_shop.price_declined]
    to       = [screen.price_card]
  }

  screen "price_card" {
    actor  = actor.customer
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.problem, field_type.repair_shop.price]
  }
}

state_change "accept_price" {
  screen "accept_price_button" {
    actor  = actor.customer
    fields = [field_type.repair_shop.ticket_number]
    to     = [command.accept_price]
  }

  command "accept_price" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number]
    to        = [event.repair_shop.price_accepted]
  }
}

state_change "decline_price" {
  description = "NEW IN ITERATION 3: customer declines the proposed price; pays nothing and no repair starts."

  screen "decline_price_button" {
    actor  = actor.customer
    fields = [field_type.repair_shop.ticket_number]
    to     = [command.decline_price]
  }

  command "decline_price" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number]
    to        = [event.repair_shop.price_declined]
  }

  scenario "customer_declines_proposed_price" {
    case = "happy_path"

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.decline_price
    }

    then {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_declined
    }
  }
}

state_view "declined_bikes" {
  description = "NEW IN ITERATION 3: shows Rosa which bikes were declined and await pickup."

  readmodel "declined_bikes" {
    question = "Which declined bikes are waiting for Rosa to return without repair?"
    fields   = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_name, field_type.repair_shop.customer_phone]
    from     = [event.repair_shop.bike_received, event.repair_shop.price_declined, event.repair_shop.bike_returned]
    to       = [screen.declined_bikes_list]
  }

  screen "declined_bikes_list" {
    actor  = actor.shop_owner
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_name, field_type.repair_shop.customer_phone]
  }
}

state_view "repairs_to_start" {
  readmodel "repairs_to_start" {
    question = "Which accepted repairs are ready for Idris to start?"
    fields   = [field_type.repair_shop.ticket_number]
    from     = [event.repair_shop.price_accepted, event.repair_shop.repair_started]
    to       = [screen.repairs_to_start_list]
  }

  screen "repairs_to_start_list" {
    actor  = actor.mechanic
    fields = [field_type.repair_shop.ticket_number]
  }
}

state_change "start_repair" {
  screen "start_repair_button" {
    actor  = actor.mechanic
    fields = [field_type.repair_shop.ticket_number]
    to     = [command.start_repair]
  }

  command "start_repair" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number]
    to        = [event.repair_shop.repair_started]
  }
}

state_change "finish_repair" {
  screen "finish_repair_button" {
    actor  = actor.mechanic
    fields = [field_type.repair_shop.ticket_number]
    to     = [command.finish_repair]
  }

  command "finish_repair" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number]
    to        = [event.repair_shop.repair_finished]
  }
}

automation "translate_payment" {
  readmodel "captured_payments_to_record" {
    question = "Which captured card payments have not yet been recorded?"
    fields   = [field_type.payment_gateway.gateway_tx_id, field_type.payment_gateway.external_ticket_ref, field_type.payment_gateway.amount_cents]
    from     = [event.payment_gateway.payment_captured, event.repair_shop.repair_paid]
    to       = [processor.payment_translator]
  }

  processor "payment_translator" {
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.price, field_type.repair_shop.payment_reference]
    to     = [command.record_payment]
  }

  command "record_payment" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number, field_type.repair_shop.price, field_type.repair_shop.payment_reference]
    to        = [event.repair_shop.repair_paid]
  }
}

state_view "bikes_to_return" {
  readmodel "bikes_to_return" {
    question = "Which finished bikes are waiting for Rosa to return?"
    fields   = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_name, field_type.repair_shop.customer_phone]
    from     = [event.repair_shop.bike_received, event.repair_shop.repair_finished, event.repair_shop.bike_returned]
    to       = [screen.bikes_to_return_list]
  }

  screen "bikes_to_return_list" {
    actor  = actor.shop_owner
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_name, field_type.repair_shop.customer_phone]
  }
}

state_change "return_bike" {
  screen "return_bike_form" {
    actor  = actor.shop_owner
    fields = [field_type.repair_shop.ticket_number]
    to     = [command.return_bike]
  }

  command "return_bike" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number]
    to        = [event.repair_shop.bike_returned]
  }
}
