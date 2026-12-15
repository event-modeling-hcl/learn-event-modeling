state_change "share_team_diagram" {
  description = "Trigger: the team artifact page shows that the diagram is behind, and the modeler asks to update it (em-sync). Precondition: the repository has its configuration. The diagram mirrors the default branch. The diagram size decides only whether it can be published as an artifact."

  screen "share_diagram_form" {
    actor  = actor.modeler
    fields = [field_type.collaboration.repository, field_type.collaboration.commit_sha]
    to     = [command.share_team_diagram]
  }

  command "share_team_diagram" {
    aggregate = aggregate.collaboration.team_diagram
    fields    = [field_type.collaboration.repository, field_type.collaboration.commit_sha]
    to        = [event.collaboration.team_diagram_shared]

    field "has_configuration" {
      type      = "Boolean"
      generated = true
    }

    field "diagram_size_bytes" {
      type      = "Long"
      generated = true
    }
  }

  scenario "diagram_of_exactly_16_mib_is_shared" {
    case = "limit"

    when {
      examples = [{
        repository         = "acme/bike-rental"
        commit_sha         = "9b03d7e"
        has_configuration  = true
        diagram_size_bytes = 16777216
      }]
      command = command.share_team_diagram
    }

    then {
      examples = [{
        repository   = "acme/bike-rental"
        commit_sha   = "9b03d7e"
        artifact_url = "https://claude.ai/public/artifacts/7c1e"
      }]
      event = event.collaboration.team_diagram_shared
    }
  }

  scenario "diagram_larger_than_16_mib_is_not_published" {
    case = "limit"

    when {
      examples = [{
        repository         = "acme/bike-rental"
        commit_sha         = "9b03d7e"
        has_configuration  = true
        diagram_size_bytes = 16777217
      }]
      command = command.share_team_diagram
    }

    then {
      error = "The diagram is larger than 16 MiB, so it is not published as an artifact. The person gets the HTML file."
    }
  }

  scenario "repository_without_configuration_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        repository        = "acme/bike-rental"
        has_configuration = false
      }]
      command = command.share_team_diagram
    }

    then {
      error = "The repository has no .emhcl.yml. Run em-setup first."
    }
  }
}
