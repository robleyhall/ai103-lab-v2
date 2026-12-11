output "resource_group_name" {
  description = "Resource group hosting Speech and Translator."
  value       = azurerm_resource_group.text_speech.name
}

output "language_account_name" {
  description = "Dedicated Azure AI Language (TextAnalytics) resource name."
  value       = azurerm_cognitive_account.language.name
}

output "language_endpoint" {
  description = "Azure AI Language (TextAnalytics) endpoint used for language detection, NER, and PII redaction."
  value       = azurerm_cognitive_account.language.endpoint
}

output "speech_account_name" {
  description = "Azure AI Speech resource name."
  value       = azurerm_cognitive_account.speech.name
}

output "speech_region" {
  description = "Azure region of the Speech resource."
  value       = azurerm_cognitive_account.speech.location
}

output "speech_resource_id" {
  description = "Azure AI Speech resource ID (used for Entra token auth with Speech SDK)."
  value       = azurerm_cognitive_account.speech.id
}

output "speech_endpoint" {
  description = "Azure AI Speech custom endpoint."
  value       = azurerm_cognitive_account.speech.endpoint
}

output "translator_account_name" {
  description = "Azure AI Translator resource name."
  value       = azurerm_cognitive_account.translator.name
}

output "translator_region" {
  description = "Location of the Translator resource ('eastus' or 'global')."
  value       = azurerm_cognitive_account.translator.location
}

output "translator_endpoint" {
  description = "Azure AI Translator endpoint."
  value       = azurerm_cognitive_account.translator.endpoint
}

output "translator_resource_id" {
  description = "Azure AI Translator resource ID (used for Entra ID bearer token auth)."
  value       = azurerm_cognitive_account.translator.id
}
