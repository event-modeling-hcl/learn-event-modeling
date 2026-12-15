state_change "design_automation" {
  description = "Trigger: the system reacts to a business fact without a person. Precondition: the commands exist. A worker makes a local decision; a translation projects another team's or system's fact first. Each fully modeled automation has its own todo list."

  screen "automation_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.automation_id, field_type.modeling.business_name]
    to     = [command.design_automation]

    field "step_kind" {
      type = "String"
    }

    field "trigger_event_id" {
      type = field_type.modeling.business_event_id
    }

    field "todo_question" {
      type = "String"
    }

    field "issued_command_id" {
      type = field_type.modeling.command_id
    }
  }

  command "design_automation" {
    aggregate         = aggregate.modeling.automation
    creates_aggregate = true
    fields            = [field_type.modeling.automation_id, field_type.modeling.business_name]
    to                = [event.modeling.automation_designed]

    field "step_kind" {
      type = "String"
    }

    field "trigger_event_id" {
      type = field_type.modeling.business_event_id
    }

    field "todo_question" {
      type = "String"
    }

    field "issued_command_id" {
      type = field_type.modeling.command_id
    }
  }

  scenario "worker_with_todo_list_is_designed" {
    case = "happy_path"

    when {
      examples = [{
        automation_id     = "late_fee_charger"
        business_name     = "Late Fee Charger"
        step_kind         = "worker"
        trigger_event_id  = "shop_closed"
        todo_question     = "Which rentals passed closing time without a return?"
        issued_command_id = "charge_late_fee"
      }]
      command = command.design_automation
    }

    then {
      examples = [{
        automation_id     = "late_fee_charger"
        step_kind         = "worker"
        todo_question     = "Which rentals passed closing time without a return?"
        issued_command_id = "charge_late_fee"
      }]
      event = event.modeling.automation_designed
    }
  }

  scenario "translation_of_a_foreign_fact_is_designed" {
    case = "variant"

    when {
      examples = [{
        automation_id     = "card_payment_recorder"
        business_name     = "Card Payment Recorder"
        step_kind         = "translation"
        trigger_event_id  = "card_payment_captured"
        todo_question     = "Which captured card payments did the payment provider report?"
        issued_command_id = "record_rental_fee_payment"
      }]
      command = command.design_automation
    }

    then {
      examples = [{
        automation_id    = "card_payment_recorder"
        step_kind        = "translation"
        trigger_event_id = "card_payment_captured"
      }]
      event = event.modeling.automation_designed
    }
  }

  scenario "automation_without_todo_list_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        automation_id     = "late_fee_charger"
        business_name     = "Late Fee Charger"
        step_kind         = "worker"
        trigger_event_id  = "shop_closed"
        todo_question     = ""
        issued_command_id = "charge_late_fee"
      }]
      command = command.design_automation
    }

    then {
      error = "A fully modeled automation has its own todo list. A simple relay is no exception."
    }
  }
}
