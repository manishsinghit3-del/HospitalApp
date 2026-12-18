data "azurerm_key_vault_secret" "administrator_login" {
  name         = "mssql-admin-username"
  key_vault_id = var.key_vault_id
}

data "azurerm_key_vault_secret" "administrator_login_password" {
  name         = "mssql-admin-password"
  key_vault_id = var.key_vault_id
}
