state_change "order_story_step" {
  description = "Trigger: the modeler places one step of a chapter after its predecessor. Precondition: the chapter exists. One run plots one chapter; each step names its trigger and its precondition."

  screen "story_step_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.chapter_id]
    to     = [command.order_story_step]

    field "step_id" {
      type = "String"
    }

    field "predecessor_id" {
      type     = "String"
      optional = true
    }

    field "trigger" {
      type = "String"
    }

    field "precondition" {
      type = "String"
    }
  }

  command "order_story_step" {
    aggregate = aggregate.modeling.chapter
    fields    = [field_type.modeling.chapter_id]
    to        = [event.modeling.story_step_ordered]

    field "step_id" {
      type = "String"
    }

    field "predecessor_id" {
      type     = "String"
      optional = true
    }

    field "trigger" {
      type = "String"
    }

    field "precondition" {
      type = "String"
    }
  }

  scenario "first_step_starts_the_story" {
    case = "happy_path"

    given {
      examples = [{
        chapter_id = "renting_a_bike"
      }]
      event = event.modeling.chapter_grouped
    }

    when {
      examples = [{
        chapter_id   = "renting_a_bike"
        step_id      = "free_bikes"
        trigger      = "Counter Clerk"
        precondition = "the shop is open"
      }]
      command = command.order_story_step
    }

    then {
      examples = [{
        chapter_id = "renting_a_bike"
        step_id    = "free_bikes"
        trigger    = "Counter Clerk"
      }]
      event = event.modeling.story_step_ordered
    }
  }

  scenario "next_step_follows_its_predecessor" {
    case = "variant"

    given {
      examples = [{
        chapter_id = "renting_a_bike"
      }]
      event = event.modeling.chapter_grouped
    }

    given {
      examples = [{
        chapter_id = "renting_a_bike"
        step_id    = "free_bikes"
      }]
      event = event.modeling.story_step_ordered
    }

    when {
      examples = [{
        chapter_id     = "renting_a_bike"
        step_id        = "rent_bike"
        predecessor_id = "free_bikes"
        trigger        = "Counter Clerk"
        precondition   = "the bike is free"
      }]
      command = command.order_story_step
    }

    then {
      examples = [{
        chapter_id     = "renting_a_bike"
        step_id        = "rent_bike"
        predecessor_id = "free_bikes"
      }]
      event = event.modeling.story_step_ordered
    }
  }
}
