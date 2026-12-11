# Module 06: Multimodal Vision & Media Generation
# Deploys dedicated Azure AI Vision (ComputerVision S1), private media storage, and dall-e-3 by default.
# Multimodal image analysis also uses Module 01's primary multimodal deployment (gpt-4o).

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
  suffix           = data.terraform_remote_state.foundation.outputs.lab_suffix
  lab_prefix       = data.terraform_remote_state.foundation.outputs.lab_prefix
  location         = data.terraform_remote_state.foundry.outputs.location
  vision_subdomain = "${local.lab_prefix}-06-vision-${local.suffix}"

  common_tags = {
    Lab        = "ai103-lab-v2"
    Module     = "06-multimodal-vision-media"
    Purpose    = "Azure AI Vision (ComputerVision S1), multimodal vision analysis, and image generation"
    CostCenter = "CertStudy"
  }
}

# Dedicated resource group for vision lab assets and optional media storage.
resource "azurerm_resource_group" "vision" {
  name     = "rg-${local.lab_prefix}-06-vision-${local.suffix}"
  location = local.location
  tags     = local.common_tags
}

# Dedicated Azure AI Vision (ComputerVision) resource for Image Analysis 4.0, OCR, and multimodal embeddings.
resource "azurerm_cognitive_account" "vision" {
  name                          = local.vision_subdomain
  location                      = azurerm_resource_group.vision.location
  resource_group_name           = azurerm_resource_group.vision.name
  kind                          = "ComputerVision"
  sku_name                      = var.vision_sku
  custom_subdomain_name         = local.vision_subdomain
  local_auth_enabled            = true
  public_network_access_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

resource "azurerm_role_assignment" "vision_user" {
  scope                = azurerm_cognitive_account.vision.id
  role_definition_name = "Cognitive Services User"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.vision]
}

# Storage account holding sample visual inputs and generated images/outputs for multimodal exercises.
resource "azurerm_storage_account" "media" {
  name                            = "stai103v${local.suffix}"
  resource_group_name             = azurerm_resource_group.vision.name
  location                        = azurerm_resource_group.vision.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true
  min_tls_version                 = "TLS1_2"
  tags                            = local.common_tags
}

resource "azurerm_role_assignment" "student_media_contributor" {
  scope                = azurerm_storage_account.media.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_storage_account.media]
}

resource "azurerm_storage_container" "images" {
  name                  = "vision-media"
  storage_account_id    = azurerm_storage_account.media.id
  container_access_type = "private"

  depends_on = [azurerm_role_assignment.student_media_contributor]
}

# Opt-in image generation model deployment on Module 01's Foundry account.
# Note: Video generation (Sora 2) is region- and quota-gated; see LAB-GUIDE.md Module 06 for Playground walkthrough.
resource "azurerm_cognitive_deployment" "image_gen" {
  count                  = var.enable_image_generation ? 1 : 0
  name                   = var.image_model_name
  cognitive_account_id   = data.terraform_remote_state.foundry.outputs.foundry_account_id
  version_upgrade_option = "OnceCurrentVersionExpired"

  model {
    format  = "OpenAI"
    name    = var.image_model_name
    version = var.image_model_version
  }

  sku {
    name     = var.image_model_sku
    capacity = 1
  }
}
