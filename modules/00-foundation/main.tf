# Module 00: Foundation Setup
# Creates shared naming suffix, observability backbone (Log Analytics + Application Insights),
# and RBAC-enabled Key Vault used across Modules 01-07.

data "azurerm_client_config" "current" {}

# Random lowercase suffix guarantees globally unique names for Key Vault, Foundry subdomains, Storage, and Search.
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
  numeric = true
  lower   = true
}

locals {
  suffix = random_string.suffix.result

  common_tags = {
    Lab        = "ai103-lab-v2"
    Module     = "00-foundation"
    Purpose    = "Shared observability, secrets, and governance foundation"
    CostCenter = "CertStudy"
  }
}

# Dedicated resource group for foundation services to allow independent lifecycle management.
resource "azurerm_resource_group" "foundation" {
  name     = "rg-${var.lab_prefix}-00-foundation-${local.suffix}"
  location = var.location
  tags     = local.common_tags
}

# Central Log Analytics workspace storing Foundry diagnostics, metrics, and Application Insights telemetry.
resource "azurerm_log_analytics_workspace" "lab" {
  name                = "${var.lab_prefix}-00-law-${local.suffix}"
  location            = azurerm_resource_group.foundation.location
  resource_group_name = azurerm_resource_group.foundation.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = 0.5
  tags                = local.common_tags
}

# Application Insights instance capturing OpenTelemetry traces, token metrics, and evaluation logs from agents.
resource "azurerm_application_insights" "lab" {
  name                 = "${var.lab_prefix}-00-appi-${local.suffix}"
  location             = azurerm_resource_group.foundation.location
  resource_group_name  = azurerm_resource_group.foundation.name
  workspace_id         = azurerm_log_analytics_workspace.lab.id
  application_type     = "other"
  retention_in_days    = 30
  daily_data_cap_in_gb = 0.5
  tags                 = local.common_tags

  depends_on = [azurerm_log_analytics_workspace.lab]
}

# Azure Key Vault using Entra RBAC authorization (no legacy access policies) for any optional lab secrets.
# Purge protection is disabled so lab teardown can cleanly purge soft-deleted vaults.
resource "azurerm_key_vault" "lab" {
  name                          = "kv-ai103-${local.suffix}"
  location                      = azurerm_resource_group.foundation.location
  resource_group_name           = azurerm_resource_group.foundation.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = 7
  purge_protection_enabled      = false
  public_network_access_enabled = true
  tags                          = local.common_tags
}

# Grants the signed-in student permission to create and read secrets inside the lab Key Vault.
resource "azurerm_role_assignment" "kv_secrets_officer" {
  scope                = azurerm_key_vault.lab.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_key_vault.lab]
}

# Optional resource-group budget alert to protect Visual Studio / MSDN monthly credits.
resource "azurerm_consumption_budget_resource_group" "lab" {
  count             = var.enable_budget_alert && length(var.budget_contact_emails) > 0 ? 1 : 0
  name              = "${var.lab_prefix}-00-budget-${local.suffix}"
  resource_group_id = azurerm_resource_group.foundation.id
  amount            = var.budget_amount_usd
  time_grain        = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThanOrEqualTo"
    contact_emails = var.budget_contact_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThanOrEqualTo"
    contact_emails = var.budget_contact_emails
  }
}
