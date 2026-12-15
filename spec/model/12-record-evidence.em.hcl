state_change "record_evidence" {
  description = "Trigger: the modeler finds a fact in a source, or fills a gap, for one element. Precondition: stated and implied evidence needs a registered source."

  screen "evidence_form" {
    actor  = actor.modeler
    fields = [field_type.discovery.evidence_id, field_type.discovery.certainty, field_type.discovery.location]
    to     = [command.record_evidence]

    field "element_id" {
      type = "String"
    }

    field "evidence_source_id" {
      type     = field_type.discovery.evidence_source_id
      optional = true
    }
  }

  command "record_evidence" {
    aggregate         = aggregate.discovery.evidence
    creates_aggregate = true
    fields            = [field_type.discovery.evidence_id, field_type.discovery.certainty, field_type.discovery.location]
    to                = [event.discovery.evidence_recorded]

    field "element_id" {
      type = "String"
    }

    field "evidence_source_id" {
      type     = field_type.discovery.evidence_source_id
      optional = true
    }
  }

  scenario "stated_fact_is_recorded_with_its_source" {
    case = "happy_path"

    when {
      examples = [{
        evidence_id        = "late_fee_rule"
        element_id         = "late_fee_charged"
        certainty          = "stated"
        location           = "docs/rental-policy.pdf, section 3, page 2"
        evidence_source_id = "rental_policy"
      }]
      command = command.record_evidence
    }

    then {
      examples = [{
        evidence_id        = "late_fee_rule"
        element_id         = "late_fee_charged"
        certainty          = "stated"
        evidence_source_id = "rental_policy"
      }]
      event = event.discovery.evidence_recorded
    }
  }

  scenario "assumption_is_recorded_without_source" {
    case = "variant"

    when {
      examples = [{
        evidence_id = "counter_clerk_login"
        element_id  = "counter_clerk"
        certainty   = "assumed"
        location    = "workshop renting_workshop_1"
      }]
      command = command.record_evidence
    }

    then {
      examples = [{
        evidence_id = "counter_clerk_login"
        element_id  = "counter_clerk"
        certainty   = "assumed"
      }]
      event = event.discovery.evidence_recorded
    }
  }

  scenario "stated_fact_without_source_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        evidence_id = "late_fee_rule"
        element_id  = "late_fee_charged"
        certainty   = "stated"
        location    = "docs/rental-policy.pdf, section 3, page 2"
      }]
      command = command.record_evidence
    }

    then {
      error = "Stated and implied evidence names its source. Without a source, the fact is an assumption."
    }
  }
}
