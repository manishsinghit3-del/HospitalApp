############### Azure Virtual Network

resource "azurerm_virtual_network" "example-1" {
  name                = var.vnet-name
  resource_group_name = var.rg_name
  location            = var.rg_location
  address_space       = var.address_space
}