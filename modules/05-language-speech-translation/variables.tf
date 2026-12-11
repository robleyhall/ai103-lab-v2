variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription."
  type        = string
  default     = ""
}

variable "language_sku" {
  description = "Azure AI Language (TextAnalytics) SKU ('F0' = Free 5K records/mo; 'S' = Pay-as-you-go standard)."
  type        = string
  default     = "S"

  validation {
    condition     = contains(["F0", "S"], var.language_sku)
    error_message = "language_sku must be F0 or S."
  }
}

variable "speech_sku" {
  description = "Azure AI Speech SKU ('F0' = Free tier 5 audio hrs/mo; 'S0' = Pay-as-you-go standard). Note: only one F0 per subscription."
  type        = string
  default     = "S0"

  validation {
    condition     = contains(["F0", "S0"], var.speech_sku)
    error_message = "speech_sku must be F0 or S0."
  }
}

variable "translator_sku" {
  description = "Azure AI Translator SKU ('F0' = Free 2M chars/mo; 'S1' = Pay-as-you-go standard)."
  type        = string
  default     = "S1"

  validation {
    condition     = contains(["F0", "S1"], var.translator_sku)
    error_message = "translator_sku must be F0 or S1."
  }
}

variable "translator_location" {
  description = "Translator location. Use 'eastus' (regional) for Entra ID / custom subdomain auth or 'global' for global endpoint."
  type        = string
  default     = "eastus"
}
