############ 1. Resource Group
variable "key_vault_name" {
  description = "Name of the existing Key Vault containing application credentials"
  type        = string
}

variable "key_vault_resource_group_name" {
  description = "Resource group containing the Key Vault"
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

variable "tags" {
  description = "resource group tags"
  type        = map(string)
}

############### Azure Virtual Network

variable "vnet-name" {
  description = "Virtual network name"
  type        = string
}

variable "address_space" {
  description = "address space"
  type        = list(string)
}

# 3a. Subnet

variable "subnet_name" {
  description = "subnet name"
  type        = list(string)
}

variable "address_prefixes" {
  description = "address_prefixes"
  type        = list(string)
}

variable "bastion_name" {
  description = "Name of the Azure Bastion host."
  type        = string
}

variable "bastion_public_ip_name" {
  description = "Name of the Azure Bastion public IP."
  type        = string
}

variable "bastion_sku" {
  description = "SKU used by Azure Bastion."
  type        = string
  default     = "Basic"
}

variable "load_balancer_name" {
  description = "Name of the public frontend Load Balancer."
  type        = string
}

# 4. Public IP (Sirf Frontend ke liye)

variable "public_ip_name" {
  description = "public ip for frontend "
  type        = list(string)
}

variable "allocation_method" {
  description = "allocation method"
  type        = string
}

variable "sku" {
  description = "stock keeping unit"
  type        = string
}

########################  NIC 

variable "nic_name" {
  description = "nic name"
  type        = list(string)
}

variable "ip_configuration_name" {
  description = "ipconfiguration name"
  type        = list(string)
}

variable "private_ip_address_allocation" {
  description = "private_ip_address_allocation"
  type        = list(string)
}

################# 6. Azure Linux Virtual Machine

variable "vm" {
  description = "frontend vm for hospitalapp"
  type        = list(string)
}

variable "vm_roles" {
  description = "Application role for each VM name."
  type        = map(string)

  validation {
    condition     = length(var.vm_roles) == 2 && contains(values(var.vm_roles), "frontend") && contains(values(var.vm_roles), "backend") && alltrue([for role in values(var.vm_roles) : contains(["frontend", "backend"], role)])
    error_message = "vm_roles must map one VM to frontend and one VM to backend."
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

variable "backend_database_username_secret_name" {
  description = "Key Vault secret name for the least-privilege app SQL username."
  type        = string
}

variable "backend_database_password_secret_name" {
  description = "Key Vault secret name for the app SQL password."
  type        = string
}


variable "vm_size" {
  description = "vm size"
  type        = string
}

variable "disable_password_authentication" {
  description = "disable password authentication"
  type        = bool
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

################# 7. Azure MSSQL Server


variable "mssql_server_name" {
  description = "mssql server name"
  type        = string
}

variable "mssql_server_version" {
  description = "SQL Server version"
  type        = string
}


variable "minimum_tls_version" {
  description = "Minimum TLS version for SQL Server connections"
  type        = string
}

variable "azuread_object_id" {
  description = "Object ID of the Microsoft Entra administrator"
  type        = string
}



################# 7. Azure MSSQL Server Database

variable "mssql_database_name" {
  description = "The name of the SQL Database."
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


