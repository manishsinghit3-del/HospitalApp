variable "rg_name" {
  description = "resource group name"
  type        = string
}

variable "rg_location" {
  description = "resource group location"
  type        = string
}

variable "tags" {
  description = "resource group tags"
  type        = map(string)
}