variable "mssql_server_name" {
  description = "mssql server name"
  type        = string
}

variable "rg_name" {
  description = "resource group name"
  type        = string
}

variable "rg_location" {
  description = "resource group location"
  type        = string
}

variable "mssql_server_version" {
  description = "version"
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault containing the SQL administrator credentials."
  type        = string
}

variable "azuread_object_id" {
  description = "azuread_object_id"
  type        = string
}

variable "minimum_tls_version" {
  description = "minimum_tls_version"
  type        = string
}

variable "tags" {
  description = "tags"
  type        = map(string)
}
