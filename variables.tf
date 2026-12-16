variable "storage_account_local_users" {
  description = <<EOT
Map of storage_account_local_users, attributes below
Required:
    - name
    - storage_account_id
Optional:
    - home_directory
    - ssh_key_enabled
    - ssh_password_enabled
    - permission_scope (block):
        - permissions (required, block):
            - create (optional)
            - delete (optional)
            - list (optional)
            - read (optional)
            - write (optional)
        - resource_name (required)
        - service (required)
    - ssh_authorized_key (block):
        - description (optional)
        - key (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                 = string
    storage_account_id   = string
    home_directory       = optional(string)
    ssh_key_enabled      = optional(bool)
    ssh_password_enabled = optional(bool)
    permission_scope = optional(list(object({
      permissions = object({
        create = optional(bool)
        delete = optional(bool)
        list   = optional(bool)
        read   = optional(bool)
        write  = optional(bool)
      })
      resource_name = string
      service       = string
    })))
    ssh_authorized_key = optional(list(object({
      description = optional(string)
      key         = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.storage_account_local_users : (
        can(regex("^[a-z0-9]{3,64}$", v.name))
      )
    ])
    error_message = "must be between 3 and 64 characters in length, use numbers and lower-case letters only"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_account_local_users : (
        can(regex("^(/[^/]+/[^/]+)+$", v.storage_account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_account_local_users : (
        v.permission_scope == null || alltrue([for item in v.permission_scope : (contains(["blob", "file"], item.service))])
      )
    ])
    error_message = "must be one of: \"blob\", \"file\""
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_account_local_users : (
        v.permission_scope == null || alltrue([for item in v.permission_scope : (length(item.resource_name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

