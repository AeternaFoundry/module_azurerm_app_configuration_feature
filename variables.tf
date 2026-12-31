variable "app_configuration_features" {
  description = <<EOT
Map of app_configuration_features, attributes below
Required:
    - configuration_store_id
    - name
Optional:
    - description
    - enabled
    - etag
    - key
    - label
    - locked
    - percentage_filter_value
    - tags
    - custom_filter (block):
        - name (required)
        - parameters (optional)
    - targeting_filter (block):
        - default_rollout_percentage (required)
        - groups (optional, block):
            - name (required)
            - rollout_percentage (required)
        - users (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - timewindow_filter (block):
        - end (optional)
        - start (optional)
EOT

  type = map(object({
    configuration_store_id  = string
    name                    = string
    description             = optional(string)
    enabled                 = optional(bool)
    etag                    = optional(string)
    key                     = optional(string)
    label                   = optional(string)
    locked                  = optional(bool)
    percentage_filter_value = optional(number)
    tags                    = optional(map(string))
    custom_filter = optional(list(object({
      name       = string
      parameters = optional(map(string))
    })))
    targeting_filter = optional(list(object({
      default_rollout_percentage = number
      groups = optional(list(object({
        name               = string
        rollout_percentage = number
      })))
      users = optional(list(string))
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    timewindow_filter = optional(list(object({
      end   = optional(string)
      start = optional(string)
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        can(regex("^(/[^/]+/[^/]+)+$", v.configuration_store_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        v.key == null || ((!strcontains(v.key, "%")) && (length(trimspace(v.key)) > 0))
      )
    ])
    error_message = "all of: must not contain any of: %; must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        (!strcontains(v.name, "%") && !strcontains(v.name, ":")) && (length(trimspace(v.name)) > 0)
      )
    ])
    error_message = "all of: must not contain any of: %:; must not be empty or only whitespace"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        v.percentage_filter_value == null || (v.percentage_filter_value >= 0 && v.percentage_filter_value <= 100)
      )
    ])
    error_message = "must be between 0 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        v.targeting_filter == null || alltrue([for item in v.targeting_filter : (item.default_rollout_percentage >= 0 && item.default_rollout_percentage <= 100)])
      )
    ])
    error_message = "must be between 0 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        v.targeting_filter == null || alltrue([for item in v.targeting_filter : (item.groups == null || alltrue([for item in item.groups : (item.rollout_percentage >= 0 && item.rollout_percentage <= 100)]))])
      )
    ])
    error_message = "must be between 0 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        v.targeting_filter == null || alltrue([for item in v.targeting_filter : (item.users == null || (alltrue([for x in item.users : length(x) > 0])))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        v.custom_filter == null || alltrue([for item in v.custom_filter : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_configuration_features : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

