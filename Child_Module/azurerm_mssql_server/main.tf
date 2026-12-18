resource "azurerm_mssql_server" "example" {
  name                         = var.mssql_server_name
  resource_group_name          = var.rg_name
  location                     = var.rg_location
  version                      = var.mssql_server_version
  administrator_login          = data.azurerm_key_vault_secret.administrator_login.value
  administrator_login_password = data.azurerm_key_vault_secret.administrator_login_password.value
  minimum_tls_version          = var.minimum_tls_version

  azuread_administrator {
    login_username = "AzureAD Admin"
    object_id      = var.azuread_object_id
  }

  tags = var.tags
}