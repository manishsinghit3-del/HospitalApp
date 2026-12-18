variable "mssql_database_name" {
  description = "The name of the SQL Database."
  type        = string
}

variable "server_id" {
  description = "The ID of the SQL Server in which to create the database."
  type        = string
}

variable "collation" {
  description = "The collation of the SQL Database."
  type        = string
  default     = "SQL_Latin1_General_CP1_CI_AS"
}

variable "license_type" {
  description = "The license type of the SQL Database."
  type        = string
  default     = "LicenseIncluded"
}

variable "max_size_gb" {
  description = "The maximum size of the SQL Database in GB."
  type        = number
  default     = 2
}

variable "sku_name" {
  description = "The SKU name of the SQL Database."
  type        = string
  default     = "S0"
}

variable "enclave_type" {
  description = "The enclave type of the SQL Database."
  type        = string
  default     = "VBS"
}

variable "tags" {
  description = "A mapping of tags to assign to the resource."
  type        = map(string)
  default     = {}
}

