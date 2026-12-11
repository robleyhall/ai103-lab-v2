# Module 03: Agents, Tools, Multi-Agent Workflows, and Optional Hosted Agent Registry
# Demonstrates Foundry multi-project isolation for agents, optional ACR for Hosted Agents,
# and RBAC wiring for container image pulls.

data "terraform_remote_state" "foundation" {
  backend = "local"

  config = {
    path = "${path.module}/../00-foundation/terraform.tfstate"
  }
}

data "terraform_remote_state" "foundry" {
  backend = "local"

  config = {
    path = "${path.module}/../01-foundry-and-models/terraform.tfstate"
  }
}

locals {
  suffix     = data.terraform_remote_state.foundation.outputs.lab_suffix
  lab_prefix = data.terraform_remote_state.foundation.outputs.lab_prefix
  location   = data.terraform_remote_state.foundry.outputs.location

  common_tags = {
    Lab        = "ai103-lab-v2"
    Module     = "03-agents-and-tools"
    Purpose    = "Foundry agents workspace and optional hosted-agent container registry"
    CostCenter = "CertStudy"
  }
}

# Dedicated resource group for agent-supporting infrastructure (such as optional ACR).
resource "azurerm_resource_group" "agents" {
  name     = "rg-${local.lab_prefix}-03-agents-${local.suffix}"
  location = local.location
  tags     = local.common_tags
}

# Secondary Foundry project illustrating isolated agent environments within a single Foundry account.
resource "azurerm_cognitive_account_project" "agents" {
  count                = var.create_isolated_agents_project ? 1 : 0
  name                 = "ai103-agents-project"
  cognitive_account_id = data.terraform_remote_state.foundry.outputs.foundry_account_id
  location             = local.location
  display_name         = "AI-103 Agents & Workflows Project"
  description          = "Isolated Foundry project for prompt agents, multi-agent MAF workflows, and toolboxes."

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Optional Azure Container Registry for packaging custom code-based Hosted Agents (opt-in to avoid idle cost).
resource "azurerm_container_registry" "hosted_agent" {
  count               = var.enable_hosted_agent_acr ? 1 : 0
  name                = "acrai103${local.suffix}"
  resource_group_name = azurerm_resource_group.agents.name
  location            = azurerm_resource_group.agents.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.common_tags
}

# Grants the Agents Foundry project managed identity keyless AcrPull rights when Hosted Agent ACR is enabled.
resource "azurerm_role_assignment" "agents_acr_pull" {
  count                = var.enable_hosted_agent_acr && var.create_isolated_agents_project ? 1 : 0
  scope                = azurerm_container_registry.hosted_agent[0].id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_cognitive_account_project.agents[0].identity[0].principal_id

  depends_on = [
    azurerm_container_registry.hosted_agent,
    azurerm_cognitive_account_project.agents
  ]
}
