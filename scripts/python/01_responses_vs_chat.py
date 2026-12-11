#!/usr/bin/env python3
"""Module 01: Compare Chat Completions API (stateless) vs. Responses API (stateful chaining).

Demonstrates key AI-103 concepts:
- Keyless Entra ID authentication using DefaultAzureCredential + https://ai.azure.com/.default
- OpenAI v1 endpoint on Microsoft Foundry: https://<subdomain>.services.ai.azure.com/openai/v1
- Chat Completions: client sends full message history every turn
- Responses API: stateful chaining via previous_response_id + clean instructions parameter
"""

from __future__ import annotations

from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from openai import OpenAI

from _lab_env import get_config


def build_client() -> tuple[OpenAI, str]:
    endpoint = get_config("FOUNDRY_OPENAI_V1_ENDPOINT", "01-foundry-and-models", "openai_v1_endpoint")
    model = get_config("FOUNDRY_MODEL", "01-foundry-and-models", "primary_deployment_name")
    token_provider = get_bearer_token_provider(DefaultAzureCredential(), "https://ai.azure.com/.default")
    client = OpenAI(base_url=endpoint, api_key=token_provider)
    return client, model


def demo_chat_completions(client: OpenAI, model: str) -> None:
    print("\n=== 1. Chat Completions API (Stateless - Client Manages History) ===")
    messages = [
        {"role": "system", "content": "You are a concise Azure AI-103 study assistant. Answer in 1-2 sentences."},
        {"role": "user", "content": "What is the main difference between Global Standard and Data Zone Standard deployments in Foundry?"},
    ]
    r1 = client.chat.completions.create(model=model, messages=messages)
    a1 = r1.choices[0].message.content
    print(f"Turn 1: {a1}")

    # Client must resend the full conversation history for turn 2.
    messages.append({"role": "assistant", "content": a1})
    messages.append({"role": "user", "content": "Which one would a strict EU data residency workload choose?"})
    r2 = client.chat.completions.create(model=model, messages=messages)
    print(f"Turn 2: {r2.choices[0].message.content}")


def demo_responses_api(client: OpenAI, model: str) -> None:
    print("\n=== 2. Responses API (Stateful Chaining via previous_response_id) ===")
    r1 = client.responses.create(
        model=model,
        instructions="You are a concise Azure AI-103 study assistant. Answer in 1-2 sentences.",
        input="Give one reason to use Provisioned Throughput Units (PTUs) with spillover.",
    )
    print(f"Turn 1 (id={r1.id}, model={r1.model}): {r1.output_text}")

    # Pass previous_response_id instead of resending history manually.
    r2 = client.responses.create(
        model=model,
        previous_response_id=r1.id,
        input="What happens when traffic exceeds the PTU capacity if spillover is configured?",
    )
    print(f"Turn 2 (id={r2.id}, chained from {r1.id}): {r2.output_text}")


def main() -> None:
    client, model = build_client()
    print(f"Connected to Microsoft Foundry OpenAI v1 API using deployment: {model}")
    demo_chat_completions(client, model)
    demo_responses_api(client, model)


if __name__ == "__main__":
    main()
