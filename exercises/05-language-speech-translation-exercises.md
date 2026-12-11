# Exercises — Module 05: Language, Speech & Translation

> **Exam Domain**: Implement text analysis solutions (10–15%)  
> **Video Reference**: `1:35:46` – `1:46:11` ([John Savill AI-103 Study Cram](https://www.youtube.com/watch?v=WK2BvjOYTCQ))

---

## 🟢 Guided Exercise: Run Language Analysis, Translation, Transliteration & Speech SSML

**Objective**: Deploy Speech + Translator alongside your Foundry endpoint and exercise all three services using Entra ID authentication.

1. Deploy and validate Module 05:
   ```bash
   ./scripts/deploy-module.sh 05-language-speech-translation
   ./scripts/validate/validate-05.sh
   ```
2. Run the combined Language, Translator, and Speech script:
   ```bash
   python3 scripts/python/05_language_translate_speech.py
   ```
3. **Verify**:
   - Language detection identifies English (`en`) and French (`fr`) with confidence scores.
   - NER extracts person, email, phone, location, and date entities.
   - PII redaction masks sensitive fields (`***`) in `redacted_text`.
   - Translator converts English → Spanish (`es`) and Japanese (`ja`), then **transliterates** the Japanese characters into Latin script (`Latn`).
   - Speech synthesizes SSML to `/tmp/ai103-speech-demo.wav`.

---

## 🟡 Exploratory Exercise: Compare Specialized Services vs. General LLMs

**Objective**: Understand when AI-103 expects a dedicated Azure AI Service vs. prompting a Frontier LLM.

1. Modify `samples` in `scripts/python/05_language_translate_speech.py` to include a mixed-language sentence and a fake SSN/credit-card-like pattern, then re-run PII redaction to see how Azure AI Language categorizes PII subcategories (`Email`, `PhoneNumber`, `Person`, etc.).
2. Open the SSML block in `scripts/python/05_language_translate_speech.py` and experiment with `<prosody rate="-15%" pitch="+5%">` and `<say-as interpret-as="characters">AI103</say-as>`.
3. Compare **Global** vs. **Regional** Translator endpoints:
   - Global endpoint: `https://api.cognitive.microsofttranslator.com` (requires `Ocp-Apim-Subscription-Region` header when using regional resources)
   - Regional endpoint: required when strict regional data processing or Private Link / VNet isolation is mandated.

---

## 🔴 Challenge Exercise: Select the Right Service & Auth Pattern

**Scenario**: A global call-center platform needs:
1. Real-time low-latency bidirectional voice conversation with a generative AI agent over WebSockets (handling interruptions naturally).
2. Deterministic scrubbing of customer emails, addresses, and phone numbers from support transcripts BEFORE sending text to an external analytics warehouse.
3. Translating 10,000 multi-page `.docx` manuals while preserving layout and formatting.

**Task**: Identify the exact Azure service/feature for each requirement and explain why you wouldn't just call `chat.completions` for #2 and #3.

<details>
<summary>Show Solution</summary>

1. **Voice Live API** (Foundry / Speech real-time multimodal audio) — provides ultra-low-latency bidirectional speech-to-speech streaming with turn detection and interruption handling, avoiding the latency penalty of chaining separate STT → LLM → TTS pipelines.
2. **Azure AI Language — PII Detection & Redaction** — purpose-built, predictable, low-cost, low-latency, auditable entity classification with exact character offsets and category filters (no hallucination risk or prompt-injection exposure).
3. **Azure AI Translator — Document Translation** (async batch over Azure Blob Storage) — preserves complex `.docx` / `.pdf` / `.xlsx` layout, tables, and formatting natively, whereas plain text translation or LLM calls strip formatting and risk token truncation.

</details>

---

## Scenario Exam Questions

1. **What is the difference between Translation and Transliteration in Azure AI Translator?**
   <details>
   <summary>Answer</summary>
   **Translation** converts meaning from one language to another (e.g., English → Japanese). **Transliteration** keeps the same language but converts characters from one writing script to another (e.g., Japanese Kanji/Kana `Jpan` → Latin alphabet `Latn`, or Arabic → Latin) so users can read pronunciation phonetically.
   </details>

2. **When calling a regional Azure AI Translator resource through the global endpoint (`api.cognitive.microsofttranslator.com`), what header is required alongside the credential/token?**
   <details>
   <summary>Answer</summary>
   `Ocp-Apim-Subscription-Region` (set to the Azure region of the Translator resource, such as `eastus`), plus `Ocp-Apim-ResourceId` when authenticating via Microsoft Entra ID bearer tokens.
   </details>
