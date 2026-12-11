# Module 05: Language, Speech & Translation

Deploys:
- Dedicated resource group (`rg-certlab-05-textspeech-<suffix>`)
- Dedicated Azure AI Language (`TextAnalytics`, `S` pay-as-you-go by default; `F0` supported) with `Cognitive Services User` RBAC
- Azure AI Speech (`SpeechServices`, `S0` pay-as-you-go by default; `F0` supported) with `Cognitive Services Speech User` RBAC
- Azure AI Translator (`TextTranslation`, `S1` regional `eastus` by default for Entra ID auth, or `global`) with `Cognitive Services User` RBAC

## Companion Script

- `scripts/python/05_language_translate_speech.py` — Runs Language Detection, NER, and PII Redaction via `TextAnalyticsClient`, translates and transliterates text via Azure Translator, and performs a TTS -> WAV -> STT round-trip using the Speech SDK.
