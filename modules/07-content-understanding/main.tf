# Module 07: Azure Content Understanding & Structured Information Extraction
# Provisions an independent storage pipeline for raw inputs and extracted Markdown/JSON outputs,
# plus an optional dedicated AIServices resource if Content Understanding requires a separate region.

data "azurerm_client_config" "current" {}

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

  cu_subdomain = "${local.lab_prefix}-07-cu-${local.suffix}"

  common_tags = {
    Lab        = "ai103-lab-v2"
    Module     = "07-content-understanding"
    Purpose    = "Azure Content Understanding extraction pipeline and structured outputs"
    CostCenter = "CertStudy"
  }
}

# Dedicated resource group for extraction artifacts and optional regional Content Understanding endpoint.
resource "azurerm_resource_group" "extraction" {
  name     = "rg-${local.lab_prefix}-07-extraction-${local.suffix}"
  location = local.location
  tags     = local.common_tags
}

# Independent storage account so Module 07 works even if Module 02 has been torn down to save Search Basic cost.
resource "azurerm_storage_account" "extraction" {
  name                            = "stai103c${local.suffix}"
  resource_group_name             = azurerm_resource_group.extraction.name
  location                        = azurerm_resource_group.extraction.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true
  min_tls_version                 = "TLS1_2"
  tags                            = local.common_tags
}

resource "azurerm_role_assignment" "student_cu_blob_contributor" {
  scope                = azurerm_storage_account.extraction.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_storage_account.extraction]
}

resource "azurerm_storage_container" "raw_inputs" {
  name                  = "raw-documents"
  storage_account_id    = azurerm_storage_account.extraction.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.student_cu_blob_contributor]
}

resource "azurerm_storage_container" "extracted_outputs" {
  name                  = "extracted-json-md"
  storage_account_id    = azurerm_storage_account.extraction.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.student_cu_blob_contributor]
}

resource "azurerm_storage_blob" "sample_invoice" {
  name                 = "sample-invoice.txt"
  storage_container_id = azurerm_storage_container.raw_inputs.id
  type                 = "Block"
  content_type         = "text/plain"
  source               = "${path.module}/../../assets/sample-data/sample-invoice.txt"

  depends_on = [azurerm_storage_container.raw_inputs]
}

# Optional dedicated AIServices resource when Content Understanding requires a different region than Module 01.
resource "azurerm_cognitive_account" "content_understanding" {
  count                         = var.use_dedicated_cu_account ? 1 : 0
  name                          = local.cu_subdomain
  location                      = var.cu_location
  resource_group_name           = azurerm_resource_group.extraction.name
  kind                          = "AIServices"
  sku_name                      = "S0"
  custom_subdomain_name         = local.cu_subdomain
  local_auth_enabled            = true
  public_network_access_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

resource "azurerm_role_assignment" "student_cu_user" {
  count                = var.use_dedicated_cu_account ? 1 : 0
  scope                = azurerm_cognitive_account.content_understanding[0].id
  role_definition_name = "Cognitive Services User"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.content_understanding]
}
