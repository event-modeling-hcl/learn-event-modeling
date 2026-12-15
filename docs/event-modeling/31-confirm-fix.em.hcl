state_change "confirm_fix" {
  description = "Trigger: the domain expert reads a review finding and confirms its fix. Precondition: a review reported the finding. The confirmed fix becomes a request on its element for the writer of the named part; the review itself changes nothing."

  screen "fix_confirmation" {
    actor  = actor.domain_expert
    fields = [field_type.review.element_id]
    to     = [command.confirm_fix]

    field "concerns_part" {
      type = "String"
    }

    field "wording" {
      type = "String"
    }
  }

  command "confirm_fix" {
    aggregate         = aggregate.review.request
    creates_aggregate = true
    fields            = [field_type.review.element_id]
    to                = [event.review.fix_requested]

    field "concerns_part" {
      type = "String"
    }

    field "wording" {
      type = "String"
    }
  }

  scenario "confirmed_fix_becomes_a_request" {
    case = "happy_path"

    when {
      examples = [{
        element_id    = "return_bike_page"
        concerns_part = "screens"
        wording       = "Split Return Bike Page into one screen for Return Bike and one for Report Damage."
      }]
      command = command.confirm_fix
    }

    then {
      examples = [{
        request_id    = "split_return_bike_page"
        element_id    = "return_bike_page"
        concerns_part = "screens"
      }]
      event = event.review.fix_requested
    }
  }
}
