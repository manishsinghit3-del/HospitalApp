variable "public_ip_name" {
  description = "public ip for frontend "
  type        = list(string)
}

variable "rg_name" {
  description = "resource group name"
  type        = string
}

variable "rg_location" {
  description = "resource group location"
  type        = string
}

variable "allocation_method" {
  description = "allocation method"
  type        = string
}

variable "sku" {
  description = "stock keeping unit"
  type        = string
}