state_change "summarize_chapter" {
  description = "Trigger: the reviews of a chapter converged. Precondition: the chapter is complete, so its steps have a story order. A changed chapter gets an updated summary."

  screen "chapter_summary_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.chapter_id]
    to     = [command.summarize_chapter]

    field "summary" {
      type = "String"
    }
  }

  command "summarize_chapter" {
    aggregate = aggregate.modeling.chapter
    fields    = [field_type.modeling.chapter_id]
    to        = [event.modeling.chapter_summarized]

    field "summary" {
      type = "String"
    }
  }

  scenario "complete_chapter_is_summarized" {
    case = "happy_path"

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
        chapter_id = "renting_a_bike"
        summary    = "A rider rents a free bike at the counter and returns it before closing time."
      }]
      command = command.summarize_chapter
    }

    then {
      examples = [{
        chapter_id = "renting_a_bike"
        summary    = "A rider rents a free bike at the counter and returns it before closing time."
      }]
      event = event.modeling.chapter_summarized
    }
  }

  scenario "chapter_without_story_order_is_refused" {
    case = "state_violation"

    given {
      examples = [{
        chapter_id = "renting_a_bike"
      }]
      event = event.modeling.chapter_grouped
    }

    when {
      examples = [{
        chapter_id = "renting_a_bike"
        summary    = "A rider rents a free bike at the counter."
      }]
      command = command.summarize_chapter
    }

    then {
      error = "Only a complete chapter gets a summary. Its steps have no story order yet."
    }
  }
}
