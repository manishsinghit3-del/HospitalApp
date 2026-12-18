#########################  5. NIC 

variable "nic_name" {
  description = "nic name"
  type        = string
}

variable "rg_location" {
  description = "resource group location"
  type        = string
}

variable "rg_name" {
  description = "resource group name"
  type        = string
}

variable "ip_configuration_name" {
  description = "ipconfiguration name"
  type        = string
}

variable "subnet_id" {
  description = "subnet_id"
  type        = string
}

variable "private_ip_address_allocation" {
  description = "private_ip_address_allocation"
  type        = string
}

variable "public_ip_address_id" {
  description = "public_ip_address_id"
  type        = string
  default     = null
}

variable "network_security_group_id" {
  description = "Network security group associated with this network interface."
  type        = string
  default     = null
}

variable "associate_network_security_group" {
  description = "Whether to associate a network security group with this network interface."
  type        = bool
  default     = false
}
