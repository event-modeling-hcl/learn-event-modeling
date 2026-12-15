# Event model of a bicycle repair shop, from a workshop with Eve.
# This is what Eve's workshop teaches: the learner builds this model.
# The companion model eve_workshop.em.hcl holds the game itself.
# Language: Event Modeling HCL v0.8.0.

board {
  workflows = [
    workflow.receive_bike,
    workflow.bikes_to_check,
    workflow.propose_price,
    workflow.accept_price,
    workflow.repairs_to_start,
    workflow.start_repair,
    workflow.finish_repair,
    workflow.bikes_to_return,
    workflow.return_bike,
  ]
}

chapter "from_received_to_returned" {
  description = <<-EOT
    A customer brings a bike. The shop repairs it after the customer accepts
    the price. The chapter ends when the customer has the bike again.
    Six facts, in time order: Bike received, Price proposed, Price accepted,
    Repair started, Repair finished, Bike returned. Before each fact, one
    person decides: Rosa receives and returns the bike, Idris proposes the
    price and starts and finishes the repair, and the customer accepts the
    price. Three lists show the work: bikes to check and repairs to start
    for Idris, and bikes to return, with the phone number, for Rosa.
    Rule: no repair without an accepted price. Open: what happens when the
    customer declines the price.
  EOT
  workflows = [
    workflow.receive_bike,
    workflow.bikes_to_check,
    workflow.propose_price,
    workflow.accept_price,
    workflow.repairs_to_start,
    workflow.start_repair,
    workflow.finish_repair,
    workflow.bikes_to_return,
    workflow.return_bike,
  ]
}

actor "shop_owner" {
  description   = "Rosa owns the shop. She receives and returns the bikes."
  auth_required = true
}

actor "mechanic" {
  description   = "Idris checks and repairs the bikes."
  auth_required = true
}

actor "customer" {
  description   = "A customer owns a bike and pays for the repair."
  auth_required = false
}

bounded_context "repair_shop" {
  description = "The shop follows each repair from the first visit to the return of the bike."

  aggregate "repair" {
    description = "One repair of one bike. The paper ticket gives the number."
    identity    = field_type.ticket_number
  }

  field_type "ticket_number" {
    type    = "String"
    example = "T-17"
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
  certainty = "stated"
  location  = "script: const MODEL"
  source    = evidence_source.game_file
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

hotspot "customer_declines_the_price" {
  description = "No expert told us. Rosa: “Hm. I never thought about it. I must talk with Idris first.” The answer can add a path that returns a bike without a repair."
  status      = "open"
  category    = "rule"
  question    = "What happens when the customer declines the price?"
  options     = ["The customer pays 20 euros for the check.", "The customer pays nothing."]
  on          = command.accept_price.accept_price
}

state_change "receive_bike" {
  description = "Trigger: a customer comes in with a bike. Rosa receives it and writes down the ticket number, the name, the phone number, and the problem."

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

  scenario "bike_received_after_the_command" {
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
    question = "Which bikes need a price?"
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

  scenario "price_proposed_after_the_command" {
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

state_change "accept_price" {
  description = "Trigger: the customer says yes to the price. Precondition: Idris proposed a price. What happens when the customer says no is an open question."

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

  scenario "price_accepted_after_the_command" {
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
}

state_view "repairs_to_start" {
  description = "Idris sees each bike whose customer accepted the price and whose repair has not started."

  readmodel "repairs_to_start" {
    question = "Which repairs can start?"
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

  scenario "repair_started_after_the_command" {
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

  scenario "repair_finished_after_the_command" {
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
}

state_view "bikes_to_return" {
  description = "When a bike is ready, Rosa looks at her list and calls the customer. The list shows the phone number from the fact Bike received."

  readmodel "bikes_to_return" {
    question = "Which bikes are ready, and whom do I call?"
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
  description = "Trigger: the bike is on Rosa's list of bikes to return. At the end, Rosa gives the bike back. The chapter ends."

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

  scenario "bike_returned_after_the_command" {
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
