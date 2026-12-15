state_view "team_diagram_status" {
  description = "The team artifact page: the modeler sees whether the shared team diagram still mirrors the default branch."

  readmodel "team_diagram_status" {
    description = "Model Change Accepted sets the last accepted commit. Team Diagram Shared sets the last shared commit."
    question    = "Does the team diagram of this repository show the last accepted model change?"
    fields      = [field_type.collaboration.repository]
    from        = [event.collaboration.model_change_accepted, event.collaboration.team_diagram_shared]
    to          = [screen.team_artifact_page]

    field "last_accepted_commit" {
      type = field_type.collaboration.commit_sha
    }

    field "last_shared_commit" {
      type     = field_type.collaboration.commit_sha
      optional = true
    }

    field "diagram_behind" {
      type = "Boolean"
    }
  }

  screen "team_artifact_page" {
    actor  = actor.modeler
    fields = [field_type.collaboration.repository]

    field "last_accepted_commit" {
      type = field_type.collaboration.commit_sha
    }

    field "diagram_behind" {
      type = "Boolean"
    }
  }

  field_source {
    inputs = [event.collaboration.model_change_accepted.field.merge_commit]
    target = readmodel.team_diagram_status.field.last_accepted_commit
  }

  field_source {
    inputs = [event.collaboration.team_diagram_shared.field.commit_sha]
    target = readmodel.team_diagram_status.field.last_shared_commit
  }

  field_source {
    description = "True when the last accepted commit differs from the last shared commit, or when nothing was shared yet."
    inputs      = [event.collaboration.model_change_accepted.field.merge_commit, event.collaboration.team_diagram_shared.field.commit_sha]
    target      = readmodel.team_diagram_status.field.diagram_behind
  }

  scenario "accepted_change_puts_the_diagram_behind" {
    case = "appear"

    given {
      examples = [{
        change_branch = "model/late-fee-for-day-rentals"
        repository    = "acme/bike-rental"
        merge_commit  = "9b03d7e"
      }]
      event = event.collaboration.model_change_accepted
    }

    then {
      examples = [{
        repository           = "acme/bike-rental"
        last_accepted_commit = "9b03d7e"
        diagram_behind       = true
      }]
      readmodel = readmodel.team_diagram_status
    }
  }

  scenario "shared_diagram_catches_up" {
    case = "change"

    given {
      examples = [{
        repository   = "acme/bike-rental"
        merge_commit = "9b03d7e"
      }]
      event = event.collaboration.model_change_accepted
    }

    given {
      examples = [{
        repository = "acme/bike-rental"
        commit_sha = "9b03d7e"
      }]
      event = event.collaboration.team_diagram_shared
    }

    then {
      examples = [{
        repository           = "acme/bike-rental"
        last_accepted_commit = "9b03d7e"
        last_shared_commit   = "9b03d7e"
        diagram_behind       = false
      }]
      readmodel = readmodel.team_diagram_status
    }
  }
}
