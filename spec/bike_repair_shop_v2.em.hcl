# Event model of a bicycle repair shop: Iteration 2 (bounded fix in one slice).
# Customer feedback: the price_to_accept screen showed only a euro amount, so customers
# could not tell which bike problem was quoted. Because bike_received already stores
# problem in the Event Store, only the price_to_accept slice changes.
# Language: Event Modeling HCL v0.8.0.

board {
  workflows = [
    workflow.receive_bike,
    workflow.bikes_to_check,
    workflow.propose_price,
    workflow.send_price_quote,
    workflow.price_to_accept,
    workflow.accept_price,
    workflow.repairs_to_start,
    workflow.start_repair,
    workflow.finish_repair,
    workflow.translate_payment,
    workflow.bikes_to_return,
    workflow.return_bike,
  ]
}

chapter "iteration_2_bounded_change" {
  description = "Only workflow.price_to_accept changes: it adds problem from bike_received. Every other slice stays untouched because slices communicate only through domain events in the Event Store."
  workflows = [
    workflow.receive_bike,
    workflow.bikes_to_check,
    workflow.propose_price,
    workflow.send_price_quote,
    workflow.price_to_accept,
    workflow.accept_price,
    workflow.repairs_to_start,
    workflow.start_repair,
    workflow.finish_repair,
    workflow.translate_payment,
    workflow.bikes_to_return,
    workflow.return_bike,
  ]
}

actor "shop_owner" {
  description   = "Rosa. Receives and returns bikes."
  auth_required = true
}

actor "mechanic" {
  description   = "Idris. Checks bikes, proposes prices, and runs repairs."
  auth_required = true
}

actor "customer" {
  description   = "Brings a bike and accepts the proposed price."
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
    aggregate = aggregate.repair
    fields    = [field_type.ticket_number, field_type.customer_phone, field_type.price]
  }

  event "price_accepted" {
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

decision "bounded_fix_in_one_slice" {
  statement = "Add problem from bike_received to readmodel.price_to_accept and screen.price_card. Change no other slice."
  reason    = "bike_received already lives in the Event Store. Rebuilding only the price_to_accept slice updates the customer screen for every open repair without touching any other slice."
  on        = workflow.price_to_accept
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

automation "send_price_quote" {
  readmodel "quotes_to_send" {
    question = "Which proposed prices still need an SMS quote sent?"
    fields   = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_phone, field_type.repair_shop.price]
    from     = [event.repair_shop.bike_received, event.repair_shop.price_proposed, event.repair_shop.quote_sent]
    to       = [processor.quote_sender]
  }

  processor "quote_sender" {
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_phone, field_type.repair_shop.price]
    to     = [command.send_price_quote]
  }

  command "send_price_quote" {
    aggregate = aggregate.repair_shop.repair
    fields    = [field_type.repair_shop.ticket_number, field_type.repair_shop.customer_phone, field_type.repair_shop.price]
    to        = [event.repair_shop.quote_sent]
  }
}

state_view "price_to_accept" {
  description = "CHANGED IN ITERATION 2: also consumes bike_received so the customer sees the problem alongside the proposed price."

  readmodel "price_to_accept" {
    question = "What price and bike problem must the customer see before deciding?"
    fields   = [field_type.repair_shop.ticket_number, field_type.repair_shop.problem, field_type.repair_shop.price]
    from     = [event.repair_shop.bike_received, event.repair_shop.price_proposed, event.repair_shop.price_accepted]
    to       = [screen.price_card]
  }

  screen "price_card" {
    actor  = actor.customer
    fields = [field_type.repair_shop.ticket_number, field_type.repair_shop.problem, field_type.repair_shop.price]
  }

  field_source {
    inputs = [event.repair_shop.bike_received.field.problem]
    target = readmodel.price_to_accept.field.problem
  }

  scenario "price_card_shows_problem_and_price" {
    case = "appear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    then {
      examples  = [{ ticket_number = "T-17", problem = "The brake makes a noise.", price = 180 }]
      readmodel = readmodel.price_to_accept
    }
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
