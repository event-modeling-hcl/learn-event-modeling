evidence_source "method_contract" {
  kind     = "document"
  location = "contract/method.md"
}

evidence_source "hcl_binding" {
  kind     = "document"
  location = "contract/hcl-binding.md"
}

evidence_source "skills_readme" {
  kind     = "document"
  location = "plugins/emhcl-skills/README.md"
}

evidence_source "facilitating_workshop_skill" {
  kind     = "document"
  location = "plugins/emhcl-skills/skills/eventmodeling-facilitating-workshop/SKILL.md"
}

evidence_source "applying_answers_skill" {
  kind     = "document"
  location = "plugins/emhcl-skills/skills/eventmodeling-applying-answers/SKILL.md"
}

evidence_source "collaboration_skill" {
  kind     = "document"
  location = "plugins/emhcl/skills/em-collaborate/SKILL.md"
}

evidence_source "em_change_procedure" {
  kind     = "document"
  location = "plugins/emhcl/skills/em-collaborate/references/procedures/em-change.md"
}

evidence_source "em_review_procedure" {
  kind     = "document"
  location = "plugins/emhcl/skills/em-collaborate/references/procedures/em-review.md"
}

evidence_source "em_sync_procedure" {
  kind     = "document"
  location = "plugins/emhcl/skills/em-collaborate/references/procedures/em-sync.md"
}

evidence_source "diagrams_reference" {
  kind     = "document"
  location = "plugins/emhcl/skills/em-collaborate/references/diagrams.md"
}

evidence "facilitator_role" {
  certainty = "stated"
  location  = "section Participants, line 1 of the required roles"
  source    = evidence_source.facilitating_workshop_skill
  on        = actor.facilitator
}

evidence "modeler_holds_the_drawing" {
  certainty = "implied"
  location  = "section Remote format, rule 4; section Each part of the session, step 3"
  source    = evidence_source.facilitating_workshop_skill
  on        = actor.modeler
}

evidence "domain_expert_role" {
  certainty = "stated"
  location  = "section Participants, required roles"
  source    = evidence_source.facilitating_workshop_skill
  on        = actor.domain_expert
}

evidence "developer_judges_the_build" {
  certainty = "implied"
  location  = "section Each part of the session, paragraph on the lens of each role"
  source    = evidence_source.facilitating_workshop_skill
  on        = actor.developer
}

evidence "reviewer_merges" {
  certainty = "stated"
  location  = "section Select the procedure, last paragraph but one"
  source    = evidence_source.collaboration_skill
  on        = actor.reviewer
}

evidence "actors_sign_in" {
  certainty = "implied"
  location  = "section Data and files, paragraph 1: contents enter the Claude session under the data controls of the account"
  source    = evidence_source.skills_readme
  on        = actor.modeler
}

evidence "required_roles_rule" {
  certainty = "stated"
  location  = "section Participants, last paragraph"
  source    = evidence_source.facilitating_workshop_skill
  on        = command.plan_workshop.plan_workshop
}

evidence "code_pass_location_rule" {
  certainty = "stated"
  location  = "K8 Records, Analysis passes over code, rule 21"
  source    = evidence_source.method_contract
  on        = command.register_evidence_source.register_evidence_source
}

evidence "stated_evidence_needs_source" {
  certainty = "stated"
  location  = "K8 Records, Sources and certainty, rule 15"
  source    = evidence_source.method_contract
  on        = command.record_evidence.record_evidence
}

evidence "specific_role_rule" {
  certainty = "stated"
  location  = "K1 Elements, Causality, rule 17"
  source    = evidence_source.method_contract
  on        = command.derive_command.derive_command
}

evidence "states_before_moves" {
  certainty = "stated"
  location  = "H5 Streams and lifecycles, paragraph after the table"
  source    = evidence_source.hcl_binding
  on        = invalid_transition.stream.map_move_before_states
}

evidence "summary_of_complete_chapter" {
  certainty = "stated"
  location  = "K12 Gates, row 17"
  source    = evidence_source.method_contract
  on        = invalid_transition.chapter.summarize_unordered_chapter
}

evidence "contradicting_answer_rule" {
  certainty = "stated"
  location  = "section Procedure, steps 3 and 8"
  source    = evidence_source.applying_answers_skill
  on        = command.apply_answer.apply_answer
}

evidence "done_slice_lock" {
  certainty = "stated"
  location  = "K13 Edit permissions, Workflow permissions, last paragraph"
  source    = evidence_source.method_contract
  on        = command.set_slice_status.set_slice_status
}

evidence "core_errors_stay_local" {
  certainty = "stated"
  location  = "section Rules that always apply, rule 3"
  source    = evidence_source.collaboration_skill
  on        = command.propose_model_change.propose_model_change
}

evidence "draft_on_merge_profile_failure" {
  certainty = "stated"
  location  = "E2 Edit and repair, step 6; E5 Merge request"
  source    = evidence_source.em_change_procedure
  on        = command.propose_model_change.propose_model_change
}

evidence "review_needs_model_change" {
  certainty = "stated"
  location  = "section Steps, step 1"
  source    = evidence_source.em_review_procedure
  on        = command.review_model_change.review_model_change
}

evidence "merge_happens_in_git_host" {
  certainty = "stated"
  location  = "opening section, second paragraph"
  source    = evidence_source.collaboration_skill
  on        = event.git_host.review_request_merged
}

evidence "diagram_size_limit" {
  certainty = "stated"
  location  = "line 38, rule 1"
  source    = evidence_source.diagrams_reference
  on        = command.share_team_diagram.share_team_diagram
}

evidence "sync_needs_configuration" {
  certainty = "stated"
  location  = "section Steps, step 1"
  source    = evidence_source.em_sync_procedure
  on        = command.share_team_diagram.share_team_diagram
}

decision "writer_forms_show_no_prior_state" {
  statement = "The forms that record model parts, records, and requests get no read model."
  reason    = "Each form is a blank entry form. The person types or selects each value and the form shows no prior state."
}

decision "read_only_skills_stay_out" {
  statement = "The skills that only report, and the setup, view, and validate procedures, have no workflow in this model: explaining a flow, tracing a data journey, assessing change impact, measuring scenario coverage, auditing field lineage, stress testing, estimating delivery, detecting code drift, em-setup, em-view, and em-validate."
  reason    = "They write nothing in the model and record no business fact. A stress test or a drift check that the person confirms becomes requests through the same review steps."
}

decision "workshop_stays_inside_its_journeys" {
  statement = "Planning a workshop belongs to Discovering the Story, and its follow-up belongs to Reviewing the Model."
  reason    = "A workshop chapter would hold two steps. Each step belongs to the journey that it serves."
}

decision "writers_split_at_the_screens_gate" {
  statement = "The writers form two chapters: Discovering the Story ends with the screens, and Specifying the Slices starts with the streams."
  reason    = "One chapter would hold seventeen steps. The gates split the work into a story phase and a slice phase with their own rules."
}

decision "merge_request_url_ignored" {
  statement = "The translation ignores the merge request URL of the Git host."
  reason    = "Model Change Proposed already records the review request URL as its outward reference."
  on        = event.git_host.review_request_merged.field.merge_request_url
}

evidence_source "model_owner_answers" {
  kind     = "person"
  location = "Darcy, model owner: answers to the open questions on merges from the Git host"
}

decision "repeated_merge_is_refused" {
  statement = "When the Git host reports the same merge again, Record Accepted Change is refused: This change is already accepted."
  reason    = "Answer of the model owner. The change is accepted once; a repeated report is not a second acceptance."
  on        = processor.record_accepted_change.merge_recorder
}

decision "merge_without_proposal_is_recorded" {
  statement = "A merge of a model branch that no proposed change started records Model Change Merged Without Proposal, with the merge request description as its reason."
  reason    = "Answer of the model owner. The team keeps the fact and the reason that the person who merged wrote in the merge request."
  on        = command.record_accepted_change.record_accepted_change
}

evidence "repeated_merge_answer" {
  certainty = "stated"
  location  = "answer to the question on repeated merge delivery"
  source    = evidence_source.model_owner_answers
  on        = decision.repeated_merge_is_refused
}

evidence "merge_without_proposal_answer" {
  certainty = "stated"
  location  = "answer to the question on merges without proposal, and the follow-up on the origin of the reason"
  source    = evidence_source.model_owner_answers
  on        = decision.merge_without_proposal_is_recorded
}

hotspot "repeated_merge_delivery" {
  status   = "resolved"
  kind     = "question"
  category = "time"
  question = "When the Git host reports the same merge twice, does the second report record nothing, or is it refused as already accepted?"
  options  = ["The second report records nothing.", "The second report is refused: This change is already accepted.", "Leave it"]
  on       = processor.record_accepted_change.merge_recorder
}

hotspot "merge_without_proposal" {
  status   = "resolved"
  kind     = "question"
  category = "rule"
  question = "When a person merges a model branch that no proposed change started, what does the team record?"
  options  = ["Record it as an accepted change with its branch.", "Refuse it: No proposed change matches this branch.", "Leave it"]
  on       = command.record_accepted_change.record_accepted_change
}
