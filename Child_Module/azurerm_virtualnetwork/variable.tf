############### Azure Virtual Network

variable "vnet-name" {
  description = "Virtual network name"
  type        = string
}

variable "address_space" {
  description = "address space"
  type        = list(string)
}

variable "rg_name" {
  description = "resource name"
  type        = string
}

variable "rg_location" {
  description = "rg_location"
  type        = string
}

