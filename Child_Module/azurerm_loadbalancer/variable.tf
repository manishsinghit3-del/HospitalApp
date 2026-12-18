variable "name" {
  description = "Name of the public Load Balancer."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Load Balancer."
  type        = string
}

variable "location" {
  description = "Azure region for the Load Balancer."
  type        = string
}

variable "public_ip_address_id" {
  description = "ID of the Standard public IP used by the Load Balancer."
  type        = string
}

variable "frontend_nic_id" {
  description = "ID of the frontend virtual machine network interface."
  type        = string
}

variable "frontend_ip_configuration_name" {
  description = "IP configuration name on the frontend network interface."
  type        = string
}

variable "tags" {
  description = "Tags applied to the Load Balancer."
  type        = map(string)
  default     = {}
}
