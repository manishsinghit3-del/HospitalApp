############ 1. Resource Group
module "resource_group" {
  source      = "../../../Child_Module/azurerm_resourcegroup"
  rg_name     = var.rg_name
  rg_location = var.rg_location
  tags        = var.tags
}

module "key_vault" {
  source              = "../../../Child_Module/azurerm_key_vault"
  depends_on          = [module.resource_group]
  name                = var.key_vault_name
  resource_group_name = var.key_vault_resource_group_name
  location            = module.resource_group.resource_group_location
  tags                = var.tags
}

############### 2. Azure Virtual Network

module "virtual_network" {
  source        = "../../../Child_Module/azurerm_virtualnetwork"
  depends_on    = [module.resource_group]
  vnet-name     = var.vnet-name
  rg_name       = module.resource_group.resource_group_name
  rg_location   = module.resource_group.resource_group_location
  address_space = var.address_space
}

################ 3a. Subnet
module "subnet" {
  source           = "../../../Child_Module/azurerm_subnet"
  depends_on       = [module.virtual_network]
  subnet_name      = var.subnet_name
  rg_name          = module.resource_group.resource_group_name
  vnet-name        = module.virtual_network.virtual_network_name
  address_prefixes = var.address_prefixes
  service_endpoints = {
    (var.subnet_name[1]) = ["Microsoft.Sql"]
  }
}

module "bastion" {
  source              = "../../../Child_Module/azurerm_bastion"
  name                = var.bastion_name
  public_ip_name      = var.bastion_public_ip_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
  subnet_id           = module.subnet.subnet_id["AzureBastionSubnet"]
  sku                 = var.bastion_sku
  tags                = var.tags
}

resource "azurerm_network_security_group" "frontend" {
  name                = "nsg-dev-hospitalapp-frontend"
  location            = module.resource_group.resource_group_location
  resource_group_name = module.resource_group.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "AllowHttpFromAzureLoadBalancer"
    priority                   = 101
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowSshFromBastion"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.address_prefixes[index(var.subnet_name, "AzureBastionSubnet")]
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHttpFromInternet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "backend" {
  name                = "nsg-dev-hospitalapp-backend"
  location            = module.resource_group.resource_group_location
  resource_group_name = module.resource_group.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "AllowApiFromFrontendSubnet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8000"
    source_address_prefix      = var.address_prefixes[0]
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowSshFromBastion"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.address_prefixes[index(var.subnet_name, "AzureBastionSubnet")]
    destination_address_prefix = "*"
  }
}

################ 4. Public IP ( Frontend, Backend ke liye ke liye)
module "public_ip" {
  source            = "../../../Child_Module/azurerm_public_ip"
  public_ip_name    = var.public_ip_name
  rg_location       = module.resource_group.resource_group_location
  rg_name           = module.resource_group.resource_group_name
  allocation_method = var.allocation_method
  sku               = var.sku
}

########################  5. NIC 
module "nic" {
  for_each = { for i, name in var.nic_name : name => i }

  source                           = "../../../Child_Module/azurerm_nic"
  depends_on                       = [module.subnet]
  nic_name                         = each.key
  rg_location                      = module.resource_group.resource_group_location
  rg_name                          = module.resource_group.resource_group_name
  ip_configuration_name            = var.ip_configuration_name[each.value]
  subnet_id                        = module.subnet.subnet_id[var.subnet_name[each.value]]
  private_ip_address_allocation    = var.private_ip_address_allocation[each.value]
  public_ip_address_id             = null
  associate_network_security_group = true
  network_security_group_id        = var.vm_roles[var.vm[each.value]] == "frontend" ? azurerm_network_security_group.frontend.id : azurerm_network_security_group.backend.id
}

module "load_balancer" {
  source                         = "../../../Child_Module/azurerm_loadbalancer"
  name                           = var.load_balancer_name
  resource_group_name            = module.resource_group.resource_group_name
  location                       = module.resource_group.resource_group_location
  public_ip_address_id           = module.public_ip.public_ip
  frontend_nic_id                = module.nic[var.nic_name[0]].nic_id
  frontend_ip_configuration_name = var.ip_configuration_name[0]
  tags                           = var.tags
}

################# 6. Azure Linux Virtual Machine

module "Linux_Virtual_Machine_Parent" {
  for_each = { for i, vm_name in var.vm : vm_name => i }

  source                           = "../../../Child_Module/azurerm_linux_virtualmachine"
  depends_on                       = [module.nic, module.key_vault, module.mssql_database, azurerm_mssql_virtual_network_rule.backend_subnet]
  vm                               = each.key
  vm_role                          = var.vm_roles[each.key]
  rg_name                          = module.resource_group.resource_group_name
  rg_location                      = module.resource_group.resource_group_location
  vm_size                          = var.vm_size
  key_vault_id                     = module.key_vault.key_vault_id
  key_vault_uri                    = module.key_vault.key_vault_uri
  frontend_repository_url          = var.frontend_repository_url
  frontend_repository_ref          = var.frontend_repository_ref
  backend_repository_url           = var.backend_repository_url
  backend_repository_ref           = var.backend_repository_ref
  backend_private_ip_address       = module.nic[var.nic_name[1]].private_ip_address
  database_username_secret_name    = var.backend_database_username_secret_name
  database_password_secret_name    = var.backend_database_password_secret_name
  sql_server_fqdn                  = "${var.mssql_server_name}.database.windows.net"
  sql_database_name                = var.mssql_database_name
  disable_password_authentication  = var.disable_password_authentication
  nic_id                           = module.nic[var.nic_name[each.value]].nic_id
  os_disk_caching                  = var.os_disk_caching
  os_disk_storage_account_type     = var.os_disk_storage_account_type
  source_image_reference_publisher = var.source_image_reference_publisher
  source_image_reference_offer     = var.source_image_reference_offer
  source_image_reference_sku       = var.source_image_reference_sku
  source_image_reference_version   = var.source_image_reference_version
}

################# 7. Azure MSSQL Server

module "mssql_server" {
  source               = "../../../Child_Module/azurerm_mssql_server"
  depends_on           = [module.resource_group, module.key_vault]
  mssql_server_name    = var.mssql_server_name
  rg_name              = module.resource_group.resource_group_name
  rg_location          = module.resource_group.resource_group_location
  mssql_server_version = var.mssql_server_version
  key_vault_id         = module.key_vault.key_vault_id
  minimum_tls_version  = var.minimum_tls_version
  azuread_object_id    = var.azuread_object_id
  tags                 = var.tags
}


################# 7. Azure MSSQL Server Database

module "mssql_database" {
  source              = "../../../Child_Module/azurerm_mssql_database"
  depends_on          = [module.mssql_server]
  mssql_database_name = var.mssql_database_name
  server_id           = module.mssql_server.mssql_server_id
  collation           = var.collation
  license_type        = var.license_type
  max_size_gb         = var.max_size_gb
  sku_name            = var.sku_name
  enclave_type        = var.enclave_type
  tags                = var.tags
}

locals {
  backend_vm_name = [for name, role in var.vm_roles : name if role == "backend"][0]
}

resource "azurerm_role_assignment" "backend_database_secrets" {
  for_each = toset([
    var.backend_database_username_secret_name,
    var.backend_database_password_secret_name,
  ])

  scope                = "${module.key_vault.key_vault_id}/secrets/${each.value}"
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.Linux_Virtual_Machine_Parent[local.backend_vm_name].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_mssql_virtual_network_rule" "backend_subnet" {
  name      = "hospitalapp-backend-subnet"
  server_id = module.mssql_server.mssql_server_id
  subnet_id = module.subnet.subnet_id[var.subnet_name[1]]
}
