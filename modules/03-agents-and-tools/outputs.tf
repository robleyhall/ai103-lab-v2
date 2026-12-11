output "resource_group_name" {
  description = "Resource group for Module 03 agent resources."
  value       = azurerm_resource_group.agents.name
}

output "agents_project_name" {
  description = "Name of the isolated agents Foundry project (falls back to default project if disabled)."
  value       = var.create_isolated_agents_project ? azurerm_cognitive_account_project.agents[0].name : data.terraform_remote_state.foundry.outputs.foundry_project_name
}

output "agents_project_endpoint" {
  description = "Foundry project endpoint for agent SDK and Microsoft Agent Framework scripts."
  value       = var.create_isolated_agents_project ? "${data.terraform_remote_state.foundry.outputs.foundry_endpoint}api/projects/${azurerm_cognitive_account_project.agents[0].name}" : data.terraform_remote_state.foundry.outputs.foundry_project_endpoint
}

output "acr_login_server" {
  description = "Azure Container Registry login server (empty unless enable_hosted_agent_acr = true)."
  value       = var.enable_hosted_agent_acr ? azurerm_container_registry.hosted_agent[0].login_server : ""
}
