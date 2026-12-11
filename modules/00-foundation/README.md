# Module 00: Foundation Setup

Deploys the shared backbone for `ai103-lab-v2`:
- Dedicated resource group (`rg-certlab-00-foundation-<suffix>`)
- Log Analytics Workspace (30-day retention, 0.5 GB/day quota cap)
- Application Insights (OpenTelemetry tracing sink for Modules 03–04)
- Azure Key Vault with Entra RBAC (`rbac_authorization_enabled = true`) and `Key Vault Secrets Officer` assignment for the deploying user
- Optional monthly budget alert

## Deploy

```bash
export TF_VAR_subscription_id=$(az account show --query id -o tsv)
../../scripts/deploy-module.sh 00-foundation
```

## Outputs Used by Downstream Modules

- `lab_suffix`, `lab_prefix`, `location`
- `log_analytics_workspace_id`
- `application_insights_connection_string`
- `key_vault_id`, `key_vault_uri`
