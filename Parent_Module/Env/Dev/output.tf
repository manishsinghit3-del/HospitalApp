############ 1. Resource Group
output "resource_group_parent_name" {
  value = module.resource_group.resource_group_name
}

output "resource_group_parent_location" {
  value = module.resource_group.resource_group_location
}

############### 2. Azure Virtual Network

output "virtual_network_parent_name" {
  value = module.virtual_network.virtual_network_id
}

################ 3a.Subnet

output "subnet_parent_name" {
  value = module.subnet.subnet_id
}

################# 4. Public IP (Sirf Frontend ke liye)
output "frontend_publi_ip_parent" {
  value = module.public_ip.public_ip
}

output "frontend_url" {
  description = "HTTP URL for the React frontend."
  value       = "http://${module.public_ip.public_ip_address}"
}

output "load_balancer_id" {
  description = "Resource ID of the public frontend Load Balancer."
  value       = module.load_balancer.load_balancer_id
}

output "bastion_id" {
  description = "Resource ID of the Azure Bastion host."
  value       = module.bastion.bastion_id
}

output "key_vault_id" {
  description = "Resource ID of the created Key Vault."
  value       = module.key_vault.key_vault_id
}

output "backend_private_ip" {
  description = "Private IP address of the backend VM."
  value       = module.nic[var.nic_name[1]].private_ip_address
}

################ 5. NIC

output "nic_parent_ids" {
  description = "Map of NIC names to their IDs."
  value       = { for name, nic in module.nic : name => nic.nic_id }
}

################ 6. Azure Linux Virtual Machine

output "linux_virtual_machine_parent_names" {
  description = "Map of VM names to their names."
  value       = { for name, vm in module.Linux_Virtual_Machine_Parent : name => vm.linux_virtual_machine }
}

################# 7. Azure MSSQL Server

output "mssql_server_parent_name" {
  value = module.mssql_server.mssql_server_name
}

output "mssql_database_parent_id" {
  value = module.mssql_database.mssql_database_id
}
