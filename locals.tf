# Helps to combine data, easier debug and remove complexity in the main resource.

locals {
  fabric_capacities_list = [
    for index, settings in var.fabric_capacities : {
      # Most will try and use key/value settings first, then try applicable defaults and then null as a last resort.

      ### Basic

      administration_members = settings.administration_members
      location               = try(coalesce(settings.location, try(var.defaults.location, null)), null)
      name                   = settings.name
      resource_group_name    = try(coalesce(settings.resource_group_name, try(var.defaults.resource_group_name, null)), null)
      sku                    = settings.sku
      # Merges settings or default tags with required tags.
      tags = merge(
        # Count settings tags, if greater than 0 use them, otherwise try defaults tags if they exist, if not use a blank map. 
        length(settings.tags) > 0 ? settings.tags : try(var.defaults.tags, {}),
        try(var.required.tags, {})
      )

      ###### Role Assignments

      role_assignments = settings.role_assignments
    }
  ]

  # Used to create unique id for for_each loops, as just using the name may not be unique.
  fabric_capacities = {
    for index, settings in local.fabric_capacities_list : "${settings.resource_group_name}>${settings.name}" => settings
  }

  # Used to create unique id for for_each loops, as just using the name may not be unique.
  # Filters out any empty role assignment lists.
  role_assignments = {
    for index, settings in local.fabric_capacities_list : "${settings.resource_group_name}>${settings.name}" => settings.role_assignments if length(settings.role_assignments) > 0
  }

}