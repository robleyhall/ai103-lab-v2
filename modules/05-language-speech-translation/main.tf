# Module 05: Language, Speech, and Translation Foundry Tools
# Language detection, NER, and PII redaction run directly on Module 01's Foundry AIServices endpoint.
# This module provisions dedicated Azure AI Speech and Azure AI Translator resources with Entra RBAC.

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

  language_subdomain   = "${local.lab_prefix}-05-lang-${local.suffix}"
  speech_subdomain     = "${local.lab_prefix}-05-speech-${local.suffix}"
  translator_subdomain = "${local.lab_prefix}-05-trans-${local.suffix}"

  common_tags = {
    Lab        = "ai103-lab-v2"
    Module     = "05-language-speech-translation"
    Purpose    = "Azure AI Language (TextAnalytics), Speech (STT/TTS), and Translator services"
    CostCenter = "CertStudy"
  }
}

# Dedicated resource group for language, speech, and translation resources.
resource "azurerm_resource_group" "text_speech" {
  name     = "rg-${local.lab_prefix}-05-textspeech-${local.suffix}"
  location = local.location
  tags     = local.common_tags
}

# Dedicated Azure AI Language resource (TextAnalytics) for language detection, NER, sentiment, and PII redaction.
resource "azurerm_cognitive_account" "language" {
  name                          = local.language_subdomain
  location                      = azurerm_resource_group.text_speech.location
  resource_group_name           = azurerm_resource_group.text_speech.name
  kind                          = "TextAnalytics"
  sku_name                      = var.language_sku
  custom_subdomain_name         = local.language_subdomain
  local_auth_enabled            = true
  public_network_access_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

resource "azurerm_role_assignment" "language_user" {
  scope                = azurerm_cognitive_account.language.id
  role_definition_name = "Cognitive Services Language Reader"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.language]
}

resource "azurerm_role_assignment" "language_cog_user" {
  scope                = azurerm_cognitive_account.language.id
  role_definition_name = "Cognitive Services User"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.language]
}

# Azure AI Speech resource supporting Speech-to-Text, Text-to-Speech, Speech Translation, and SSML.
resource "azurerm_cognitive_account" "speech" {
  name                          = local.speech_subdomain
  location                      = azurerm_resource_group.text_speech.location
  resource_group_name           = azurerm_resource_group.text_speech.name
  kind                          = "SpeechServices"
  sku_name                      = var.speech_sku
  custom_subdomain_name         = local.speech_subdomain
  local_auth_enabled            = true
  public_network_access_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Grants the student Entra ID permission to synthesize and transcribe speech.
resource "azurerm_role_assignment" "speech_user" {
  scope                = azurerm_cognitive_account.speech.id
  role_definition_name = "Cognitive Services Speech User"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.speech]
}

# Azure AI Translator resource supporting text translation and script transliteration.
# Regional deployment enables custom_subdomain_name and Entra ID authentication; set translator_location = "global" for global routing.
resource "azurerm_cognitive_account" "translator" {
  name                          = local.translator_subdomain
  location                      = var.translator_location
  resource_group_name           = azurerm_resource_group.text_speech.name
  kind                          = "TextTranslation"
  sku_name                      = var.translator_sku
  custom_subdomain_name         = var.translator_location == "global" ? null : local.translator_subdomain
  local_auth_enabled            = true
  public_network_access_enabled = true

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

# Grants the student Entra ID access to the regional Translator resource.
resource "azurerm_role_assignment" "translator_user" {
  scope                = azurerm_cognitive_account.translator.id
  role_definition_name = "Cognitive Services User"
  principal_id         = data.azurerm_client_config.current.object_id

  depends_on = [azurerm_cognitive_account.translator]
}
