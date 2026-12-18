output "nic_id" {
  description = "The ID of the network interface."
  value       = azurerm_network_interface.nic.id
}

output "private_ip_address" {
  description = "The primary private IP address assigned to the network interface."
  value       = azurerm_network_interface.nic.private_ip_address
}