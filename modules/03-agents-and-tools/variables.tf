variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription."
  type        = string
  default     = ""
}

variable "enable_hosted_agent_acr" {
  description = "Set to true to provision an Azure Container Registry (Basic, ~$0.17/day) for Hosted Agent container exercises."
  type        = bool
  default     = false
}

variable "create_isolated_agents_project" {
  description = "Creates a second Foundry project inside Module 01's Foundry account to demonstrate project-level agent isolation."
  type        = bool
  default     = true
}
