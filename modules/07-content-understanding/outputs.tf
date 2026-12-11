output "resource_group_name" {
  description = "Resource group for Module 07 extraction resources."
  value       = azurerm_resource_group.extraction.name
}

output "storage_account_name" {
  description = "Storage account holding raw inputs and extracted Markdown/JSON."
  value       = azurerm_storage_account.extraction.name
}

output "raw_container_name" {
  description = "Container holding raw source documents."
  value       = azurerm_storage_container.raw_inputs.name
}

output "extracted_container_name" {
  description = "Container for extracted Markdown and structured JSON outputs."
  value       = azurerm_storage_container.extracted_outputs.name
}

output "content_understanding_endpoint" {
  description = "AIServices endpoint used for Azure Content Understanding REST/SDK calls."
  value       = var.use_dedicated_cu_account ? "https://${azurerm_cognitive_account.content_understanding[0].custom_subdomain_name}.services.ai.azure.com/" : data.terraform_remote_state.foundry.outputs.foundry_endpoint
}
