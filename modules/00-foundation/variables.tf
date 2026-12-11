variable "subscription_id" {
  description = "Azure subscription ID. Leave empty to use the active Azure CLI subscription or set TF_VAR_subscription_id."
  type        = string
  default     = ""
}

variable "location" {
  description = "Primary Azure region for foundation resources."
  type        = string
  default     = "eastus"
}

variable "lab_prefix" {
  description = "Short lowercase prefix used for naming lab resources."
  type        = string
  default     = "certlab"
}

variable "enable_budget_alert" {
  description = "Set to true and provide budget_contact_emails to create a monthly resource-group cost alert."
  type        = bool
  default     = false
}

variable "budget_amount_usd" {
  description = "Monthly budget threshold in USD for the foundation alert."
  type        = number
  default     = 25
}

variable "budget_start_date" {
  description = "First day of the current or next month in YYYY-MM-01T00:00:00Z format (required when enable_budget_alert = true)."
  type        = string
  default     = "2026-12-01T00:00:00Z"
}

variable "budget_contact_emails" {
  description = "Email addresses notified when spending reaches 80% and 100% of the budget."
  type        = list(string)
  default     = []
}
