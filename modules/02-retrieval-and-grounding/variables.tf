variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription."
  type        = string
  default     = ""
}

variable "search_sku" {
  description = "Azure AI Search SKU. Use 'basic' for moderate-cost semantic/vector/hybrid lab or 'free' for zero-cost limited exploration."
  type        = string
  default     = "basic"

  validation {
    condition     = contains(["free", "basic", "standard"], var.search_sku)
    error_message = "search_sku must be one of: free, basic, standard."
  }
}

variable "semantic_search_sku" {
  description = "Semantic ranker tier ('free' provides 1,000 free semantic queries/month on Basic+ Search; use null on free SKU)."
  type        = string
  default     = "free"
}

variable "embedding_model_name" {
  description = "Embedding model deployed into the Module 01 Foundry account for vector search."
  type        = string
  default     = "text-embedding-3-small"
}

variable "embedding_model_version" {
  description = "Version of the embedding model."
  type        = string
  default     = "1"
}

variable "embedding_deployment_capacity" {
  description = "Embedding deployment capacity in thousands of tokens per minute."
  type        = number
  default     = 10
}
