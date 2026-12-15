state_change "review_model" {
  description = "Trigger: the modeler asks for a read-only review of the model rules. Precondition: all parts before the reviews gate exist. The reviewer finds each finding with its element, rule, evidence, fix, and severity, and changes nothing in the model."

  screen "review_request" {
    actor = actor.modeler
    to    = [command.review_model]

    field "scope" {
      type = "String"
    }
  }

  command "review_model" {
    aggregate         = aggregate.review.model_review
    creates_aggregate = true
    to                = [event.review.model_reviewed]

    field "scope" {
      type = "String"
    }

    field "findings" {
      cardinality = "List"
      type        = "Custom"
      generated   = true

      subfield "element" {
        type = "String"
      }

      subfield "rule" {
        type = "String"
      }

      subfield "evidence" {
        type = "String"
      }

      subfield "fix" {
        type = "String"
      }

      subfield "severity" {
        type = "String"
      }
    }
  }

  field_source {
    description = "FAIL when at least one finding is critical, PASS WITH WARNINGS when every finding is a warning, PASS when no finding exists."
    inputs      = [command.review_model.field.findings]
    target      = event.review.model_reviewed.field.verdict
  }

  scenario "warnings_only_pass_with_warnings" {
    case = "happy_path"

    when {
      examples = [{
        scope = "chapter Renting a Bike"
        findings = [{
          element  = "Return Bike Page"
          rule     = "One screen starts one action."
          evidence = "The page starts Return Bike and Report Damage."
          fix      = "Split the page into two screens (screens)."
          severity = "warning"
        }]
      }]
      command = command.review_model
    }

    then {
      examples = [{
        scope   = "chapter Renting a Bike"
        verdict = "PASS WITH WARNINGS"
      }]
      event = event.review.model_reviewed
    }
  }

  scenario "critical_finding_fails_the_review" {
    case = "variant"

    when {
      examples = [{
        scope = "chapter Renting a Bike"
        findings = [{
          element  = "Rent Bike"
          rule     = "Each action has one screen or one automation that starts it."
          evidence = "Rent Bike has no screen and no automation."
          fix      = "Add the screen that starts Rent Bike (screens)."
          severity = "critical"
        }]
      }]
      command = command.review_model
    }

    then {
      examples = [{
        scope   = "chapter Renting a Bike"
        verdict = "FAIL"
      }]
      event = event.review.model_reviewed
    }
  }

  scenario "no_finding_passes" {
    case = "variant"

    when {
      examples = [{
        scope    = "chapter Renting a Bike"
        findings = []
      }]
      command = command.review_model
    }

    then {
      examples = [{
        scope   = "chapter Renting a Bike"
        verdict = "PASS"
      }]
      event = event.review.model_reviewed
    }
  }
}
