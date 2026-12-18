output "subnet_id" {
  value = { for name, subnet in azurerm_subnet.example : name => subnet.id }
}

