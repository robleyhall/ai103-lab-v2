variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription."
  type        = string
  default     = ""
}

variable "use_dedicated_cu_account" {
  description = "Provisions a dedicated AIServices resource for Azure Content Understanding (aligned with v1; set false to reuse Module 01 Foundry)."
  type        = bool
  default     = true
}

variable "cu_location" {
  description = "Region for the dedicated Content Understanding AIServices resource (eastus by default; override to westus or swedencentral if a specific preview analyzer requires it)."
  type        = string
  default     = "eastus"
}
