# Module 04: Guardrails, Responsible AI Policies, Evaluations, and Observability
# Attaches custom RAI content filters, a custom blocklist, a guarded model deployment,
# and Azure Monitor diagnostic settings streaming Foundry logs/metrics to Log Analytics.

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
    Module     = "04-guardrails-evals-observability"
    Purpose    = "Responsible AI guardrails, diagnostic logging, and observability"
    CostCenter = "CertStudy"
  }
}

# Dedicated resource group for governance metadata (RAI resources attach directly to the Foundry account).
resource "azurerm_resource_group" "governance" {
  name     = "rg-${local.lab_prefix}-04-governance-${local.suffix}"
  location = local.location
  tags     = local.common_tags
}

# Custom RAI blocklist for testing brand/policy term restrictions in Foundry guardrails.
resource "azurerm_cognitive_account_rai_blocklist" "lab" {
  name                 = "ai103-lab-blocklist"
  cognitive_account_id = data.terraform_remote_state.foundry.outputs.foundry_account_id
  description          = "Lab blocklist for testing prohibited terms and brand policy enforcement."
  tags                 = local.common_tags
}

# Custom Responsible AI content safety policy extending Microsoft.DefaultV2 with strict prompt/completion filters.
resource "azurerm_cognitive_account_rai_policy" "strict_lab" {
  name                 = "ai103-strict-guardrail"
  cognitive_account_id = data.terraform_remote_state.foundry.outputs.foundry_account_id
  base_policy_name     = "Microsoft.DefaultV2"
  mode                 = "Default"

  content_filter {
    name               = "Hate"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Low"
    source             = "Prompt"
  }

  content_filter {
    name               = "Hate"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Low"
    source             = "Completion"
  }

  content_filter {
    name               = "Violence"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Medium"
    source             = "Prompt"
  }

  content_filter {
    name               = "Violence"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Medium"
    source             = "Completion"
  }

  content_filter {
    name               = "Selfharm"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Low"
    source             = "Prompt"
  }

  content_filter {
    name               = "Selfharm"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Low"
    source             = "Completion"
  }

  content_filter {
    name               = "Sexual"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Medium"
    source             = "Prompt"
  }

  content_filter {
    name               = "Sexual"
    filter_enabled     = true
    block_enabled      = true
    severity_threshold = "Medium"
    source             = "Completion"
  }

  tags = local.common_tags
}

# Separate low-capacity model deployment bound to the strict RAI policy for guardrail comparison tests.
resource "azurerm_cognitive_deployment" "guarded" {
  count                  = var.deploy_guarded_model ? 1 : 0
  name                   = "${var.guarded_model_name}-guarded"
  cognitive_account_id   = data.terraform_remote_state.foundry.outputs.foundry_account_id
  rai_policy_name        = azurerm_cognitive_account_rai_policy.strict_lab.name
  version_upgrade_option = "OnceCurrentVersionExpired"

  model {
    format  = "OpenAI"
    name    = var.guarded_model_name
    version = var.guarded_model_version
  }

  sku {
    name     = "GlobalStandard"
    capacity = 5
  }

  depends_on = [azurerm_cognitive_account_rai_policy.strict_lab]
}

# Streams Foundry audit logs, request/response diagnostics, and metrics into Module 00's Log Analytics Workspace.
resource "azurerm_monitor_diagnostic_setting" "foundry_logs" {
  name                       = "diag-foundry-to-law"
  target_resource_id         = data.terraform_remote_state.foundry.outputs.foundry_account_id
  log_analytics_workspace_id = data.terraform_remote_state.foundation.outputs.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
