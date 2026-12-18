# 4. Public IP (Sirf Frontend ke liye)
resource "azurerm_public_ip" "pip" {
  name                = var.public_ip_name[0]
  location            = var.rg_location
  resource_group_name = var.rg_name
  allocation_method   = var.allocation_method
  sku                 = var.sku
}