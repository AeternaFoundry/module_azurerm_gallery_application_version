variable "gallery_application_versions" {
  description = <<EOT
Map of gallery_application_versions, attributes below
Required:
    - gallery_application_id
    - location
    - name
    - manage_action (block):
        - install (required)
        - remove (required)
        - update (optional)
    - source (block):
        - default_configuration_link (optional)
        - media_link (required)
    - target_region (block):
        - exclude_from_latest (optional)
        - name (required)
        - regional_replica_count (required)
        - storage_account_type (optional)
Optional:
    - config_file
    - enable_health_check
    - end_of_life_date
    - exclude_from_latest
    - package_file
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    gallery_application_id = string
    location               = string
    name                   = string
    config_file            = optional(string)
    enable_health_check    = optional(bool)
    end_of_life_date       = optional(string)
    exclude_from_latest    = optional(bool)
    package_file           = optional(string)
    tags                   = optional(map(string))
    manage_action = object({
      install = string
      remove  = string
      update  = optional(string)
    })
    source = object({
      default_configuration_link = optional(string)
      media_link                 = string
    })
    target_region = list(object({
      exclude_from_latest    = optional(bool)
      name                   = string
      regional_replica_count = number
      storage_account_type   = optional(string)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        length(v.target_region) >= 1
      )
    ])
    error_message = "Each target_region list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        (contains(["latest", "recent"], v.name)) || (can(regex("^([0-9]{1,10}\\.[0-9]{1,10}\\.[0-9]{1,10})$", v.name)))
      )
    ])
    error_message = "any of: must be one of: \"latest\", \"recent\"; expected to be in the format `1.2.3`, `latest`, or `recent`"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        can(regex("^(/[^/]+/[^/]+)+$", v.gallery_application_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        v.config_file == null || (length(v.config_file) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        length(v.manage_action.install) >= 1 && length(v.manage_action.install) <= 4096
      )
    ])
    error_message = "must be between 1 and 4096 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        length(v.manage_action.remove) >= 1 && length(v.manage_action.remove) <= 4096
      )
    ])
    error_message = "must be between 1 and 4096 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        v.manage_action.update == null || (length(v.manage_action.update) >= 1 && length(v.manage_action.update) <= 4096)
      )
    ])
    error_message = "must be between 1 and 4096 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        v.package_file == null || (length(v.package_file) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        alltrue([for item in v.target_region : (length(trimspace(item.name)) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        alltrue([for item in v.target_region : (item.regional_replica_count >= 1 && item.regional_replica_count <= 10)])
      )
    ])
    error_message = "must be between 1 and 10"
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        alltrue([for item in v.target_region : (item.storage_account_type == null || (contains(["Premium_LRS", "Standard_LRS", "Standard_ZRS"], item.storage_account_type)))])
      )
    ])
    error_message = "must be one of: \"Premium_LRS\", \"Standard_LRS\", \"Standard_ZRS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.gallery_application_versions : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

