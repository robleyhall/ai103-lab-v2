output "resource_group_name" {
  description = "Resource group hosting retrieval and grounding resources."
  value       = azurerm_resource_group.retrieval.name
}

output "storage_account_name" {
  description = "Storage account hosting sample grounding documents."
  value       = azurerm_storage_account.docs.name
}

output "storage_container_name" {
  description = "Blob container holding sample documents."
  value       = azurerm_storage_container.documents.name
}

output "search_service_name" {
  description = "Azure AI Search service name."
  value       = azurerm_search_service.rag.name
}

output "search_endpoint" {
  description = "Azure AI Search HTTPS endpoint."
  value       = "https://${azurerm_search_service.rag.name}.search.windows.net"
}

output "search_sku" {
  description = "Deployed Azure AI Search SKU."
  value       = azurerm_search_service.rag.sku
}

output "embedding_deployment_name" {
  description = "Embedding model deployment name in Microsoft Foundry."
  value       = azurerm_cognitive_deployment.embedding.name
}
