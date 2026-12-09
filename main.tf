data "azurerm_key_vault_secret" "administrator_login_password" {
  for_each     = { for k, v in var.mssql_managed_instances : k => v if v.administrator_login_password_key_vault_id != null && v.administrator_login_password_key_vault_secret_name != null }
  name         = each.value.administrator_login_password_key_vault_secret_name
  key_vault_id = each.value.administrator_login_password_key_vault_id
}
resource "azurerm_mssql_managed_instance" "mssql_managed_instances" {
  for_each = var.mssql_managed_instances

  license_type                   = each.value.license_type
  location                       = each.value.location
  name                           = each.value.name
  resource_group_name            = each.value.resource_group_name
  sku_name                       = each.value.sku_name
  storage_size_in_gb             = each.value.storage_size_in_gb
  subnet_id                      = each.value.subnet_id
  vcores                         = each.value.vcores
  tags                           = each.value.tags
  storage_iops                   = each.value.storage_iops
  storage_account_type           = each.value.storage_account_type
  service_principal_type         = each.value.service_principal_type
  public_data_endpoint_enabled   = each.value.public_data_endpoint_enabled
  proxy_override                 = each.value.proxy_override
  minimum_tls_version            = each.value.minimum_tls_version
  dns_zone_partner_id            = each.value.dns_zone_partner_id
  hybrid_secondary_usage         = each.value.hybrid_secondary_usage
  general_purpose_v2_enabled     = each.value.general_purpose_v2_enabled
  timezone_id                    = each.value.timezone_id
  database_format                = each.value.database_format
  collation                      = each.value.collation
  administrator_login_password   = each.value.administrator_login_password != null ? each.value.administrator_login_password : try(data.azurerm_key_vault_secret.administrator_login_password[each.key].value, null)
  administrator_login            = each.value.administrator_login
  maintenance_configuration_name = each.value.maintenance_configuration_name
  zone_redundant_enabled         = each.value.zone_redundant_enabled

  dynamic "azure_active_directory_administrator" {
    for_each = each.value.azure_active_directory_administrator != null ? [each.value.azure_active_directory_administrator] : []
    content {
      azuread_authentication_only_enabled = azure_active_directory_administrator.value.azuread_authentication_only_enabled
      login_username                      = azure_active_directory_administrator.value.login_username
      object_id                           = azure_active_directory_administrator.value.object_id
      principal_type                      = azure_active_directory_administrator.value.principal_type
      tenant_id                           = azure_active_directory_administrator.value.tenant_id
    }
  }

  dynamic "identity" {
    for_each = each.value.identity != null ? [each.value.identity] : []
    content {
      identity_ids = identity.value.identity_ids
      type         = identity.value.type
    }
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

