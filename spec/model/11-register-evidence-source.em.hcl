state_change "register_evidence_source" {
  description = "Trigger: the modeler brings a document, a code base, a running application, or a person as a source of facts. A pass over code is one source; passes only grow and never change an earlier pass."

  screen "source_form" {
    actor  = actor.modeler
    fields = [field_type.discovery.evidence_source_id, field_type.discovery.source_kind, field_type.discovery.location]
    to     = [command.register_evidence_source]
  }

  command "register_evidence_source" {
    aggregate         = aggregate.discovery.evidence_source
    creates_aggregate = true
    fields            = [field_type.discovery.evidence_source_id, field_type.discovery.source_kind, field_type.discovery.location]
    to                = [event.discovery.evidence_source_registered]
  }

  scenario "document_source_is_registered" {
    case = "happy_path"

    when {
      examples = [{
        evidence_source_id = "rental_policy"
        source_kind        = "document"
        location           = "docs/rental-policy.pdf"
      }]
      command = command.register_evidence_source
    }

    then {
      examples = [{
        evidence_source_id = "rental_policy"
        source_kind        = "document"
        location           = "docs/rental-policy.pdf"
      }]
      event = event.discovery.evidence_source_registered
    }
  }

  scenario "code_pass_names_its_commit" {
    case = "variant"

    when {
      examples = [{
        evidence_source_id = "rental_service_pass_1"
        source_kind        = "code"
        location           = "services/rental at 4f2a9c1"
      }]
      command = command.register_evidence_source
    }

    then {
      examples = [{
        evidence_source_id = "rental_service_pass_1"
        source_kind        = "code"
        location           = "services/rental at 4f2a9c1"
      }]
      event = event.discovery.evidence_source_registered
    }
  }

  scenario "code_pass_without_commit_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        evidence_source_id = "rental_service_pass_1"
        source_kind        = "code"
        location           = "services/rental"
      }]
      command = command.register_evidence_source
    }

    then {
      error = "A code pass names its code root and the short commit hash of the analyzed code, or states no git."
    }
  }
}
