variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription."
  type        = string
  default     = ""
}

variable "deploy_guarded_model" {
  description = "Deploys a second low-capacity model attached to the strict lab RAI policy for side-by-side guardrail testing."
  type        = bool
  default     = true
}

variable "guarded_model_name" {
  description = "Base model used for the guarded deployment."
  type        = string
  default     = "gpt-4o"
}

variable "guarded_model_version" {
  description = "Version of the guarded model deployment."
  type        = string
  default     = "2024-11-20"
}
