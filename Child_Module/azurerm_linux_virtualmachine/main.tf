locals {
  custom_data = var.vm_role == "frontend" ? templatefile("${path.module}/frontend-cloud-init.sh.tftpl", {
    frontend_repository_url = var.frontend_repository_url
    frontend_repository_ref = var.frontend_repository_ref
    nginx_config = templatefile("${path.module}/frontend-nginx.conf.tftpl", {
      backend_private_ip_address = var.backend_private_ip_address
    })
    }) : templatefile("${path.module}/backend-cloud-init.sh.tftpl", {
    backend_repository_url        = var.backend_repository_url
    backend_repository_ref        = var.backend_repository_ref
    key_vault_uri                 = var.key_vault_uri
    database_username_secret_name = var.database_username_secret_name
    database_password_secret_name = var.database_password_secret_name
    sql_server_fqdn               = var.sql_server_fqdn
    sql_database_name             = var.sql_database_name
  })
}

resource "azurerm_linux_virtual_machine" "example" {
  name                = var.vm
  resource_group_name = var.rg_name
  location            = var.rg_location
  size                = var.vm_size

  admin_username = data.azurerm_key_vault_secret.admin_username.value
  admin_password = data.azurerm_key_vault_secret.admin_password.value

  disable_password_authentication = var.disable_password_authentication
  custom_data                     = base64encode(local.custom_data)

  network_interface_ids = [var.nic_id]

  dynamic "identity" {
    for_each = var.vm_role == "backend" ? [1] : []

    content {
      type = "SystemAssigned"
    }
  }

  os_disk {
    caching              = var.os_disk_caching
    storage_account_type = var.os_disk_storage_account_type
  }

  source_image_reference {
    publisher = var.source_image_reference_publisher
    offer     = var.source_image_reference_offer
    sku       = var.source_image_reference_sku
    version   = var.source_image_reference_version
  }
}