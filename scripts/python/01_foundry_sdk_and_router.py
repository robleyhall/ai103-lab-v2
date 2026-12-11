#!/usr/bin/env python3
"""Module 01: Microsoft Foundry SDK (AIProjectClient) and optional Model Router test.

Demonstrates:
- Connecting to a Foundry Project endpoint (/api/projects/<project>) via AIProjectClient
- Retrieving an authenticated OpenAI client directly from the project client
- Testing Model Router (if deploy_model_router = true) to inspect which model handled simple vs. complex prompts
"""

from __future__ import annotations

from azure.ai.projects import AIProjectClient
from azure.identity import DefaultAzureCredential

from _lab_env import get_config


def main() -> None:
    project_endpoint = get_config("FOUNDRY_PROJECT_ENDPOINT", "01-foundry-and-models", "foundry_project_endpoint")
    primary_model = get_config("FOUNDRY_MODEL", "01-foundry-and-models", "primary_deployment_name")
    router_model = get_config(
        "FOUNDRY_ROUTER_DEPLOYMENT", "01-foundry-and-models", "model_router_deployment_name", required=False
    )

    print(f"Foundry Project Endpoint: {project_endpoint}")
    project_client = AIProjectClient(endpoint=project_endpoint, credential=DefaultAzureCredential())
    openai_client = project_client.get_openai_client()

    print(f"\n=== Project-Scoped Responses Call ({primary_model}) ===")
    resp = openai_client.responses.create(
        model=primary_model,
        instructions="Explain Microsoft Foundry resources vs. projects in 2 bullet points.",
        input="Summarize the relationship for an AI-103 exam candidate.",
    )
    print(resp.output_text)

    if router_model:
        print(f"\n=== Model Router Test ({router_model}) ===")
        prompts = [
            ("Simple", "What is 14 * 7? Reply with just the number."),
            (
                "Complex",
                "Compare lexical, vector, hybrid, and semantic reranking retrieval trade-offs for an enterprise RAG pipeline in 4 concise bullets.",
            ),
        ]
        for label, prompt in prompts:
            routed = openai_client.responses.create(model=router_model, input=prompt)
            print(f"[{label}] Selected underlying model: {routed.model}")
            print(f"  Output: {routed.output_text[:220]}...\n")
    else:
        print(
            "\nModel Router is not deployed yet (enable_model_router = false). "
            "Set enable_model_router = true in modules/01-foundry-and-models/terraform.tfvars to test dynamic model routing."
        )


if __name__ == "__main__":
    main()
