# Module 06: Multimodal Vision & Media Generation

Deploys:
- Dedicated resource group (`rg-certlab-06-vision-<suffix>`)
- Dedicated Azure AI Vision (`ComputerVision`, `S1`) with `Cognitive Services User` RBAC
- Private Azure Storage Account + `vision-media` container with Entra RBAC for visual inputs and outputs
- Image generation deployment (`dall-e-3`, `3.0`, `Standard`, `enable_image_generation = true` by default)
- Uses Module 01's multimodal model (`gpt-4o`) alongside dedicated Azure AI Vision for image captioning, accessibility alt-text, visual Q&A, and indirect visual prompt-injection checks

## Companion Script

- `scripts/python/06_multimodal_vision.py` — Generates a synthetic local PNG diagram (no external downloads required), sends it via the Responses API `input_image` payload for captions, WCAG alt-text, visual Q&A, and visual prompt-injection testing, and optionally runs `client.images.generate` when enabled.
