output "load_balancer_id" {
  description = "Resource ID of the public Load Balancer."
  value       = azurerm_lb.load_balancer.id
}

output "backend_address_pool_id" {
  description = "Resource ID of the frontend backend address pool."
  value       = azurerm_lb_backend_address_pool.frontend.id
}
