variable "name" {
  description = "Name of the Azure Bastion host."
  type        = string
}

variable "public_ip_name" {
  description = "Name of the public IP used by Azure Bastion."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Bastion host."
  type        = string
}

variable "location" {
  description = "Azure region for the Bastion host."
  type        = string
}

variable "subnet_id" {
  description = "ID of the dedicated AzureBastionSubnet."
  type        = string
}

variable "sku" {
  description = "Azure Bastion SKU."
  type        = string
  default     = "Basic"
}

variable "tags" {
  description = "Tags applied to Bastion resources."
  type        = map(string)
  default     = {}
}
