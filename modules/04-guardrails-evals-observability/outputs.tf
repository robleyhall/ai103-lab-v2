output "resource_group_name" {
  description = "Governance resource group name."
  value       = azurerm_resource_group.governance.name
}

output "rai_policy_name" {
  description = "Custom Responsible AI policy name attached to the Foundry account."
  value       = azurerm_cognitive_account_rai_policy.strict_lab.name
}

output "rai_blocklist_name" {
  description = "Custom RAI blocklist name."
  value       = azurerm_cognitive_account_rai_blocklist.lab.name
}

output "guarded_deployment_name" {
  description = "Name of the model deployment using the custom strict guardrail policy."
  value       = var.deploy_guarded_model ? azurerm_cognitive_deployment.guarded[0].name : ""
}

output "diagnostic_setting_name" {
  description = "Azure Monitor diagnostic setting streaming Foundry telemetry to Log Analytics."
  value       = azurerm_monitor_diagnostic_setting.foundry_logs.name
}
