output "linux_virtual_machine" {
  description = "The name of the Linux virtual machine."
  value       = azurerm_linux_virtual_machine.example.name
}

output "principal_id" {
  description = "System-assigned managed identity principal ID, if enabled."
  value       = try(azurerm_linux_virtual_machine.example.identity[0].principal_id, null)
}