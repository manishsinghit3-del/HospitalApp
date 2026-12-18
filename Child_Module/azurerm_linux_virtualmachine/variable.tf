variable "vm" {
  description = "vm for hospitalapp"
  type        = string
}

variable "rg_name" {
  description = "resource group name"
  type        = string
}


variable "rg_location" {
  description = "resource group name"
  type        = string
}

variable "vm_size" {
  description = "vm size"
  type        = string
}

variable "key_vault_id" {
  description = "Key Vault containing this VM's administrator credentials."
  type        = string
}

variable "vm_role" {
  description = "Application role for this VM."
  type        = string

  validation {
    condition     = contains(["frontend", "backend"], var.vm_role)
    error_message = "vm_role must be either frontend or backend."
  }
}

variable "frontend_repository_url" {
  description = "Git repository URL for the React frontend."
  type        = string
}

variable "frontend_repository_ref" {
  description = "Immutable Git commit reference for the React frontend."
  type        = string
}

variable "backend_repository_url" {
  description = "Git repository URL for the Python API."
  type        = string
}

variable "backend_repository_ref" {
  description = "Immutable Git commit reference for the Python API."
  type        = string
}

variable "backend_private_ip_address" {
  description = "Private IP address of the backend VM for the frontend proxy."
  type        = string
}

variable "key_vault_uri" {
  description = "Key Vault URI used by the backend managed identity."
  type        = string
}

variable "database_username_secret_name" {
  description = "Key Vault secret name containing the least-privilege app SQL username."
  type        = string
}

variable "database_password_secret_name" {
  description = "Key Vault secret name containing the app SQL password."
  type        = string
}

variable "sql_server_fqdn" {
  description = "Azure SQL Server fully qualified domain name."
  type        = string
}

variable "sql_database_name" {
  description = "Azure SQL database name."
  type        = string
}

variable "disable_password_authentication" {
  description = "disable password authentication"
  type        = bool
}

variable "nic_id" {
  description = "network interface ids"
  type        = string
}


variable "os_disk_caching" {
  description = "network interface caching"
  type        = string
}

variable "os_disk_storage_account_type" {
  description = "os disk storage account type"
  type        = string
}

variable "source_image_reference_publisher" {
  description = "source image reference publisher"
  type        = string
}

variable "source_image_reference_offer" {
  description = "source_image_reference offer"
  type        = string
}

variable "source_image_reference_sku" {
  description = "source_image_reference sku"
  type        = string
}

variable "source_image_reference_version" {
  description = "source_image_reference version"
  type        = string
}