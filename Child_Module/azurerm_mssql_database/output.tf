output "mssql_database_id" {
  description = "The ID of the Azure SQL Database."
  value       = azurerm_mssql_database.example.id
}