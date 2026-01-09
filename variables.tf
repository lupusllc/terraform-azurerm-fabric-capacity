### Defaults

variable "defaults" {
  default     = {} # Defaults to an empty map.
  description = "Defaults used for resources when nothing is specified for the resource."
  nullable    = false # This will treat null values as unset, which will allow for use of defaults.
  type        = any
}

### Required

variable "required" {
  default     = {} # Defaults to an empty map.
  description = "Required resource values, as applicable."
  nullable    = false # This will treat null values as unset, which will allow for use of defaults.
  type        = any
}

### Dependencies

### Resources

variable "fabric_capacities" {
  default     = [] # Defaults to an empty list.
  description = "Fabric Capacities."
  nullable    = false # This will treat null values as unset, which will allow for use of defaults.
  type = list(object({
    ### Basic

    administration_members = optional(list(string), []) # List of SPN object IDs or user UPNs to assign as administration members.
    location               = optional(string, null)
    name                   = string
    resource_group_name    = optional(string, null)
    sku = optional(object({
      name = optional(string, "F2")     # F2, F4, F8, F16, F32, F64, F128, F256, F512, F1024, F2048. Defaults to F2.
      tier = optional(string, "Fabric") # Fabric is the only option right now. Defaults to Fabric.
    }), {})                             # A blank object will give us all the internal object defaults if not defined, which we want in this case.
    tags = optional(map(string), {})

    ###### Role Assignments

    # This allows role assignments to be assigned as part of this module, since scope is already known.
    role_assignments = optional(any, [])
  }))
}
