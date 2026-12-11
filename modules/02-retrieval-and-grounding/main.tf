# Module 02: Retrieval, Vector Indexing, and Grounding (RAG / Foundry IQ)
# Creates Blob Storage for source documents, Azure AI Search (Basic + Semantic Free),
# least-privilege RBAC for keyless indexing, and an embedding deployment in Foundry.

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

  common_tags = {
    Lab        = "ai103-lab-v2"
    Module     = "02-retrieval-and-grounding"
    Purpose    = "RAG document storage, Azure AI Search vector/hybrid index, and embeddings"
    CostCenter = "CertStudy"
  }
}

# Dedicated resource group for retrieval resources so Search Basic can be torn down independently after study.
resource "azurerm_resource_group" "retrieval" {
  name     = "rg-${local.lab_prefix}-02-retrieval-${local.suffix}"
  location = local.location
  tags     = local.common_tags
}

# Storage account hosting unstructured grounding documents (Markdown policy and sample invoice).
resource "azurerm_storage_account" "docs" {
  name                            = "stai103${local.suffix}"
  resource_group_name             = azurerm_resource_group.retrieval.name
  location                        = azurerm_resource_group.retrieval.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true
  min_tls_version                 = "TLS1_2"
  tags                            = local.common_tags
}

# Grants the deploying student Blob Data Contributor access for OAuth-based uploads and inspection.
resource "azurerm_role_assignment" "student_blob_contributor" {
  scope                = azurerm_storage_account.docs.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_storage_account.docs]
}

# Private container storing sample documents for RAG indexing and Content Understanding exercises.
resource "azurerm_storage_container" "documents" {
  name                  = "grounding-docs"
  storage_account_id    = azurerm_storage_account.docs.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.student_blob_contributor]
}

# Uploads the sample Contoso AI Governance Policy document into Blob Storage.
resource "azurerm_storage_blob" "policy_doc" {
  name                 = "contoso-ai-policy.md"
  storage_container_id = azurerm_storage_container.documents.id
  type                 = "Block"
  content_type         = "text/markdown"
  source               = "${path.module}/../../assets/sample-data/contoso-ai-policy.md"

  depends_on = [azurerm_storage_container.documents]
}

# Uploads the sample invoice used across RAG and Module 07 Content Understanding exercises.
resource "azurerm_storage_blob" "invoice_doc" {
  name                 = "sample-invoice.txt"
  storage_container_id = azurerm_storage_container.documents.id
  type                 = "Block"
  content_type         = "text/plain"
  source               = "${path.module}/../../assets/sample-data/sample-invoice.txt"

  depends_on = [azurerm_storage_container.documents]
}

# Azure AI Search service powering lexical, vector, hybrid, and semantic reranking retrieval.
# Note: Basic tier (~$0.10/hr) is the main recurring cost in this lab; destroy Module 02 when finished.
resource "azurerm_search_service" "rag" {
  name                         = "${local.lab_prefix}-02-search-${local.suffix}"
  resource_group_name          = azurerm_resource_group.retrieval.name
  location                     = azurerm_resource_group.retrieval.location
  sku                          = var.search_sku
  replica_count                = 1
  partition_count              = 1
  semantic_search_sku          = var.search_sku == "free" ? null : var.semantic_search_sku
  local_authentication_enabled = true
  authentication_failure_mode  = "http401WithBearerChallenge"

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Allows Azure AI Search's managed identity to read blobs without storage account keys.
resource "azurerm_role_assignment" "search_blob_reader" {
  scope                = azurerm_storage_account.docs.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_search_service.rag.identity[0].principal_id

  depends_on = [azurerm_search_service.rag, azurerm_storage_account.docs]
}

# Allows the student to create indexes, upload vectors, and run queries with Entra ID.
resource "azurerm_role_assignment" "student_search_index_contributor" {
  scope                = azurerm_search_service.rag.id
  role_definition_name = "Search Index Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_search_service.rag]
}

resource "azurerm_role_assignment" "student_search_service_contributor" {
  scope                = azurerm_search_service.rag.id
  role_definition_name = "Search Service Contributor"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_search_service.rag]
}

# Deploys text-embedding-3-small in the Module 01 Foundry account to generate dense vectors.
resource "azurerm_cognitive_deployment" "embedding" {
  name                   = var.embedding_model_name
  cognitive_account_id   = data.terraform_remote_state.foundry.outputs.foundry_account_id
  version_upgrade_option = "OnceCurrentVersionExpired"

  model {
    format  = "OpenAI"
    name    = var.embedding_model_name
    version = var.embedding_model_version
  }

  sku {
    name     = "GlobalStandard"
    capacity = var.embedding_deployment_capacity
  }
}
