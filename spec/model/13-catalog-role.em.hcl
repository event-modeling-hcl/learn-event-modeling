state_change "catalog_role" {
  description = "Trigger: the group names a kind of person, a system that acts without a person, or a team. Precondition: none. Roles are the first gate."

  screen "role_form" {
    actor  = actor.modeler
    fields = [field_type.modeling.role_id, field_type.modeling.business_name]
    to     = [command.catalog_role]

    field "role_kind" {
      type = "String"
    }

    field "can_do" {
      cardinality = "List"
      type        = "String"
    }

    field "cannot_do" {
      cardinality = "List"
      type        = "String"
    }
  }

  command "catalog_role" {
    aggregate         = aggregate.modeling.role
    creates_aggregate = true
    fields            = [field_type.modeling.role_id, field_type.modeling.business_name]
    to                = [event.modeling.role_cataloged]

    field "role_kind" {
      type = "String"
    }

    field "can_do" {
      cardinality = "List"
      type        = "String"
    }

    field "cannot_do" {
      cardinality = "List"
      type        = "String"
    }
  }

  scenario "human_role_is_cataloged" {
    case = "happy_path"

    when {
      examples = [{
        role_id       = "counter_clerk"
        business_name = "Counter Clerk"
        role_kind     = "human role"
        can_do        = ["rent a bike to a rider", "take back a bike"]
        cannot_do     = ["change the rental fee"]
      }]
      command = command.catalog_role
    }

    then {
      examples = [{
        role_id       = "counter_clerk"
        business_name = "Counter Clerk"
        role_kind     = "human role"
      }]
      event = event.modeling.role_cataloged
    }
  }

  scenario "generic_role_name_is_refused" {
    case = "refused_input"

    when {
      examples = [{
        role_id       = "user"
        business_name = "User"
        role_kind     = "human role"
      }]
      command = command.catalog_role
    }

    then {
      error = "A role has a business name such as Counter Clerk, never a generic name such as User or Admin."
    }
  }
}
