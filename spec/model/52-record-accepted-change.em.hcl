automation "record_accepted_change" {
  description = "Translation. The Git host reports that a reviewer merged a review request. The step projects that foreign fact into the modeling language: the proposed model change is accepted. A merge of a branch that no proposed change started is recorded as merged without proposal, with the merge request description as its reason. The source branch correlates the merge with the proposed change; the merge commit identifies a repeated delivery, which is refused."

  readmodel "merged_review_requests" {
    description = "Review Request Merged adds a row with the source branch, the project, the merge commit, the merge time, and the merge request description."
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

    field "merge_description" {
      type = "String"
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

    field "merge_description" {
      type = "String"
    }
  }

  command "record_accepted_change" {
    aggregate = aggregate.collaboration.model_change
    to        = [event.collaboration.model_change_accepted, event.collaboration.model_change_merged_without_proposal]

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

    field "reason" {
      type = "String"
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

  field_source {
    description = "Copied. The description that the person wrote in the merge request is the reason of the merge."
    inputs      = [processor.merge_recorder.field.merge_description]
    target      = command.record_accepted_change.field.reason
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
        project_path      = "acme/bike-rental"
        source_branch     = "model/late-fee-for-day-rentals"
        merge_commit_sha  = "9b03d7e"
        merged_at         = "2026-12-15T09:30:00Z"
        merge_description = "Adds the late fee for day rentals."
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

  scenario "repeated_merge_report_is_refused" {
    case = "business_duplicate"

    given {
      examples = [{
        change_branch = "model/late-fee-for-day-rentals"
        repository    = "acme/bike-rental"
        merge_commit  = "9b03d7e"
        merged_at     = "2026-12-15T09:30:00Z"
      }]
      event = event.collaboration.model_change_accepted
    }

    given {
      examples = [{
        project_path      = "acme/bike-rental"
        source_branch     = "model/late-fee-for-day-rentals"
        merge_commit_sha  = "9b03d7e"
        merged_at         = "2026-12-15T09:30:00Z"
        merge_description = "Adds the late fee for day rentals."
      }]
      event = event.git_host.review_request_merged
    }

    when {
      processor = processor.merge_recorder
    }

    then {
      error = "This change is already accepted."
    }
  }

  scenario "merge_without_proposal_is_recorded_with_its_reason" {
    case = "alternative_path"

    given {
      examples = [{
        project_path      = "acme/bike-rental"
        source_branch     = "model/fix-late-fee-amount"
        merge_commit_sha  = "c41e8a2"
        merged_at         = "2026-12-16T17:05:00Z"
        merge_description = "Urgent fix of the late fee amount, agreed with the product owner by phone."
      }]
      event = event.git_host.review_request_merged
    }

    when {
      processor = processor.merge_recorder
    }

    then {
      examples = [{
        change_branch = "model/fix-late-fee-amount"
        repository    = "acme/bike-rental"
        merge_commit  = "c41e8a2"
        merged_at     = "2026-12-16T17:05:00Z"
        reason        = "Urgent fix of the late fee amount, agreed with the product owner by phone."
      }]
      event = event.collaboration.model_change_merged_without_proposal
    }
  }

  scenario "reported_merge_appears" {
    case = "appear"

    given {
      examples = [{
        project_path      = "acme/bike-rental"
        source_branch     = "model/late-fee-for-day-rentals"
        merge_commit_sha  = "9b03d7e"
        merged_at         = "2026-12-15T09:30:00Z"
        merge_description = "Adds the late fee for day rentals."
      }]
      event = event.git_host.review_request_merged
    }

    then {
      examples = [{
        project_path      = "acme/bike-rental"
        source_branch     = "model/late-fee-for-day-rentals"
        merge_commit_sha  = "9b03d7e"
        merged_at         = "2026-12-15T09:30:00Z"
        merge_description = "Adds the late fee for day rentals."
      }]
      readmodel = readmodel.merged_review_requests
    }
  }
}
