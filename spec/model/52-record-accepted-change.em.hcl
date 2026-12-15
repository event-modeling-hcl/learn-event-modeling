automation "record_accepted_change" {
  description = "Translation. The Git host reports that a reviewer merged a review request. The step projects that foreign fact into the modeling language: the proposed model change is accepted. The source branch correlates the merge with the proposed change; the merge commit identifies a repeated delivery."

  readmodel "merged_review_requests" {
    description = "Review Request Merged adds a row with the source branch, the project, the merge commit, and the merge time."
    question    = "Which merged review requests did the Git host report?"
    from        = [event.git_host.review_request_merged]
    to          = [processor.merge_recorder]

    field "project_path" {
      type = "String"
    }

    field "source_branch" {
      type            = "String"
      correlation_key = true
    }

    field "merge_commit_sha" {
      type              = "String"
      deduplication_key = true
    }

    field "merged_at" {
      type = "DateTime"
    }
  }

  processor "merge_recorder" {
    to = [command.record_accepted_change]

    field "project_path" {
      type = "String"
    }

    field "source_branch" {
      type            = "String"
      correlation_key = true
    }

    field "merge_commit_sha" {
      type              = "String"
      deduplication_key = true
    }

    field "merged_at" {
      type = "DateTime"
    }
  }

  command "record_accepted_change" {
    aggregate = aggregate.collaboration.model_change
    to        = [event.collaboration.model_change_accepted]

    field "change_branch" {
      type = field_type.collaboration.change_branch
    }

    field "repository" {
      type = field_type.collaboration.repository
    }

    field "merge_commit" {
      type = field_type.collaboration.commit_sha
    }

    field "merged_at" {
      type = "DateTime"
    }
  }

  field_source {
    description = "Copied. The source branch of the merged request is the branch of the proposed change."
    inputs      = [processor.merge_recorder.field.source_branch]
    target      = command.record_accepted_change.field.change_branch
  }

  field_source {
    description = "Copied. The project path of the Git host names the model repository."
    inputs      = [processor.merge_recorder.field.project_path]
    target      = command.record_accepted_change.field.repository
  }

  field_source {
    description = "Copied. The merge commit is the default branch commit that holds the change."
    inputs      = [processor.merge_recorder.field.merge_commit_sha]
    target      = command.record_accepted_change.field.merge_commit
  }

  scenario "merged_request_accepts_the_proposed_change" {
    case = "happy_path"

    given {
      examples = [{
        change_branch = "model/late-fee-for-day-rentals"
        repository    = "acme/bike-rental"
      }]
      event = event.collaboration.model_change_proposed
    }

    given {
      examples = [{
        project_path     = "acme/bike-rental"
        source_branch    = "model/late-fee-for-day-rentals"
        merge_commit_sha = "9b03d7e"
        merged_at        = "2026-12-15T09:30:00Z"
      }]
      event = event.git_host.review_request_merged
    }

    when {
      processor = processor.merge_recorder
    }

    then {
      examples = [{
        change_branch = "model/late-fee-for-day-rentals"
        repository    = "acme/bike-rental"
        merge_commit  = "9b03d7e"
        merged_at     = "2026-12-15T09:30:00Z"
      }]
      event = event.collaboration.model_change_accepted
    }
  }

  scenario "reported_merge_appears" {
    case = "appear"

    given {
      examples = [{
        project_path     = "acme/bike-rental"
        source_branch    = "model/late-fee-for-day-rentals"
        merge_commit_sha = "9b03d7e"
        merged_at        = "2026-12-15T09:30:00Z"
      }]
      event = event.git_host.review_request_merged
    }

    then {
      examples = [{
        project_path     = "acme/bike-rental"
        source_branch    = "model/late-fee-for-day-rentals"
        merge_commit_sha = "9b03d7e"
        merged_at        = "2026-12-15T09:30:00Z"
      }]
      readmodel = readmodel.merged_review_requests
    }
  }
}
