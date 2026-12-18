# 3a. Subnet
resource "azurerm_subnet" "example" {
  for_each             = { for i, name in var.subnet_name : name => var.address_prefixes[i] }
  name                 = each.key
  resource_group_name  = var.rg_name
  virtual_network_name = var.vnet-name
  address_prefixes     = [each.value]

  dynamic "service_endpoint" {
    for_each = lookup(var.service_endpoints, each.key, [])

    content {
      service = service_endpoint.value
    }
  }
}