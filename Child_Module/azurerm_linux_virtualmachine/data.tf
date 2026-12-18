data "azurerm_key_vault_secret" "admin_username" {
  name         = "${var.vm}-admin-username"
  key_vault_id = var.key_vault_id
}

data "azurerm_key_vault_secret" "admin_password" {
  name         = "${var.vm}-admin-password"
  key_vault_id = var.key_vault_id
}
