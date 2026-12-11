variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription."
  type        = string
  default     = ""
}

variable "location" {
  description = "Azure region for the Foundry resource and project (defaults to East US; override to eastus2 or swedencentral if a specific model requires it)."
  type        = string
  default     = "eastus"
}

variable "primary_model_name" {
  description = "Primary chat and multimodal model to deploy in Foundry (gpt-4o aligns with v1's GPT-4 class while supporting Responses API and multimodal vision)."
  type        = string
  default     = "gpt-4o"
}

variable "primary_model_version" {
  description = "Version of the primary model deployment."
  type        = string
  default     = "2024-11-20"
}

variable "primary_model_format" {
  description = "Model publisher format (for example, OpenAI)."
  type        = string
  default     = "OpenAI"
}

variable "primary_deployment_sku" {
  description = "Deployment SKU: GlobalStandard (broadest capacity), DataZoneStandard (US/EU/APAC residency), or Standard (single region)."
  type        = string
  default     = "GlobalStandard"
}

variable "primary_deployment_capacity" {
  description = "Tokens-per-minute quota capacity in thousands (10 = 10K TPM)."
  type        = number
  default     = 10
}

variable "enable_model_router" {
  description = "Set to true to also deploy Microsoft Foundry model-router (verify regional availability first with az cognitiveservices model list)."
  type        = bool
  default     = false
}

variable "model_router_version" {
  description = "Version of the model-router deployment when enable_model_router = true."
  type        = string
  default     = "2025-11-18"
}

variable "local_auth_enabled" {
  description = "Keep true for side-by-side API key vs Entra ID exercises; set false for strict keyless-only enforcement."
  type        = bool
  default     = true
}
