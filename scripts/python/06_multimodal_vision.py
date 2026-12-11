#!/usr/bin/env python3
"""Module 06: Multimodal Vision Analysis (Responses API) and Optional Image Generation.

Demonstrates:
- Sending a base64-encoded image to gpt-4o-mini via the Foundry Responses API (input_image + input_text)
- Extracting structured visual JSON from an image without building custom CV training pipelines
- Optional image generation call if `deploy_image_gen = true` in Module 06
"""

from __future__ import annotations

import base64
import struct
import zlib
from pathlib import Path

from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from openai import OpenAI

from _lab_env import get_config


def make_demo_png() -> bytes:
    """Create a tiny valid 64x64 blue/gold color-block PNG in pure Python (no Pillow required)."""
    width, height = 64, 64
    rows = []
    for y in range(height):
        row = bytearray([0])  # filter type 0
        for x in range(width):
            if y < height // 2:
                row.extend((0, 120, 212))  # Azure blue top half
            else:
                row.extend((255, 185, 0))  # Gold bottom half
        rows.append(bytes(row))
    raw = b"".join(rows)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack("!IIBBBBB", width, height, 8, 2, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")


def main() -> None:
    endpoint = get_config("FOUNDRY_OPENAI_V1_ENDPOINT", "01-foundry-and-models", "openai_v1_endpoint")
    model = get_config("FOUNDRY_MODEL", "01-foundry-and-models", "primary_deployment_name")
    vision_ep = get_config("VISION_ENDPOINT", "06-multimodal-vision-media", "vision_endpoint", required=False)
    image_model = get_config(
        "IMAGE_GEN_DEPLOYMENT", "06-multimodal-vision-media", "image_generation_deployment_name", required=False
    )

    if vision_ep:
        print(f"Dedicated Azure AI Vision endpoint: {vision_ep}")

    token_provider = get_bearer_token_provider(DefaultAzureCredential(), "https://ai.azure.com/.default")
    client = OpenAI(base_url=endpoint, api_key=token_provider)

    png_bytes = make_demo_png()
    b64 = base64.b64encode(png_bytes).decode("ascii")
    data_uri = f"data:image/png;base64,{b64}"

    print(f"=== 1. Multimodal Vision Inspection ({model}) ===")
    resp = client.responses.create(
        model=model,
        input=[
            {
                "role": "user",
                "content": [
                    {
                        "type": "input_text",
                        "text": "Describe the geometric layout and dominant colors in this image in 2 concise sentences.",
                    },
                    {"type": "input_image", "image_url": data_uri},
                ],
            }
        ],
    )
    print(resp.output_text)

    if image_model:
        print(f"\n=== 2. Generative Image Creation ({image_model}) ===")
        img = client.images.generate(
            model=image_model,
            prompt="Minimalist architectural diagram icon of a cloud AI hub in Azure blue and white, flat vector style",
            size="1024x1024",
            response_format="b64_json",
        )
        out_path = Path("/tmp/ai103-generated-image.png")
        out_path.write_bytes(base64.b64decode(img.data[0].b64_json))
        print(f"[PASS] Generated image saved to {out_path}")
    else:
        print(
            "\nImage generation deployment is disabled (enable_image_generation = false). "
            "Set enable_image_generation = true in modules/06-multimodal-vision-media/terraform.tfvars to test dall-e-3 / gpt-image-1."
        )


if __name__ == "__main__":
    main()
