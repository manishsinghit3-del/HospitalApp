variable "subnet_name" {
  description = "subnet name"
  type        = list(string)

  validation {
    condition     = length(var.subnet_name) > 0
    error_message = "At least one subnet name must be provided."
  }
}

variable "rg_name" {
  description = "resource name"
  type        = string
}

variable "vnet-name" {
  description = "virtual_network_name"
  type        = string
}

variable "address_prefixes" {
  description = "address_prefixes"
  type        = list(string)

  validation {
    condition     = length(var.address_prefixes) == length(var.subnet_name)
    error_message = "subnet_name and address_prefixes must contain the same number of entries."
  }
}

variable "service_endpoints" {
  description = "Map of subnet names to Azure service endpoints."
  type        = map(list(string))
  default     = {}
}