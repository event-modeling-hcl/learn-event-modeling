// GENERATED CODE - DO NOT MODIFY BY HAND.
// Generated verbatim from spec/bike_repair_shop*.em.hcl.
library;

const String bikeRepairShopModelTemplate = r'''
# Event model of a bicycle repair shop, from a workshop with Eve.
# This is what Eve's workshop teaches: the learner builds this model.
# The companion model eve_workshop.em.hcl holds the game itself.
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

chapter "from_received_to_returned" {
  description = <<-EOT
    Iteration 1 of the bicycle repair shop. A customer brings a bike. The shop
    repairs it after the customer accepts the price. Every human step passes
    through a screen with an actor: a read model feeds a screen for an actor to
    read, and a command starts from a screen used by an actor. An automation
    (send_price_quote) sends the proposed price to the customer from its todo
    list without a person clicking a button. A translation (translate_payment)
    turns a webhook from the external card terminal into an internal repair_paid
    event. Rule: no repair without an accepted price. Open: what happens when
    the customer declines the price.
  EOT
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
  description   = "The owner of the shop, Rosa in this shop. Receives and returns the bikes, and calls the customer when a bike is ready. Cannot propose a price, and cannot start or finish a repair."
  auth_required = true
}

actor "mechanic" {
  description   = "The mechanic, Idris in this shop. Checks a bike, proposes its price, and starts and finishes the repair. Cannot accept a price for the customer, and cannot start a repair without an accepted price."
  auth_required = true
}

actor "customer" {
  description   = "A person who brings a bike to the shop and accepts the proposed price. Cannot propose a price, and cannot start or finish a repair."
  auth_required = false
}

system "card_terminal" {
  description = "External payment terminal provider that captures card payments and emits webhooks."
  external    = true
}

bounded_context "payment_gateway" {
  description = "External card payment facts reported by the card terminal."
  owner       = system.card_terminal
  external    = true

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
  description = "The shop follows each repair from the first visit to the return of the bike."

  aggregate "repair" {
    description = "One repair of one bike. The paper ticket gives the number."
    identity    = field_type.ticket_number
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
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.customer_name,
      field_type.repair_shop.customer_phone,
      field_type.repair_shop.problem,
    ]
  }

  event "price_proposed" {
    aggregate = aggregate.repair
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.price,
    ]
  }

  event "price_accepted" {
    aggregate = aggregate.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
  }

  event "repair_started" {
    aggregate = aggregate.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
  }

  event "repair_finished" {
    aggregate = aggregate.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
  }

  event "bike_returned" {
    aggregate = aggregate.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
  }

  event "quote_sent" {
    aggregate = aggregate.repair
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.customer_phone,
      field_type.repair_shop.price,
    ]
  }

  event "repair_paid" {
    aggregate = aggregate.repair
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.price,
      field_type.repair_shop.payment_reference,
    ]
  }
}

lifecycle "repair" {
  aggregate = aggregate.repair_shop.repair

  state "received" {
    path = "main"
  }

  state "priced" {
    path = "main"
  }

  state "accepted" {
    path = "main"
  }

  state "in_repair" {
    path = "main"
  }

  state "repaired" {
    path = "main"
  }

  state "returned" {
    end  = true
    path = "main"
  }

  transition "receive_bike" {
    command = command.receive_bike.receive_bike
    events  = [event.repair_shop.bike_received]
    before  = []
    after   = state.received
  }

  transition "propose_price" {
    command = command.propose_price.propose_price
    events  = [event.repair_shop.price_proposed]
    before  = [state.received]
    after   = state.priced
  }

  transition "accept_price" {
    command = command.accept_price.accept_price
    events  = [event.repair_shop.price_accepted]
    before  = [state.priced]
    after   = state.accepted
  }

  transition "start_repair" {
    command = command.start_repair.start_repair
    events  = [event.repair_shop.repair_started]
    before  = [state.accepted]
    after   = state.in_repair
  }

  transition "finish_repair" {
    command = command.finish_repair.finish_repair
    events  = [event.repair_shop.repair_finished]
    before  = [state.in_repair]
    after   = state.repaired
  }

  transition "return_bike" {
    command = command.return_bike.return_bike
    events  = [event.repair_shop.bike_returned]
    before  = [state.repaired]
    after   = state.returned
  }

  invalid_transition "accept_price_before_a_price" {
    command = command.accept_price.accept_price
    reason  = "Nobody has proposed a price."
    before  = [state.received]
  }

  invalid_transition "start_without_accepted_price" {
    command = command.start_repair.start_repair
    reason  = "The customer has not accepted the price."
    before  = [state.received, state.priced]
  }

  invalid_transition "finish_before_start" {
    command = command.finish_repair.finish_repair
    reason  = "The repair has not started."
    before  = [state.received, state.priced, state.accepted]
  }
}

evidence_source "rosa" {
  kind     = "person"
  location = "Rosa, owner of the shop, in Eve's workshop"
}

evidence_source "idris" {
  kind     = "person"
  location = "Idris, mechanic, in Eve's workshop"
}

evidence_source "game_file" {
  kind     = "application"
  location = "Eve's workshop.html"
}

evidence "rosa_receives_the_bike" {
  certainty = "stated"
  location  = "“Then I receive the bike.”"
  source    = evidence_source.rosa
  on        = event.repair_shop.bike_received
}

evidence "idris_tells_the_price" {
  certainty = "stated"
  location  = "“Then I tell the customer the price.”"
  source    = evidence_source.idris
  on        = event.repair_shop.price_proposed
}

evidence "customer_accepts_the_price" {
  certainty = "stated"
  location  = "“Later, the customer accepts the price.”"
  source    = evidence_source.rosa
  on        = event.repair_shop.price_accepted
}

evidence "idris_starts_the_repair" {
  certainty = "stated"
  location  = "“My screen turns green, and I start the repair.”"
  source    = evidence_source.idris
  on        = event.repair_shop.repair_started
}

evidence "idris_finishes_the_repair" {
  certainty = "stated"
  location  = "“After an hour or a day, I finish it.”"
  source    = evidence_source.idris
  on        = event.repair_shop.repair_finished
}

evidence "rosa_gives_the_bike_back" {
  certainty = "stated"
  location  = "“At the end, I give the bike back.”"
  source    = evidence_source.rosa
  on        = event.repair_shop.bike_returned
}

evidence "rosa_calls_the_customer" {
  certainty = "stated"
  location  = "“When a bike is ready, I look at my list and call the customer. The list must show me the phone number.”"
  source    = evidence_source.rosa
  on        = event.repair_shop.bike_received.field.customer_phone
}

evidence "idris_starts_after_a_yes" {
  certainty = "stated"
  location  = "“I start when the customer says yes.” and “The customer refused to pay 180 euros. Rosa lost the money.”"
  source    = evidence_source.idris
  on        = invalid_transition.repair.start_without_accepted_price
}

evidence "a_price_comes_before_its_acceptance" {
  certainty = "implied"
  location  = "script: const EARLY, Eve asks “Can a customer accept a price that nobody proposed?”"
  source    = evidence_source.game_file
  on        = invalid_transition.repair.accept_price_before_a_price
}

evidence "a_repair_starts_before_it_finishes" {
  certainty = "implied"
  location  = "script: const EARLY, Eve asks “Can a repair finish before it starts?”"
  source    = evidence_source.game_file
  on        = invalid_transition.repair.finish_before_start
}

evidence "nobody_knows_the_answer" {
  certainty = "stated"
  location  = "“Hm. I never thought about it. I must talk with Idris first.”"
  source    = evidence_source.rosa
  on        = hotspot.customer_declines_the_price
}

evidence "ticket_name_problem_and_price" {
  certainty = "assumed"
  location  = "Eve's workshop: no expert names the ticket number, the name, the problem, or the amount of the price."
  on        = aggregate.repair_shop.repair
}

decision "not_every_statement_is_an_event" {
  statement = "The hurry of a customer, Rosa's look into her book, Idris's gloves, and his green screen are not events."
  reason    = "They change nothing that the shop must record. A mood, a look, a habit, and a color are not facts."
}

decision "phone_number_on_bike_received" {
  statement = "Rosa writes down the phone number when she receives the bike."
  reason    = "Rosa's list of bikes to return must show whom to call. A list shows only what a fact holds, and no other fact holds the number."
  on        = event.repair_shop.bike_received.field.customer_phone
}

decision "no_repair_without_accepted_price" {
  statement = "Idris starts a repair only after the customer accepts the price."
  reason    = "Rosa said that a repair can start when the bike is here. Idris did not agree. The last time a repair started without a yes, the customer refused to pay 180 euros, and Rosa lost the money."
  on        = invalid_transition.repair.start_without_accepted_price
}

decision "screens_separate_views_from_commands" {
  statement = "A read model feeds a screen for an actor to read, and a command starts from a screen used by an actor. Never draw an arrow directly from a read model to a command."
  reason    = "People decide by looking at a screen; only an automation processor reads a todo list and issues a command without a human screen."
}

hotspot "customer_declines_the_price" {
  description = "No expert told us. Rosa: “Hm. I never thought about it. I must talk with Idris first.” The answer can add a path that returns a bike without a repair."
  status      = "open"
  kind        = "question"
  category    = "next"
  question    = "@@PINK@@"
  options     = ["The customer pays 20 euros for the check.", "The customer pays nothing.", "Leave it"]
  on          = command.accept_price.accept_price
}

state_change "receive_bike" {
  description = "Trigger: a customer comes in with a bike. Rosa receives it and writes down the ticket number, the name, the phone number, and the problem. Precondition: none. This step starts the chapter."

  screen "receive_bike_form" {
    actor = actor.shop_owner
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.customer_name,
      field_type.repair_shop.customer_phone,
      field_type.repair_shop.problem,
    ]
    to = [command.receive_bike]
  }

  command "receive_bike" {
    aggregate = aggregate.repair_shop.repair
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.customer_name,
      field_type.repair_shop.customer_phone,
      field_type.repair_shop.problem,
    ]
    to = [event.repair_shop.bike_received]
  }

  scenario "rosa_receives_the_bike" {
    case = "happy_path"

    when {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      command  = command.receive_bike
    }

    then {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }
  }
}

state_view "bikes_to_check" {
  description = "Idris sees each received bike that has no price yet."

  readmodel "bikes_to_check" {
    description = "Bike Received adds a row with the ticket number and the problem. Price Proposed removes the row."
    question    = "Which bikes need a price?"
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.problem,
    ]
    from = [event.repair_shop.bike_received, event.repair_shop.price_proposed]
    to   = [screen.bikes_to_check_list]
  }

  screen "bikes_to_check_list" {
    actor = actor.mechanic
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.problem,
    ]
  }

  scenario "a_repair_appears" {
    case = "appear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    then {
      examples  = [{ ticket_number = "T-17", problem = "The brake makes a noise." }]
      readmodel = readmodel.bikes_to_check
    }
  }

  scenario "the_repair_disappears" {
    case = "disappear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.bikes_to_check
    }
  }
}

state_change "propose_price" {
  description = "Trigger: Idris checks a bike from his list and tells the customer the price. Precondition: the bike is in the shop."

  screen "propose_price_form" {
    actor = actor.mechanic
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.price,
    ]
    to = [command.propose_price]
  }

  command "propose_price" {
    aggregate = aggregate.repair_shop.repair
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.price,
    ]
    to = [event.repair_shop.price_proposed]
  }

  scenario "idris_proposes_a_price" {
    case = "happy_path"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    when {
      examples = [{ ticket_number = "T-17", price = 180 }]
      command  = command.propose_price
    }

    then {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }
  }
}

state_view "price_to_accept" {
  description = "The customer sees the price that Idris proposed for the bike, before saying yes."

  readmodel "price_to_accept" {
    description = "Price Proposed adds a row with the ticket number and the price. Price Accepted removes the row."
    question    = "Which price does the customer accept?"
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.price,
    ]
    from = [event.repair_shop.price_proposed, event.repair_shop.price_accepted]
    to   = [screen.price_to_accept_list]
  }

  screen "price_to_accept_list" {
    actor = actor.customer
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.price,
    ]
  }

  scenario "a_price_appears" {
    case = "appear"

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    then {
      examples  = [{ ticket_number = "T-17", price = 180 }]
      readmodel = readmodel.price_to_accept
    }
  }

  scenario "the_accepted_price_disappears" {
    case = "disappear"

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.price_to_accept
    }
  }
}

state_change "accept_price" {
  description = "Trigger: the customer sees the proposed price and says yes. Precondition: Idris proposed a price. What happens when the customer says no is an open question."

  screen "accept_price_form" {
    actor = actor.customer
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [command.accept_price]
  }

  command "accept_price" {
    aggregate = aggregate.repair_shop.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [event.repair_shop.price_accepted]
  }

  scenario "the_customer_says_yes" {
    case = "happy_path"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.accept_price
    }

    then {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }
  }

  scenario "no_yes_before_a_price" {
    case = "state_violation"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.accept_price
    }

    then {
      error = "Nobody has proposed a price."
    }
  }
}

state_view "repairs_to_start" {
  description = "Idris sees each bike whose customer accepted the price and whose repair has not started."

  readmodel "repairs_to_start" {
    description = "Bike Received gives the problem of the ticket. Price Accepted adds the row. Repair Started removes the row."
    question    = "Which repairs can start?"
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.problem,
    ]
    from = [event.repair_shop.bike_received, event.repair_shop.price_accepted, event.repair_shop.repair_started]
    to   = [screen.repairs_to_start_list]
  }

  screen "repairs_to_start_list" {
    actor = actor.mechanic
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.problem,
    ]
  }

  scenario "a_repair_appears" {
    case = "appear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }

    then {
      examples  = [{ ticket_number = "T-17", problem = "The brake makes a noise." }]
      readmodel = readmodel.repairs_to_start
    }
  }

  scenario "the_repair_disappears" {
    case = "disappear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_started
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.repairs_to_start
    }
  }
}

state_change "start_repair" {
  description = "Trigger: Idris takes a bike from his list of repairs to start. Precondition: the customer has accepted the price. Rule: no repair without an accepted price."

  screen "start_repair_form" {
    actor = actor.mechanic
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [command.start_repair]
  }

  command "start_repair" {
    aggregate = aggregate.repair_shop.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [event.repair_shop.repair_started]
  }

  scenario "idris_starts_after_a_yes" {
    case = "happy_path"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.start_repair
    }

    then {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_started
    }
  }

  scenario "no_repair_without_an_accepted_price" {
    case = "state_violation"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.start_repair
    }

    then {
      error = "The customer has not accepted the price."
    }

    comment {
      description = "The last time a repair started without a yes, the customer refused to pay 180 euros, and Rosa lost the money."
    }
  }
}

state_change "finish_repair" {
  description = "Trigger: Idris finishes the repair, after an hour or a day. Precondition: the repair has started."

  screen "finish_repair_form" {
    actor = actor.mechanic
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [command.finish_repair]
  }

  command "finish_repair" {
    aggregate = aggregate.repair_shop.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [event.repair_shop.repair_finished]
  }

  scenario "idris_finishes_the_repair" {
    case = "happy_path"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_started
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.finish_repair
    }

    then {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_finished
    }
  }

  scenario "no_finish_before_the_start" {
    case = "state_violation"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.finish_repair
    }

    then {
      error = "The repair has not started."
    }
  }
}

state_view "bikes_to_return" {
  description = "When a bike is ready, Rosa looks at her list and calls the customer. The list shows the phone number from the fact Bike received."

  readmodel "bikes_to_return" {
    description = "Bike Received gives the name and the phone number of the ticket. Repair Finished adds the row. Bike Returned removes the row."
    question    = "Which bikes are ready, and whom do I call?"
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.customer_name,
      field_type.repair_shop.customer_phone,
    ]
    from = [event.repair_shop.bike_received, event.repair_shop.repair_finished, event.repair_shop.bike_returned]
    to   = [screen.bikes_to_return_list]
  }

  screen "bikes_to_return_list" {
    actor = actor.shop_owner
    fields = [
      field_type.repair_shop.ticket_number,
      field_type.repair_shop.customer_name,
      field_type.repair_shop.customer_phone,
    ]
  }

  scenario "a_repair_appears" {
    case = "appear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_finished
    }

    then {
      examples  = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142" }]
      readmodel = readmodel.bikes_to_return
    }
  }

  scenario "the_repair_disappears" {
    case = "disappear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_finished
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.bike_returned
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.bikes_to_return
    }
  }
}

state_change "return_bike" {
  description = "Trigger: the bike is on Rosa's list of bikes to return. At the end, Rosa gives the bike back. Precondition: the repair is finished. A return without a repair waits for the answer to the open question. The chapter ends."

  screen "return_bike_form" {
    actor = actor.shop_owner
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [command.return_bike]
  }

  command "return_bike" {
    aggregate = aggregate.repair_shop.repair
    fields = [
      field_type.repair_shop.ticket_number,
    ]
    to = [event.repair_shop.bike_returned]
  }

  scenario "rosa_gives_the_bike_back" {
    case = "happy_path"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.price_accepted
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_started
    }

    given {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.repair_finished
    }

    when {
      examples = [{ ticket_number = "T-17" }]
      command  = command.return_bike
    }

    then {
      examples = [{ ticket_number = "T-17" }]
      event    = event.repair_shop.bike_returned
    }
  }
}

automation "send_price_quote" {
  description = "Automation slice: after Idris proposes a price, a background processor reads its quotes_to_send todo list and dispatches send_price_quote without a human screen."

  readmodel "quotes_to_send" {
    question = "Which proposed prices still need an SMS quote sent to the customer?"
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

  scenario "proposed_price_enters_todo_list" {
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
      examples  = [{ ticket_number = "T-17", customer_phone = "555-0142", price = 180 }]
      readmodel = readmodel.quotes_to_send
    }
  }

  scenario "quote_sender_dispatches_send_price_quote" {
    case = "happy_path"

    given {
      examples  = [{ ticket_number = "T-17", customer_phone = "555-0142", price = 180 }]
      readmodel = readmodel.quotes_to_send
    }

    when {
      processor = processor.quote_sender
    }

    then {
      examples = [{ ticket_number = "T-17", customer_phone = "555-0142", price = 180 }]
      command  = command.send_price_quote
    }
  }

  scenario "sent_quote_leaves_todo_list" {
    case = "disappear"

    given {
      examples = [{ ticket_number = "T-17", customer_name = "Samira", customer_phone = "555-0142", problem = "The brake makes a noise." }]
      event    = event.repair_shop.bike_received
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180 }]
      event    = event.repair_shop.price_proposed
    }

    given {
      examples = [{ ticket_number = "T-17", customer_phone = "555-0142", price = 180 }]
      event    = event.repair_shop.quote_sent
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.quotes_to_send
    }
  }
}

automation "translate_payment" {
  description = "Translation slice: converts an external payment_gateway.payment_captured webhook into the internal repair_shop.repair_paid event, converting cents to euros and deduplicating by gateway_tx_id."

  readmodel "captured_payments_to_record" {
    question = "Which captured card payments have not yet been recorded on a repair?"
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

  field_source {
    inputs = [readmodel.captured_payments_to_record.field.external_ticket_ref]
    target = processor.payment_translator.field.ticket_number
  }

  field_source {
    inputs = [readmodel.captured_payments_to_record.field.gateway_tx_id]
    target = processor.payment_translator.field.payment_reference
  }

  field_source {
    description = "price in euros is amount_cents divided by 100"
    inputs      = [readmodel.captured_payments_to_record.field.amount_cents]
    target      = processor.payment_translator.field.price
  }

  scenario "captured_payment_is_translated" {
    case = "happy_path"

    given {
      examples  = [{ gateway_tx_id = "tx-901", external_ticket_ref = "T-17", amount_cents = 18000 }]
      readmodel = readmodel.captured_payments_to_record
    }

    when {
      processor = processor.payment_translator
    }

    then {
      examples = [{ ticket_number = "T-17", price = 180, payment_reference = "tx-901" }]
      command  = command.record_payment
    }
  }

  scenario "duplicate_webhook_is_ignored" {
    case = "business_duplicate"

    given {
      examples = [{ gateway_tx_id = "tx-901", external_ticket_ref = "T-17", amount_cents = 18000 }]
      event    = event.payment_gateway.payment_captured
    }

    given {
      examples = [{ ticket_number = "T-17", price = 180, payment_reference = "tx-901" }]
      event    = event.repair_shop.repair_paid
    }

    when {
      processor = processor.payment_translator
    }

    then {
      expect_no_dispatch = true
      command            = command.record_payment
    }
  }
}
''';

const String bikeRepairShopV2Model = r'''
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
''';

const String bikeRepairShopV3Model = r'''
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
''';
