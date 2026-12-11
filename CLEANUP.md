# Cleanup & Teardown Guide — AI-103 Lab (`ai103-lab-v2`)

Follow this checklist when you finish studying to guarantee **$0 ongoing Azure charges** and leave your Visual Studio / MSDN subscription clean.

---

## Step 1: Automated Reverse-Order Teardown

Modules depend on `00-foundation` and `01-foundry-and-models`, so destroy from `07` down to `00`:

```bash
./scripts/destroy-all.sh
```

Or destroy a single module (for example, just Module 02 to stop hourly AI Search charges):

```bash
./scripts/destroy-module.sh 02-retrieval-and-grounding
```

---

## Step 2: Verify No Lab Resource Groups Remain

```bash
az group list --tag Project=ai103-lab-v2 -o table
```

Expected output: empty table (zero rows).

If any resource group is stuck or partially destroyed, force-remove it:

```bash
az group list --tag Project=ai103-lab-v2 --query "[].name" -o tsv | xargs -I{} az group delete --name {} --yes --no-wait
```

---

## Step 3: Check & Purge Soft-Deleted Resources (Important!)

Azure **Key Vault** and **Cognitive Services / Microsoft Foundry** accounts enter a soft-deleted state for 7–48 days after deletion. Soft-deleted resources do not bill you, **but they reserve globally unique names and subdomains** if you re-deploy with the same suffix.

### Check & Purge Soft-Deleted Key Vaults
```bash
az keyvault list-deleted --query "[?contains(name, 'kv-ai103')].{name:name,location:properties.location}" -o table

# Purge a specific soft-deleted vault (replace placeholders):
az keyvault purge --name <kv-name> --location eastus
```

### Check & Purge Soft-Deleted Cognitive Services / Foundry Accounts
```bash
az cognitiveservices account list-deleted --query "[?contains(name, 'ai103')].{name:name,location:location,rg:resourceGroup}" -o table

# Purge a specific soft-deleted account (replace placeholders):
az cognitiveservices account purge --name <account-name> --resource-group <rg-name> --location eastus
```

---

## Step 4: Clean Up Local Temporary Artifacts (Optional)

```bash
rm -f /tmp/ai103-speech-demo.wav /tmp/ai103-generated-image.png
```

Local Terraform state files (`modules/*/terraform.tfstate*`) and `.terraform/` directories are already ignored by `.gitignore`. You may remove them once `az group list --tag Project=ai103-lab-v2` returns empty.
