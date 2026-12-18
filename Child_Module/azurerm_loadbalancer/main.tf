resource "azurerm_lb" "load_balancer" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "${var.name}-frontend"
    public_ip_address_id = var.public_ip_address_id
  }
}

resource "azurerm_lb_backend_address_pool" "frontend" {
  name            = "${var.name}-backend-pool"
  loadbalancer_id = azurerm_lb.load_balancer.id
}

resource "azurerm_lb_probe" "http" {
  name                = "${var.name}-http-probe"
  loadbalancer_id     = azurerm_lb.load_balancer.id
  protocol            = "Http"
  port                = 80
  request_path        = "/"
  interval_in_seconds = 5
  number_of_probes    = 2
}

resource "azurerm_lb_rule" "http" {
  name                           = "${var.name}-http-rule"
  loadbalancer_id                = azurerm_lb.load_balancer.id
  frontend_ip_configuration_name = "${var.name}-frontend"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.frontend.id]
  probe_id                       = azurerm_lb_probe.http.id
}

resource "azurerm_network_interface_backend_address_pool_association" "frontend" {
  network_interface_id    = var.frontend_nic_id
  ip_configuration_name   = var.frontend_ip_configuration_name
  backend_address_pool_id = azurerm_lb_backend_address_pool.frontend.id
}
