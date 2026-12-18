variable "name" {
  description = "Globally unique Azure Key Vault name."
  type        = string

  validation {
    condition     = length(var.name) >= 3 && length(var.name) <= 24 && can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", var.name))
    error_message = "Key Vault names must be 3-24 lowercase letters, numbers, or hyphens, and cannot start/end with a hyphen."
  }
}

variable "resource_group_name" {
  description = "Resource group for the Key Vault."
  type        = string
}

variable "location" {
  description = "Azure region for the Key Vault."
  type        = string
}

variable "tags" {
  description = "Tags applied to the Key Vault."
  type        = map(string)
}
