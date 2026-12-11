variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription."
  type        = string
  default     = ""
}

variable "vision_sku" {
  description = "Azure AI Vision (ComputerVision) SKU ('F0' = Free 5K tx/mo; 'S1' = Pay-as-you-go standard)."
  type        = string
  default     = "S1"

  validation {
    condition     = contains(["F0", "S1"], var.vision_sku)
    error_message = "vision_sku must be F0 or S1."
  }
}

variable "enable_image_generation" {
  description = "Deploys an image generation model in Foundry (~$0.04/image when invoked; aligned with v1 defaults)."
  type        = bool
  default     = true
}

variable "image_model_name" {
  description = "Image generation model name when enable_image_generation = true (dall-e-3 or gpt-image-1)."
  type        = string
  default     = "dall-e-3"
}

variable "image_model_version" {
  description = "Image generation model version (3.0 for dall-e-3; 2025-04-15 for gpt-image-1)."
  type        = string
  default     = "3.0"
}

variable "image_model_sku" {
  description = "Deployment SKU for image generation (Standard for dall-e-3; GlobalStandard for gpt-image-1)."
  type        = string
  default     = "Standard"
}
