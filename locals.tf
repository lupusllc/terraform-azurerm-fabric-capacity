# Helps to combine data, easier debug and remove complexity in the main resource.

locals {
  fabric_capacities_list = [
    for index, fabric_capacity in var.fabric_capacities : {
      # Most will try and use key/value fabric_capacity first, then try applicable defaults and then null as a last resort.

      ### Basic

      administration_members = fabric_capacity.administration_members
      location               = try(coalesce(fabric_capacity.location, try(var.defaults.location, null)), null)
      name                   = fabric_capacity.name
      resource_group_name    = try(coalesce(fabric_capacity.resource_group_name, try(var.defaults.resource_group_name, null)), null)
      sku                    = [fabric_capacity.sku] # Dynamic block needs to be a list, but it's a single item so we're making this just an object for a better user exp.
      # Merges fabric_capacity or default tags with required tags.
      tags = merge(
        # Count fabric_capacity tags, if greater than 0 use them, otherwise try defaults tags if they exist, if not use a blank map. 
        length(fabric_capacity.tags) > 0 ? fabric_capacity.tags : try(var.defaults.tags, {}),
        try(var.required.tags, {})
      )

      ###### Role Assignments

      role_assignments = fabric_capacity.role_assignments
    }
  ]

  # Used to create unique id for for_each loops, as just using the name may not be unique.
  fabric_capacities = {
    for fabric_capacity in local.fabric_capacities_list : "${fabric_capacity.resource_group_name}>${fabric_capacity.name}" => fabric_capacity
  }

  # Used to create unique id for for_each loops, as just using the name may not be unique.
  # Filters out any empty role assignment lists.
  role_assignments = {
    for fabric_capacity in local.fabric_capacities_list : "${fabric_capacity.resource_group_name}>${fabric_capacity.name}" => fabric_capacity.role_assignments if length(fabric_capacity.role_assignments) > 0
  }

}