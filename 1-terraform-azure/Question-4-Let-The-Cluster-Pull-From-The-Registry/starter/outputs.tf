output "acr_login_server" {
  description = "The registry's address, used in image names"
  value       = azurerm_container_registry.acr.login_server
}
