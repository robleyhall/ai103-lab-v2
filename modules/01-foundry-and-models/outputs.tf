output "resource_group_name" {
  description = "Resource group hosting Microsoft Foundry."
  value       = azurerm_resource_group.foundry.name
}

output "location" {
  description = "Azure region of the Foundry account."
  value       = azurerm_cognitive_account.foundry.location
}

output "foundry_account_id" {
  description = "Microsoft Foundry CognitiveServices account resource ID."
  value       = azurerm_cognitive_account.foundry.id
}

output "foundry_account_name" {
  description = "Microsoft Foundry resource name."
  value       = azurerm_cognitive_account.foundry.name
}

output "foundry_endpoint" {
  description = "Base Foundry services endpoint (https://<subdomain>.services.ai.azure.com/)."
  value       = "https://${azurerm_cognitive_account.foundry.custom_subdomain_name}.services.ai.azure.com/"
}

output "openai_v1_endpoint" {
  description = "OpenAI v1 compatible endpoint for OpenAI SDK (Responses and Chat Completions)."
  value       = "https://${azurerm_cognitive_account.foundry.custom_subdomain_name}.services.ai.azure.com/openai/v1"
}

output "foundry_project_name" {
  description = "Default Foundry project name."
  value       = azurerm_cognitive_account_project.default.name
}

output "foundry_project_id" {
  description = "Default Foundry project resource ID."
  value       = azurerm_cognitive_account_project.default.id
}

output "foundry_project_endpoint" {
  description = "Foundry project endpoint for AIProjectClient and Microsoft Agent Framework."
  value       = "https://${azurerm_cognitive_account.foundry.custom_subdomain_name}.services.ai.azure.com/api/projects/${azurerm_cognitive_account_project.default.name}"
}

output "primary_deployment_name" {
  description = "Name of the primary deployed model."
  value       = azurerm_cognitive_deployment.primary.name
}

output "model_router_enabled" {
  description = "Whether the model-router deployment was created."
  value       = var.enable_model_router
}

output "model_router_deployment_name" {
  description = "Model router deployment name (empty unless enable_model_router = true)."
  value       = var.enable_model_router ? azurerm_cognitive_deployment.model_router[0].name : ""
}
