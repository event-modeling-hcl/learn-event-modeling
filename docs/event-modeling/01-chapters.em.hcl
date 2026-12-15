chapter "discovering_the_story" {
  description = <<-EOT
    The group plans a session, registers its sources, and tells the story of
    the domain: roles, business events, chapters, story order, and screens.
    It ends when each human role has a screen.
  EOT
  workflows = [
    workflow.plan_workshop,
    workflow.register_evidence_source,
    workflow.record_evidence,
    workflow.catalog_role,
    workflow.record_business_event,
    workflow.group_chapter,
    workflow.order_story_step,
    workflow.sketch_screen,
  ]
}

chapter "specifying_the_slices" {
  description = <<-EOT
    The modeler turns the story into slices: streams and their lifecycles,
    commands, automations with their todo lists, external mappings, read
    models, and the scenarios of each command and read model.
  EOT
  workflows = [
    workflow.bound_stream,
    workflow.map_lifecycle_states,
    workflow.derive_command,
    workflow.map_lifecycle_move,
    workflow.design_automation,
    workflow.map_external_fact,
    workflow.derive_read_model,
    workflow.write_command_scenario,
    workflow.write_read_model_scenario,
  ]
}

chapter "reviewing_the_model" {
  description = <<-EOT
    A review reports findings. The domain expert confirms fixes or accepts
    debt. Open questions travel to the domain expert on a question tour, and
    each answer becomes a decision. The facilitator sends the follow-up of the
    session.
  EOT
  workflows = [
    workflow.review_model,
    workflow.confirm_fix,
    workflow.accept_debt,
    workflow.raise_question,
    workflow.send_workshop_follow_up,
    workflow.open_questions,
    workflow.answer_question,
    workflow.apply_answer,
  ]
}

chapter "handing_over_to_delivery" {
  description = <<-EOT
    The developer gives each slice a delivery status and an owner team, the
    modeler summarizes each complete chapter, and a done slice reopens only
    with named approval.
  EOT
  workflows = [
    workflow.slice_plan,
    workflow.set_slice_status,
    workflow.assign_owner_team,
    workflow.summarize_chapter,
    workflow.reopen_slice,
  ]
}

chapter "sharing_the_model" {
  description = <<-EOT
    The team changes the shared model through review requests in the Git
    host. A reviewer merges each request; the merge accepts the change, and
    the team diagram catches up with the default branch.
  EOT
  workflows = [
    workflow.propose_model_change,
    workflow.review_model_change,
    workflow.record_accepted_change,
    workflow.team_diagram_status,
    workflow.share_team_diagram,
  ]
}
