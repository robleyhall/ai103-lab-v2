#!/usr/bin/env bash
set -euo pipefail

# Estimate current AI-103 lab cost based on which local Terraform modules are currently deployed.
# Prints realistic East US pay-as-you-go estimates (Visual Studio / MSDN credit consumption).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

python3 - "${ROOT_DIR}" <<'PY'
import json, os, subprocess, sys

root = sys.argv[1]
modules = [
    ("00-foundation", "Log Analytics + App Insights + Key Vault", 0.002, 1.50, "Usage-based (pennies)"),
    ("01-foundry-and-models", "Foundry S0 + gpt-4o (GlobalStandard)", 0.000, 3.00, "Pay-per-token ($0 idle)"),
    ("02-retrieval-and-grounding", "Azure AI Search Basic + Storage + Embeddings", 0.102, 74.50, "Hourly Search Basic (~$0.10/hr)"),
    ("03-agents-and-tools", "Agents Project (optional ACR Basic)", 0.000, 0.00, "$0 default ($5/mo if ACR enabled)"),
    ("04-guardrails-evals-observability", "RAI Policy + Blocklist + gpt-4o-guarded + Diag", 0.001, 0.50, "Log ingestion + token usage"),
    ("05-language-speech-translation", "Language S + Speech S0 + Translator S1", 0.000, 1.00, "Pay-per-use ($0 idle)"),
    ("06-multimodal-vision-media", "ComputerVision S1 + Media Storage + dall-e-3", 0.000, 1.50, "$0 idle (~$0.04/img when invoked)"),
    ("07-content-understanding", "Dedicated CU AIServices S0 + Extraction Storage", 0.000, 1.00, "Pay-per-page ($0 idle)"),
]

print(f"{'Module':<35} {'State':<10} {'Idle $/hr':>10} {'Est $/mo':>10}  Notes")
print("-" * 105)

total_hr = 0.0
total_mo = 0.0
deployed_count = 0

for mod, desc, hr, mo, note in modules:
    state_file = os.path.join(root, "modules", mod, "terraform.tfstate")
    deployed = False
    if os.path.isfile(state_file):
        try:
            data = json.load(open(state_file))
            deployed = len(data.get("resources", [])) > 0
            if mod == "03-agents-and-tools" and deployed:
                if any(r.get("type") == "azurerm_container_registry" for r in data.get("resources", [])):
                    hr = 0.007
                    mo = 5.00
                    note = "ACR Basic enabled (~$0.17/day)"
            if mod == "02-retrieval-and-grounding" and deployed:
                for r in data.get("resources", []):
                    if r.get("type") == "azurerm_search_service":
                        sku = r.get("instances", [{}])[0].get("attributes", {}).get("sku", "basic")
                        if sku == "free":
                            hr = 0.0
                            mo = 0.10
                            note = "Search Free tier ($0/hr)"
        except Exception:
            deployed = False
    status = "DEPLOYED" if deployed else "not built"
    if deployed:
        deployed_count += 1
        total_hr += hr
        total_mo += mo
    print(f"{mod:<35} {status:<10} {hr:>10.3f} {mo:>10.2f}  {note}")

print("-" * 105)
print(f"{'DEPLOYED TOTAL (' + str(deployed_count) + '/8 modules)':<46} {total_hr:>10.3f} {total_mo:>10.2f}")
print("\nSee COST-ESTIMATE.md for full SKU breakdown, East US rates, and study schedule recommendations.")
PY
