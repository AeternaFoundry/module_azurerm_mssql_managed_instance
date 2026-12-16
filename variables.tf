variable "mssql_managed_instances" {
  description = <<EOT
Map of mssql_managed_instances, attributes below
Required:
    - license_type
    - location
    - name
    - resource_group_name
    - sku_name
    - storage_size_in_gb
    - subnet_id
    - vcores
Optional:
    - administrator_login
    - administrator_login_password
    - administrator_login_password_key_vault_id (with administrator_login_password_key_vault_secret_name, reads administrator_login_password from Key Vault instead)
    - administrator_login_password_key_vault_secret_name (with administrator_login_password_key_vault_id, reads administrator_login_password from Key Vault instead)
    - collation
    - database_format
    - dns_zone_partner_id
    - general_purpose_v2_enabled
    - hybrid_secondary_usage
    - maintenance_configuration_name
    - minimum_tls_version
    - proxy_override
    - public_data_endpoint_enabled
    - service_principal_type
    - storage_account_type
    - storage_iops
    - tags
    - timezone_id
    - zone_redundant_enabled
    - azure_active_directory_administrator (block):
        - azuread_authentication_only_enabled (optional)
        - login_username (required)
        - object_id (required)
        - principal_type (required)
        - tenant_id (optional)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    license_type                                       = string
    location                                           = string
    name                                               = string
    resource_group_name                                = string
    sku_name                                           = string
    storage_size_in_gb                                 = number
    subnet_id                                          = string
    vcores                                             = number
    administrator_login                                = optional(string)
    administrator_login_password                       = optional(string)
    administrator_login_password_key_vault_id          = optional(string)
    administrator_login_password_key_vault_secret_name = optional(string)
    collation                                          = optional(string)
    database_format                                    = optional(string)
    dns_zone_partner_id                                = optional(string)
    general_purpose_v2_enabled                         = optional(bool)
    hybrid_secondary_usage                             = optional(string)
    maintenance_configuration_name                     = optional(string)
    minimum_tls_version                                = optional(string)
    proxy_override                                     = optional(string)
    public_data_endpoint_enabled                       = optional(bool)
    service_principal_type                             = optional(string)
    storage_account_type                               = optional(string)
    storage_iops                                       = optional(number)
    tags                                               = optional(map(string))
    timezone_id                                        = optional(string)
    zone_redundant_enabled                             = optional(bool)
    azure_active_directory_administrator = optional(object({
      azuread_authentication_only_enabled = optional(bool)
      login_username                      = string
      object_id                           = string
      principal_type                      = string
      tenant_id                           = optional(string)
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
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
      for k, v in var.mssql_managed_instances : (
        (v.administrator_login_password_key_vault_id == null) == (v.administrator_login_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both administrator_login_password_key_vault_id and administrator_login_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        contains(["BC_Gen4", "BC_Gen5", "BC_Gen8IH", "BC_Gen8IM", "GP_Gen4", "GP_Gen5", "GP_Gen8IH", "GP_Gen8IM"], v.sku_name)
      )
    ])
    error_message = "must be one of: \"BC_Gen4\", \"BC_Gen5\", \"BC_Gen8IH\", \"BC_Gen8IM\", \"GP_Gen4\", \"GP_Gen5\", \"GP_Gen8IH\", \"GP_Gen8IM\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        contains([for v in ["LicenseIncluded", "BasePrice"] : lower(v)], lower(v.license_type))
      )
    ])
    error_message = "must be one of: \"LicenseIncluded\", \"BasePrice\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.storage_size_in_gb >= 32 && v.storage_size_in_gb <= 32768
      )
    ])
    error_message = "must be between 32 and 32768"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        can(regex("^(/[^/]+/[^/]+)+$", v.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        contains([4, 6, 8, 10, 12, 16, 20, 24, 32, 40, 48, 56, 64, 80, 96, 128], v.vcores)
      )
    ])
    error_message = "must be one of: 4, 6, 8, 10, 12, 16, 20, 24, 32, 40, 48, 56, 64, 80, 96, 128"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.administrator_login == null || (length(v.administrator_login) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.administrator_login_password == null || (length(v.administrator_login_password) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.azure_active_directory_administrator == null || (length(v.azure_active_directory_administrator.login_username) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.azure_active_directory_administrator == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.azure_active_directory_administrator.object_id)))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.azure_active_directory_administrator == null || (contains(["Application", "Group", "User"], v.azure_active_directory_administrator.principal_type))
      )
    ])
    error_message = "must be one of: \"Application\", \"Group\", \"User\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.azure_active_directory_administrator == null || (v.azure_active_directory_administrator.tenant_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.azure_active_directory_administrator.tenant_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.collation == null || (length(v.collation) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.database_format == null || (contains(["AlwaysUpToDate", "SQLServer2022"], v.database_format))
      )
    ])
    error_message = "must be one of: \"AlwaysUpToDate\", \"SQLServer2022\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.hybrid_secondary_usage == null || (contains(["Active", "Passive"], v.hybrid_secondary_usage))
      )
    ])
    error_message = "must be one of: \"Active\", \"Passive\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned", "SystemAssigned, UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\", \"SystemAssigned, UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.maintenance_configuration_name == null || ((contains(["SQL_Default"], v.maintenance_configuration_name)) || (can(regex("^SQL_[A-Za-z0-9]+_MI_\\d+$", v.maintenance_configuration_name))))
      )
    ])
    error_message = "any of: must be one of: \"SQL_Default\"; expected a name in the format `SQL_{Location}_MI_{Number}` or `SQL_Default`"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.minimum_tls_version == null || (contains(["1.2"], v.minimum_tls_version))
      )
    ])
    error_message = "must be one of: \"1.2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.proxy_override == null || (contains(["Redirect", "Proxy"], v.proxy_override))
      )
    ])
    error_message = "must be one of: \"Redirect\", \"Proxy\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.service_principal_type == null || (contains(["SystemAssigned"], v.service_principal_type))
      )
    ])
    error_message = "must be one of: \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.storage_account_type == null || (contains(["GRS", "LRS", "ZRS", "GZRS"], v.storage_account_type))
      )
    ])
    error_message = "must be one of: \"GRS\", \"LRS\", \"ZRS\", \"GZRS\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.storage_iops == null || (v.storage_iops >= 300 && v.storage_iops <= 80000)
      )
    ])
    error_message = "must be between 300 and 80000"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.timezone_id == null || (length(v.timezone_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_managed_instances : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

