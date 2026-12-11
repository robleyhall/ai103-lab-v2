# Module 01: Microsoft Foundry Resource, Project, and Model Deployments
# Provisions the AIServices-kind Foundry account with project management enabled,
# a default Foundry project, RBAC for keyless Entra ID access, and pay-per-token deployments.

data "azurerm_client_config" "current" {}

data "terraform_remote_state" "foundation" {
  backend = "local"

  config = {
    path = "${path.module}/../00-foundation/terraform.tfstate"
  }
}

locals {
  suffix     = data.terraform_remote_state.foundation.outputs.lab_suffix
  lab_prefix = data.terraform_remote_state.foundation.outputs.lab_prefix
  location   = var.location != "" ? var.location : data.terraform_remote_state.foundation.outputs.location

  foundry_subdomain = "${var.lab_prefix_override != "" ? var.lab_prefix_override : local.lab_prefix}-01-foundry-${local.suffix}"

  common_tags = {
    Lab        = "ai103-lab-v2"
    Module     = "01-foundry-and-models"
    Purpose    = "Microsoft Foundry account, project, and model deployments"
    CostCenter = "CertStudy"
  }
}

variable "lab_prefix_override" {
  description = "Optional naming prefix override; defaults to Module 00 output."
  type        = string
  default     = ""
}

# Dedicated resource group for Foundry control-plane resources.
resource "azurerm_resource_group" "foundry" {
  name     = "rg-${local.lab_prefix}-01-foundry-${local.suffix}"
  location = local.location
  tags     = local.common_tags
}

# Microsoft Foundry resource (AIServices kind with project_management_enabled = true).
# Exposes both the OpenAI v1 endpoint (/openai/v1) and Foundry project endpoint (/api/projects/<name>).
resource "azurerm_cognitive_account" "foundry" {
  name                       = local.foundry_subdomain
  location                   = azurerm_resource_group.foundry.location
  resource_group_name        = azurerm_resource_group.foundry.name
  kind                       = "AIServices"
  sku_name                   = "S0"
  custom_subdomain_name      = local.foundry_subdomain
  project_management_enabled = true
  local_auth_enabled         = var.local_auth_enabled
  public_network_access_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Default Microsoft Foundry project (isolated workspace for agents, evaluations, knowledge, and tools).
resource "azurerm_cognitive_account_project" "default" {
  name                 = "ai103-default-project"
  cognitive_account_id = azurerm_cognitive_account.foundry.id
  location             = azurerm_resource_group.foundry.location
  display_name         = "AI-103 Study Lab Project"
  description          = "Primary Foundry project for AI-103 apps, RAG, agents, and evaluations."

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags

  depends_on = [azurerm_cognitive_account.foundry]
}

# Grants the deploying student data-plane inference and agent operations via Entra ID (keyless auth).
# Note: Microsoft renamed "Azure AI User" to "Foundry User"; "Cognitive Services OpenAI User" remains valid for OpenAI APIs.
resource "azurerm_role_assignment" "foundry_ai_user" {
  scope                = azurerm_cognitive_account.foundry.id
  role_definition_name = "Azure AI User"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.foundry]
}

resource "azurerm_role_assignment" "foundry_openai_user" {
  scope                = azurerm_cognitive_account.foundry.id
  role_definition_name = "Cognitive Services OpenAI User"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.foundry]
}

# Primary serverless pay-per-token chat and multimodal model deployment.
resource "azurerm_cognitive_deployment" "primary" {
  name                   = var.primary_model_name
  cognitive_account_id   = azurerm_cognitive_account.foundry.id
  version_upgrade_option = "OnceCurrentVersionExpired"

  model {
    format  = var.primary_model_format
    name    = var.primary_model_name
    version = var.primary_model_version
  }

  sku {
    name     = var.primary_deployment_sku
    capacity = var.primary_deployment_capacity
  }

  depends_on = [azurerm_cognitive_account_project.default]
}

# Optional Microsoft Foundry Model Router deployment for automatic cost/capability routing.
resource "azurerm_cognitive_deployment" "model_router" {
  count                  = var.enable_model_router ? 1 : 0
  name                   = "model-router"
  cognitive_account_id   = azurerm_cognitive_account.foundry.id
  version_upgrade_option = "OnceNewDefaultVersionAvailable"

  model {
    format  = "OpenAI"
    name    = "model-router"
    version = var.model_router_version
  }

  sku {
    name     = "GlobalStandard"
    capacity = 10
  }

  depends_on = [azurerm_cognitive_deployment.primary]
}
