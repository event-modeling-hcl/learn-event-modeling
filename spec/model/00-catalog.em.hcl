board {
  workflows = [
    workflow.plan_workshop,
    workflow.register_evidence_source,
    workflow.record_evidence,
    workflow.catalog_role,
    workflow.record_business_event,
    workflow.group_chapter,
    workflow.order_story_step,
    workflow.sketch_screen,
    workflow.bound_stream,
    workflow.map_lifecycle_states,
    workflow.derive_command,
    workflow.map_lifecycle_move,
    workflow.design_automation,
    workflow.map_external_fact,
    workflow.derive_read_model,
    workflow.write_command_scenario,
    workflow.write_read_model_scenario,
    workflow.review_model,
    workflow.confirm_fix,
    workflow.accept_debt,
    workflow.raise_question,
    workflow.send_workshop_follow_up,
    workflow.open_questions,
    workflow.answer_question,
    workflow.apply_answer,
    workflow.slice_plan,
    workflow.set_slice_status,
    workflow.assign_owner_team,
    workflow.summarize_chapter,
    workflow.reopen_slice,
    workflow.propose_model_change,
    workflow.review_model_change,
    workflow.record_accepted_change,
    workflow.team_diagram_status,
    workflow.share_team_diagram,
  ]
}

actor "facilitator" {
  description   = "Plans the workshop, guides the group through the parts in gate order, keeps time, and sends the follow-up summary. Writes no model part."
  auth_required = true
}

actor "modeler" {
  description   = "The participant who holds the drawing. Brings the statements of the group to the writing assistant and asks for each model part, review, and change request. Cannot answer business questions for the domain expert."
  auth_required = true
}

actor "domain_expert" {
  title         = "Domain expert or product owner"
  description   = "Knows the business. Answers open questions, confirms review fixes, and accepts findings as debt. Does not write model parts."
  auth_required = true
}

actor "developer" {
  description   = "Judges whether the team can build each slice. Writes the delivery status and the owner team of each slice, and asks to reopen done slices."
  auth_required = true
}

actor "reviewer" {
  description   = "Reviews a model merge request and merges it in the Git host after CI passes. The plugin never merges for the reviewer."
  auth_required = true
}

system "git_host" {
  title       = "Git host"
  description = "GitLab or GitHub. Holds the model repository and merges review requests."
  external    = true
}

bounded_context "discovery" {
  description = "Workshops and the sources of evidence for the model."

  aggregate "workshop" {
    description = "One modeling session with a group of people."
    identity    = field_type.workshop_id
  }

  aggregate "evidence_source" {
    description = "One document, code pass, running application, or person that supplies facts."
    identity    = field_type.evidence_source_id
  }

  aggregate "evidence" {
    description = "One fact that supports one element, with its certainty."
    identity    = field_type.evidence_id
  }

  field_type "workshop_id" {
    type         = "String"
    id_attribute = true
    example      = "renting_workshop_1"
  }

  field_type "evidence_source_id" {
    type         = "String"
    id_attribute = true
    example      = "rental_policy"
  }

  field_type "evidence_id" {
    type         = "String"
    id_attribute = true
    example      = "late_fee_rule"
  }

  field_type "source_kind" {
    type    = "String"
    example = "document"
  }

  field_type "certainty" {
    type    = "String"
    example = "stated"
  }

  field_type "location" {
    type    = "String"
    example = "docs/rental-policy.pdf, section 3, page 2"
  }

  event "workshop_planned" {
    aggregate = aggregate.workshop
    fields    = [field_type.workshop_id]

    field "domain" {
      type    = "String"
      example = "Bike rental"
    }

    field "goal" {
      type    = "String"
      example = "Model the journey of renting a bike"
    }

    field "held_on" {
      type    = "Date"
      example = "2026-12-10"
    }

    field "length_minutes" {
      type    = "Int"
      example = 180
    }

    field "format" {
      type    = "String"
      example = "room"
    }

    field "participant_roles" {
      cardinality = "List"
      type        = "String"
      example     = ["product owner", "developer", "developer", "tester", "facilitator"]
    }
  }

  event "workshop_followed_up" {
    aggregate = aggregate.workshop
    fields    = [field_type.workshop_id]

    field "first_failing_gate" {
      type    = "String"
      example = "read models"
    }

    field "next_steps" {
      cardinality = "List"
      type        = "String"
      example     = ["Ana answers the late fee question by 2026-12-12"]
    }

    field "sent_on" {
      type    = "Date"
      example = "2026-12-11"
    }
  }

  event "evidence_source_registered" {
    aggregate = aggregate.evidence_source
    fields    = [field_type.evidence_source_id, field_type.source_kind, field_type.location]
  }

  event "evidence_recorded" {
    aggregate = aggregate.evidence
    fields    = [field_type.evidence_id, field_type.certainty, field_type.location]

    field "element_id" {
      type    = "String"
      example = "bike_rented"
    }

    field "evidence_source_id" {
      type     = field_type.evidence_source_id
      optional = true
    }
  }
}

bounded_context "modeling" {
  description = "The parts of the event model that the writers record: roles, events, chapters, story order, screens, streams, lifecycles, commands, automations, external mappings, read models, and scenarios."

  aggregate "role" {
    identity = field_type.role_id
  }

  aggregate "business_event" {
    description = "One business fact type of the modeled domain."
    identity    = field_type.business_event_id
  }

  aggregate "chapter" {
    identity = field_type.chapter_id
  }

  aggregate "screen" {
    identity = field_type.screen_id
  }

  aggregate "stream" {
    description = "The history of one business identity of the modeled domain, with its lifecycle."
    identity    = field_type.stream_id
  }

  aggregate "command" {
    identity = field_type.command_id
  }

  aggregate "automation" {
    description = "One system processor with its todo list, and for a translation its payload mapping."
    identity    = field_type.automation_id
  }

  aggregate "read_model" {
    identity = field_type.read_model_id
  }

  aggregate "scenario" {
    identity = field_type.scenario_id
  }

  field_type "role_id" {
    type         = "String"
    id_attribute = true
    example      = "counter_clerk"
  }

  field_type "business_event_id" {
    type         = "String"
    id_attribute = true
    example      = "bike_rented"
  }

  field_type "chapter_id" {
    type         = "String"
    id_attribute = true
    example      = "renting_a_bike"
  }

  field_type "screen_id" {
    type         = "String"
    id_attribute = true
    example      = "rent_bike_page"
  }

  field_type "stream_id" {
    type         = "String"
    id_attribute = true
    example      = "rental"
  }

  field_type "command_id" {
    type         = "String"
    id_attribute = true
    example      = "rent_bike"
  }

  field_type "automation_id" {
    type         = "String"
    id_attribute = true
    example      = "late_fee_charger"
  }

  field_type "read_model_id" {
    type         = "String"
    id_attribute = true
    example      = "open_rentals"
  }

  field_type "scenario_id" {
    type         = "String"
    id_attribute = true
    example      = "closed_shop_takes_no_rental"
  }

  field_type "business_name" {
    type    = "String"
    example = "Bike Rented"
  }

  field_type "field_names" {
    cardinality = "List"
    type        = "String"
    example     = ["rental_id", "bike_id", "rented_at"]
  }

  field_type "event_list" {
    cardinality = "List"
    type        = "String"
    example     = ["bike_rented", "bike_returned"]
  }

  event "role_cataloged" {
    aggregate = aggregate.role
    fields    = [field_type.role_id, field_type.business_name]

    field "role_kind" {
      type    = "String"
      example = "human role"
    }

    field "can_do" {
      cardinality = "List"
      type        = "String"
      example     = ["rent a bike to a rider", "take back a bike"]
    }

    field "cannot_do" {
      cardinality = "List"
      type        = "String"
      example     = ["change the rental fee"]
    }
  }

  event "business_event_recorded" {
    aggregate = aggregate.business_event
    fields    = [field_type.business_event_id, field_type.business_name]

    field "identity_field" {
      type    = "String"
      example = "rental_id"
    }

    field "key_facts" {
      cardinality = "List"
      type        = "String"
      example     = ["bike_id", "rented_at"]
    }
  }

  event "chapter_grouped" {
    aggregate = aggregate.chapter
    fields    = [field_type.chapter_id, field_type.business_name]

    field "member_events" {
      type = field_type.event_list
    }
  }

  event "story_step_ordered" {
    aggregate = aggregate.chapter
    fields    = [field_type.chapter_id]

    field "step_id" {
      type    = "String"
      example = "rent_bike"
    }

    field "predecessor_id" {
      type     = "String"
      optional = true
      example  = "free_bikes"
    }

    field "trigger" {
      type    = "String"
      example = "Counter Clerk"
    }

    field "precondition" {
      type    = "String"
      example = "the bike is free"
    }
  }

  event "chapter_summarized" {
    aggregate = aggregate.chapter
    fields    = [field_type.chapter_id]

    field "summary" {
      type    = "String"
      example = "A rider rents a free bike at the counter and returns it before closing time."
    }
  }

  event "screen_sketched" {
    aggregate = aggregate.screen
    fields    = [field_type.screen_id, field_type.role_id]

    field "shown_fields" {
      type = field_type.field_names
    }

    field "entered_fields" {
      type = field_type.field_names
    }

    field "actions" {
      cardinality = "List"
      type        = "String"
      example     = ["Rent Bike"]
    }
  }

  event "stream_bounded" {
    aggregate = aggregate.stream
    fields    = [field_type.stream_id]

    field "identity_field" {
      type    = "String"
      example = "rental_id"
    }

    field "member_events" {
      type = field_type.event_list
    }
  }

  event "lifecycle_states_mapped" {
    aggregate = aggregate.stream
    fields    = [field_type.stream_id]

    field "states" {
      cardinality = "List"
      type        = "Custom"
      example = [
        { name = "Rented", path = "main", end = false },
        { name = "Returned", path = "main", end = true },
      ]

      subfield "name" {
        type = "String"
      }

      subfield "path" {
        type = "String"
      }

      subfield "end" {
        type = "Boolean"
      }
    }
  }

  event "lifecycle_move_mapped" {
    aggregate = aggregate.stream
    fields    = [field_type.stream_id, field_type.command_id]

    field "move_kind" {
      type    = "String"
      example = "refused move"
    }

    field "states_before" {
      cardinality = "List"
      type        = "String"
      example     = ["Returned"]
    }

    field "state_after" {
      type     = "String"
      optional = true
      example  = "Returned"
    }

    field "reason" {
      type     = "String"
      optional = true
      example  = "A returned bike cannot be returned again."
    }
  }

  event "command_derived" {
    aggregate = aggregate.command
    fields    = [field_type.command_id, field_type.business_name, field_type.role_id, field_type.field_names]

    field "issuer_id" {
      type    = "String"
      example = "rent_bike_page"
    }

    field "success_event_id" {
      type = field_type.business_event_id
    }
  }

  event "automation_designed" {
    aggregate = aggregate.automation
    fields    = [field_type.automation_id, field_type.business_name]

    field "step_kind" {
      type    = "String"
      example = "worker"
    }

    field "trigger_event_id" {
      type = field_type.business_event_id
    }

    field "todo_question" {
      type    = "String"
      example = "Which rentals passed closing time without a return?"
    }

    field "issued_command_id" {
      type = field_type.command_id
    }
  }

  event "external_fact_mapped" {
    aggregate = aggregate.automation
    fields    = [field_type.automation_id]

    field "foreign_field" {
      type    = "String"
      example = "amount_cents"
    }

    field "local_field" {
      type    = "String"
      example = "fee"
    }

    field "classification" {
      type    = "String"
      example = "inferred"
    }

    field "rule" {
      type     = "String"
      optional = true
      example  = "fee in euros is amount_cents divided by 100"
    }
  }

  event "read_model_derived" {
    aggregate = aggregate.read_model
    fields    = [field_type.read_model_id, field_type.business_name, field_type.screen_id]

    field "question" {
      type    = "String"
      example = "Which rentals of this shop are open now?"
    }

    field "feeding_events" {
      type = field_type.event_list
    }

    field "freshness" {
      type    = "String"
      example = "a few seconds"
    }
  }

  event "command_scenario_written" {
    aggregate = aggregate.scenario
    fields    = [field_type.scenario_id, field_type.command_id]

    field "case" {
      type    = "String"
      example = "state_violation"
    }

    field "given_facts" {
      cardinality = "List"
      type        = "String"
      example     = ["Shop Closed at 18:00"]
    }

    field "outcome" {
      type    = "String"
      example = "A closed shop takes no new rentals."
    }
  }

  event "read_model_scenario_written" {
    aggregate = aggregate.scenario
    fields    = [field_type.scenario_id, field_type.read_model_id]

    field "case" {
      type    = "String"
      example = "appear"
    }

    field "given_facts" {
      cardinality = "List"
      type        = "String"
      example     = ["Bike Rented: rental r-17, bike b-4"]
    }

    field "expected_rows" {
      cardinality = "List"
      type        = "String"
      example     = ["rental r-17, bike b-4"]
    }

    field "empty_list" {
      type    = "Boolean"
      example = false
    }
  }
}

bounded_context "review" {
  description = "Reviews, open questions, requests, and decisions about the model."

  aggregate "model_review" {
    identity = field_type.review_id
  }

  aggregate "request" {
    description = "A change that one part needs from the writer of another part."
    identity    = field_type.request_id
  }

  aggregate "decision" {
    identity = field_type.decision_id
  }

  aggregate "question" {
    description = "One open question for the person who decides."
    identity    = field_type.question_id
  }

  field_type "review_id" {
    type         = "String"
    id_attribute = true
    example      = "review_2026_12_14"
  }

  field_type "request_id" {
    type         = "String"
    id_attribute = true
    example      = "split_rent_bike_page"
  }

  field_type "decision_id" {
    type         = "String"
    id_attribute = true
    example      = "keep_open_rentals_fan_in"
  }

  field_type "question_id" {
    type         = "String"
    id_attribute = true
    example      = "late_fee_deadline"
  }

  field_type "element_id" {
    type    = "String"
    example = "rent_bike_page"
  }

  field_type "question_category" {
    type    = "String"
    example = "rule"
  }

  event "model_reviewed" {
    aggregate = aggregate.model_review

    field "review_id" {
      type      = field_type.review_id
      generated = true
    }

    field "scope" {
      type    = "String"
      example = "chapter Renting a Bike"
    }

    field "verdict" {
      type    = "String"
      example = "PASS WITH WARNINGS"
    }

    field "findings" {
      cardinality = "List"
      type        = "Custom"
      example = [{
        element  = "Return Bike Page"
        rule     = "One screen starts one action."
        evidence = "The page starts Return Bike and Report Damage."
        fix      = "Split the page into two screens (screens)."
        severity = "warning"
      }]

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

  event "fix_requested" {
    aggregate = aggregate.request
    fields    = [field_type.element_id]

    field "request_id" {
      type      = field_type.request_id
      generated = true
    }

    field "concerns_part" {
      type    = "String"
      example = "screens"
    }

    field "wording" {
      type    = "String"
      example = "Split Return Bike Page into one screen for Return Bike and one for Report Damage."
    }
  }

  event "debt_accepted" {
    aggregate = aggregate.decision
    fields    = [field_type.element_id]

    field "decision_id" {
      type      = field_type.decision_id
      generated = true
    }

    field "statement" {
      type    = "String"
      example = "Open Rentals keeps four feeding events."
    }

    field "reason" {
      type    = "String"
      example = "The clerk reads one list of open rentals."
    }

    field "signal" {
      type     = "String"
      optional = true
      example  = "EM403"
    }
  }

  event "question_raised" {
    aggregate = aggregate.question
    fields    = [field_type.question_id, field_type.element_id, field_type.question_category]

    field "wording" {
      type    = "String"
      example = "When does a late fee start: at closing time or one hour after it?"
    }

    field "options" {
      cardinality = "List"
      type        = "String"
      example     = ["At closing time", "One hour after closing time", "Leave it"]
    }
  }

  event "question_answered" {
    aggregate = aggregate.question
    fields    = [field_type.question_id]

    field "answer" {
      type    = "String"
      example = "One hour after closing time"
    }

    field "answered_by" {
      type    = "String"
      pii     = true
      example = "Ana Lima"
    }
  }

  event "answer_applied" {
    aggregate = aggregate.question
    fields    = [field_type.question_id]

    field "decision_statement" {
      type    = "String"
      example = "A late fee starts one hour after closing time."
    }

    field "requested_part" {
      type    = "String"
      example = "command scenarios"
    }
  }
}

bounded_context "delivery" {
  description = "The delivery status and the owner team of each slice of the modeled domain."

  aggregate "slice" {
    description = "One workflow of the modeled domain, planned for the build."
    identity    = field_type.slice_id
  }

  field_type "slice_id" {
    type         = "String"
    id_attribute = true
    example      = "rent_bike"
  }

  field_type "slice_status" {
    type    = "String"
    example = "planned"
  }

  event "slice_status_set" {
    aggregate = aggregate.slice
    fields    = [field_type.slice_id, field_type.slice_status]
  }

  event "owner_team_assigned" {
    aggregate = aggregate.slice
    fields    = [field_type.slice_id]

    field "team_name" {
      type    = "String"
      example = "rentals_team"
    }
  }

  event "slice_reopened" {
    aggregate = aggregate.slice
    fields    = [field_type.slice_id]

    field "approved_change" {
      type    = "String"
      example = "Add the deposit field to Rent Bike"
    }

    field "approved_by" {
      type    = "String"
      pii     = true
      example = "Ana Lima"
    }
  }
}

bounded_context "collaboration" {
  description = "Model changes that travel through review requests in the Git host, and the shared team diagram."

  aggregate "model_change" {
    description = "One proposed change of the model on its own branch."
    identity    = field_type.change_branch
  }

  aggregate "team_diagram" {
    description = "The shared diagram that mirrors the default branch of one repository."
    identity    = field_type.repository
  }

  field_type "change_branch" {
    type         = "String"
    id_attribute = true
    example      = "model/late-fee-for-day-rentals"
  }

  field_type "repository" {
    type         = "String"
    id_attribute = true
    example      = "acme/bike-rental"
  }

  field_type "commit_sha" {
    type    = "String"
    example = "4f2a9c1"
  }

  event "model_change_proposed" {
    aggregate = aggregate.model_change
    fields    = [field_type.change_branch, field_type.repository]

    field "review_request_url" {
      type      = "String"
      generated = true
      example   = "https://gitlab.example.com/acme/bike-rental/-/merge_requests/42"
    }

    field "draft" {
      type    = "Boolean"
      example = false
    }
  }

  event "model_change_reviewed" {
    aggregate = aggregate.model_change
    fields    = [field_type.change_branch]

    field "passes_merge_profile" {
      type    = "Boolean"
      example = true
    }

    field "changed_slices" {
      cardinality = "List"
      type        = "String"
      example     = ["charge_late_fee"]
    }

    field "review_notes" {
      cardinality = "List"
      type        = "String"
      example     = ["model/30-charge-late-fee.em.hcl:12:3: Review: the late fee has no scenario one minute after the deadline"]
    }
  }

  event "model_change_accepted" {
    aggregate = aggregate.model_change
    fields    = [field_type.change_branch, field_type.repository]

    field "merge_commit" {
      type = field_type.commit_sha
    }

    field "merged_at" {
      type    = "DateTime"
      example = "2026-12-15T09:30:00Z"
    }
  }

  event "model_change_merged_without_proposal" {
    aggregate = aggregate.model_change
    fields    = [field_type.change_branch, field_type.repository]

    field "merge_commit" {
      type = field_type.commit_sha
    }

    field "merged_at" {
      type    = "DateTime"
      example = "2026-12-16T17:05:00Z"
    }

    field "reason" {
      type    = "String"
      example = "Urgent fix of the late fee amount, agreed with the product owner by phone."
    }
  }

  event "team_diagram_shared" {
    aggregate = aggregate.team_diagram
    fields    = [field_type.repository, field_type.commit_sha]

    field "artifact_url" {
      type      = "String"
      generated = true
      example   = "https://claude.ai/public/artifacts/7c1e"
    }
  }
}

bounded_context "git_host" {
  description = "Facts that the Git host reports about review requests."
  owner       = system.git_host
  external    = true

  event "review_request_merged" {
    field "merge_request_url" {
      type    = "String"
      example = "https://gitlab.example.com/acme/bike-rental/-/merge_requests/42"
    }

    field "project_path" {
      type    = "String"
      example = "acme/bike-rental"
    }

    field "source_branch" {
      type    = "String"
      example = "model/late-fee-for-day-rentals"
    }

    field "merge_commit_sha" {
      type    = "String"
      example = "9b03d7e"
    }

    field "merged_at" {
      type    = "DateTime"
      example = "2026-12-15T09:30:00Z"
    }

    field "merge_description" {
      type    = "String"
      example = "Urgent fix of the late fee amount, agreed with the product owner by phone."
    }
  }
}
