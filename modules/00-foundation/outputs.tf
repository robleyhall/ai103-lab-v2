output "lab_suffix" {
  description = "Shared 6-character suffix propagated to downstream lab modules."
  value       = local.suffix
}

output "lab_prefix" {
  description = "Naming prefix used across lab modules."
  value       = var.lab_prefix
}

output "location" {
  description = "Primary Azure region."
  value       = azurerm_resource_group.foundation.location
}

output "resource_group_name" {
  description = "Foundation resource group name."
  value       = azurerm_resource_group.foundation.name
}

output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace resource ID."
  value       = azurerm_log_analytics_workspace.lab.id
}

output "log_analytics_workspace_name" {
  description = "Log Analytics Workspace name."
  value       = azurerm_log_analytics_workspace.lab.name
}

output "application_insights_id" {
  description = "Application Insights resource ID."
  value       = azurerm_application_insights.lab.id
}

output "application_insights_name" {
  description = "Application Insights resource name."
  value       = azurerm_application_insights.lab.name
}

output "application_insights_connection_string" {
  description = "Application Insights connection string for OpenTelemetry exporters."
  value       = azurerm_application_insights.lab.connection_string
  sensitive   = true
}

output "key_vault_id" {
  description = "Key Vault resource ID."
  value       = azurerm_key_vault.lab.id
}

output "key_vault_name" {
  description = "Key Vault name."
  value       = azurerm_key_vault.lab.name
}

output "key_vault_uri" {
  description = "Key Vault URI."
  value       = azurerm_key_vault.lab.vault_uri
}
