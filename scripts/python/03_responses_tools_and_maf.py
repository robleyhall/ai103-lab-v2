#!/usr/bin/env python3
"""Module 03: Tool Calling (Responses API) and Microsoft Agent Framework Orchestration.

Demonstrates:
- Custom function tool calling with a deterministic tool-execution loop via the Responses API
- Multi-agent orchestration concepts using Microsoft Agent Framework (if installed)
"""

from __future__ import annotations

import json

from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from openai import OpenAI

from _lab_env import get_config


def lookup_ai103_deployment_guidance(residency: str, workload: str) -> dict[str, str]:
    """Local tool simulating an enterprise architecture policy service."""
    residency_norm = residency.lower()
    if "eu" in residency_norm:
        sku = "DataZoneStandard (EU)"
    elif "us" in residency_norm:
        sku = "DataZoneStandard (US)"
    else:
        sku = "GlobalStandard"

    if "predictable" in workload.lower() or "sla" in workload.lower():
        sku = f"Provisioned Throughput (PTU) with {sku} spillover"

    return {
        "recommended_sku": sku,
        "auth_method": "Microsoft Entra ID Managed Identity (disable local_auth_enabled in prod)",
        "api_recommendation": "Foundry Responses API (/openai/v1)",
    }


def demo_function_tool_loop() -> None:
    endpoint = get_config("FOUNDRY_OPENAI_V1_ENDPOINT", "01-foundry-and-models", "openai_v1_endpoint")
    model = get_config("FOUNDRY_MODEL", "01-foundry-and-models", "primary_deployment_name")
    token_provider = get_bearer_token_provider(DefaultAzureCredential(), "https://ai.azure.com/.default")
    client = OpenAI(base_url=endpoint, api_key=token_provider)

    tools = [
        {
            "type": "function",
            "name": "lookup_ai103_deployment_guidance",
            "description": "Returns Contoso-approved Azure Foundry deployment SKU and auth guidance.",
            "parameters": {
                "type": "object",
                "properties": {
                    "residency": {"type": "string", "description": "Data residency requirement (e.g., EU, US, global)"},
                    "workload": {"type": "string", "description": "Traffic pattern (e.g., variable dev, predictable SLA)"},
                },
                "required": ["residency", "workload"],
            },
        }
    ]

    print("=== 1. Responses API Function Tool Calling Loop ===")
    resp = client.responses.create(
        model=model,
        instructions="Use the lookup_ai103_deployment_guidance tool before giving deployment advice.",
        input="We need an EU-resident banking assistant with strict predictable latency SLAs. What should we deploy?",
        tools=tools,
    )

    tool_outputs = []
    for item in resp.output:
        if item.type == "function_call":
            args = json.loads(item.arguments)
            print(f"Model requested tool: {item.name}({args})")
            result = lookup_ai103_deployment_guidance(**args)
            tool_outputs.append(
                {
                    "type": "function_call_output",
                    "call_id": item.call_id,
                    "output": json.dumps(result),
                }
            )

    if tool_outputs:
        final = client.responses.create(
            model=model,
            previous_response_id=resp.id,
            input=tool_outputs,
            tools=tools,
        )
        print(f"\nFinal Agent Answer:\n{final.output_text}")
    else:
        print(f"\nDirect Answer (no tool invoked):\n{resp.output_text}")


def check_agent_framework() -> None:
    print("\n=== 2. Microsoft Agent Framework Check ===")
    try:
        import agent_framework  # type: ignore  # noqa: F401

        print("Microsoft Agent Framework (`agent-framework`) is installed!")
        print(
            "You can now run multi-agent patterns (Concurrent, Sequential, Group Chat, Handoff, Magentic) "
            "using FoundryChatClient against your Module 03 agents_project_endpoint."
        )
    except ImportError:
        print("`agent-framework` (preview) is not installed in this venv.")
        print("To run John Savill's multi-agent GroupChatBuilder sample, install it with:")
        print("  pip install --pre agent-framework")
        print("And point FOUNDRY_PROJECT_ENDPOINT to modules/03-agents-and-tools output `agents_project_endpoint`.")


def main() -> None:
    demo_function_tool_loop()
    check_agent_framework()


if __name__ == "__main__":
    main()
