state_change "map_external_fact" {
  description = "Trigger: a translation step receives a payload from another team or system. Precondition: the translation automation exists. Each foreign field is copied, enriched from local facts, ignored, or inferred; an inference states its source and its rule."

  screen "external_mapping_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.automation_id]
    to     = [command.map_external_fact]

    field "foreign_field" {
      type = "String"
    }

    field "local_field" {
      type = "String"
    }

    field "classification" {
      type = "String"
    }

    field "rule" {
      type     = "String"
      optional = true
    }
  }

  command "map_external_fact" {
    aggregate = aggregate.modeling.automation
    fields    = [field_type.modeling.automation_id]
    to        = [event.modeling.external_fact_mapped]

    field "foreign_field" {
      type = "String"
    }

    field "local_field" {
      type = "String"
    }

    field "classification" {
      type = "String"
    }

    field "rule" {
      type     = "String"
      optional = true
    }
  }

  scenario "copied_field_is_mapped" {
    case = "happy_path"

    given {
      examples = [{
        automation_id = "card_payment_recorder"
        step_kind     = "translation"
      }]
      event = event.modeling.automation_designed
    }

    when {
      examples = [{
        automation_id  = "card_payment_recorder"
        foreign_field  = "payment_id"
        local_field    = "payment_reference"
        classification = "copied"
      }]
      command = command.map_external_fact
    }

    then {
      examples = [{
        automation_id  = "card_payment_recorder"
        foreign_field  = "payment_id"
        local_field    = "payment_reference"
        classification = "copied"
      }]
      event = event.modeling.external_fact_mapped
    }
  }

  scenario "inferred_field_states_its_rule" {
    case = "variant"

    given {
      examples = [{
        automation_id = "card_payment_recorder"
        step_kind     = "translation"
      }]
      event = event.modeling.automation_designed
    }

    when {
      examples = [{
        automation_id  = "card_payment_recorder"
        foreign_field  = "amount_cents"
        local_field    = "fee"
        classification = "inferred"
        rule           = "fee in euros is amount_cents divided by 100"
      }]
      command = command.map_external_fact
    }

    then {
      examples = [{
        automation_id  = "card_payment_recorder"
        local_field    = "fee"
        classification = "inferred"
        rule           = "fee in euros is amount_cents divided by 100"
      }]
      event = event.modeling.external_fact_mapped
    }
  }

  scenario "inference_without_rule_is_refused" {
    case = "refused_input"

    given {
      examples = [{
        automation_id = "card_payment_recorder"
        step_kind     = "translation"
      }]
      event = event.modeling.automation_designed
    }

    when {
      examples = [{
        automation_id  = "card_payment_recorder"
        foreign_field  = "amount_cents"
        local_field    = "fee"
        classification = "inferred"
      }]
      command = command.map_external_fact
    }

    then {
      error = "An inferred field states its source and its rule."
    }
  }
}
