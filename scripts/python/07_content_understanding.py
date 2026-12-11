#!/usr/bin/env python3
"""Module 07: Azure Content Understanding & Structured Document Extraction.

Demonstrates:
- Reading the sample Contoso invoice from assets/sample-data/sample-invoice.txt
- Calling Azure Content Understanding REST API (prebuilt-invoice) when available on the endpoint
- Producing dual outputs central to AI-103 Domain 5:
  1) Structured JSON fields (for ERP / database ingestion)
  2) Clean Markdown representation (for downstream RAG indexing)
"""

from __future__ import annotations

import json
import time
from urllib import error, request

from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from openai import OpenAI

from _lab_env import ROOT_DIR, get_config


def try_content_understanding_api(cu_endpoint: str, cred: DefaultAzureCredential, text_bytes: bytes) -> dict | None:
    """Attempt an Entra-authenticated call to the Content Understanding prebuilt-invoice analyzer."""
    token = cred.get_token("https://cognitiveservices.azure.com/.default").token
    url = (
        f"{cu_endpoint.rstrip('/')}/contentunderstanding/analyzers/"
        "prebuilt-invoice:analyze?api-version=2025-05-01-preview"
    )
    req = request.Request(
        url,
        data=text_bytes,
        method="POST",
        headers={
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/octet-stream",
        },
    )
    try:
        with request.urlopen(req, timeout=20) as resp:
            op_loc = resp.headers.get("Operation-Location")
            if not op_loc:
                return json.loads(resp.read().decode("utf-8"))
    except error.HTTPError as exc:
        print(
            f"[INFO] Direct Content Understanding preview API returned HTTP {exc.code}. "
            "If East US requires a dedicated CU preview region (e.g., westus/swedencentral), "
            "see modules/07-content-understanding/README.md. Falling back to Foundry structured extraction comparison."
        )
        return None

    for _ in range(15):
        time.sleep(2)
        poll_req = request.Request(op_loc, headers={"Authorization": f"Bearer {token}"})
        with request.urlopen(poll_req, timeout=20) as poll_resp:
            body = json.loads(poll_resp.read().decode("utf-8"))
            if body.get("status", "").lower() in {"succeeded", "failed"}:
                return body
    return None


def main() -> None:
    cred = DefaultAzureCredential()
    cu_ep = get_config("CONTENT_UNDERSTANDING_ENDPOINT", "07-content-understanding", "content_understanding_endpoint")
    foundry_v1 = get_config("FOUNDRY_OPENAI_V1_ENDPOINT", "01-foundry-and-models", "openai_v1_endpoint")
    model = get_config("FOUNDRY_MODEL", "01-foundry-and-models", "primary_deployment_name")

    invoice_path = ROOT_DIR / "assets" / "sample-data" / "sample-invoice.txt"
    invoice_text = invoice_path.read_text(encoding="utf-8")

    print(f"=== 1. Azure Content Understanding API Check ({cu_ep}) ===")
    cu_result = try_content_understanding_api(cu_ep, cred, invoice_text.encode("utf-8"))
    if cu_result:
        print(json.dumps(cu_result, indent=2)[:1500])

    print("\n=== 2. Dual Output Extraction (Structured JSON + RAG Markdown) ===")
    client = OpenAI(base_url=foundry_v1, api_key=get_bearer_token_provider(cred, "https://ai.azure.com/.default"))
    resp = client.responses.create(
        model=model,
        instructions=(
            "Extract invoice data into valid JSON with keys: vendor, invoice_number, invoice_date, "
            "due_date, line_items (array of {description, qty, unit_price, total}), total_amount, currency, "
            "and markdown_summary (clean Markdown table for RAG indexing). Return ONLY raw JSON."
        ),
        input=invoice_text,
    )
    print(resp.output_text)


if __name__ == "__main__":
    main()
