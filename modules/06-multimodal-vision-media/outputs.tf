output "resource_group_name" {
  description = "Resource group for Module 06 vision resources."
  value       = azurerm_resource_group.vision.name
}

output "media_storage_account_name" {
  description = "Storage account for visual inputs and generated media."
  value       = azurerm_storage_account.media.name
}

output "media_container_name" {
  description = "Private blob container for vision media."
  value       = azurerm_storage_container.images.name
}

output "multimodal_deployment_name" {
  description = "Multimodal model deployment used for visual understanding (from Module 01)."
  value       = data.terraform_remote_state.foundry.outputs.primary_deployment_name
}

output "vision_account_name" {
  description = "Dedicated Azure AI Vision (ComputerVision) account name."
  value       = azurerm_cognitive_account.vision.name
}

output "vision_endpoint" {
  description = "Dedicated Azure AI Vision (ComputerVision) endpoint."
  value       = azurerm_cognitive_account.vision.endpoint
}

output "image_generation_deployment_name" {
  description = "Image generation deployment name (empty unless enable_image_generation = true)."
  value       = var.enable_image_generation ? azurerm_cognitive_deployment.image_gen[0].name : ""
}
