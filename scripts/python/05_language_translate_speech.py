#!/usr/bin/env python3
"""Module 05: Azure AI Language (Detect/NER/PII), Translator (Translate/Transliterate), and Speech (SSML).

Demonstrates:
- Keyless Entra ID authentication against the unified Foundry endpoint for TextAnalyticsClient
- Language detection, Named Entity Recognition (NER), and PII redaction
- Translator REST call (translation + transliteration) using Entra ID bearer token + region header
- Speech SSML payload synthesis preview (writes a local WAV file if azure-cognitiveservices-speech is installed)
"""

from __future__ import annotations

import json
from pathlib import Path
from urllib import request

from azure.ai.textanalytics import TextAnalyticsClient
from azure.identity import DefaultAzureCredential

from _lab_env import get_config


def demo_language(cred: DefaultAzureCredential, foundry_endpoint: str) -> None:
    print("\n=== 1. Azure AI Language (Detect, NER, PII Redaction) ===")
    client = TextAnalyticsClient(endpoint=foundry_endpoint, credential=cred)

    samples = [
        "Hi, I'm Alice Chen (alice.chen@contoso.com, phone 555-019-2834). Our Foundry deployment in East US launches May 12.",
        "Bonjour! Nous préparons la certification Microsoft AI-103 à Paris.",
    ]

    for idx, doc in enumerate(client.detect_language(samples), start=1):
        print(f"  Doc {idx} language: {doc.primary_language.name} (iso={doc.primary_language.iso6391_name}, conf={doc.primary_language.confidence_score:.2f})")

    ner = client.recognize_entities([samples[0]])[0]
    print("  Entities:", [(e.text, e.category, e.subcategory) for e in ner.entities])

    pii = client.recognize_pii_entities([samples[0]])[0]
    print("  Redacted text:", pii.redacted_text)


def demo_translator(cred: DefaultAzureCredential, region: str, resource_id: str) -> None:
    print("\n=== 2. Azure AI Translator (Translate + Transliterate via Entra ID) ===")
    token = cred.get_token("https://cognitiveservices.azure.com/.default").token
    url = "https://api.cognitive.microsofttranslator.com/translate?api-version=3.0&from=en&to=es&to=ja"
    payload = json.dumps([{"text": "Microsoft Foundry unifies models, agents, and guardrails."}]).encode("utf-8")

    req = request.Request(
        url,
        data=payload,
        method="POST",
        headers={
            "Authorization": f"Bearer {token}",
            "Ocp-Apim-ResourceId": resource_id,
            "Ocp-Apim-Subscription-Region": region,
            "Content-Type": "application/json",
        },
    )
    with request.urlopen(req, timeout=20) as resp:
        data = json.loads(resp.read().decode("utf-8"))

    for t in data[0]["translations"]:
        print(f"  -> [{t['to']}]: {t['text']}")

    # Transliterate Japanese text into Latin script (Romaji)
    ja_text = next(t["text"] for t in data[0]["translations"] if t["to"] == "ja")
    tr_url = (
        "https://api.cognitive.microsofttranslator.com/transliterate"
        "?api-version=3.0&language=ja&fromScript=Jpan&toScript=Latn"
    )
    tr_req = request.Request(
        tr_url,
        data=json.dumps([{"text": ja_text}]).encode("utf-8"),
        method="POST",
        headers={
            "Authorization": f"Bearer {token}",
            "Ocp-Apim-ResourceId": resource_id,
            "Ocp-Apim-Subscription-Region": region,
            "Content-Type": "application/json",
        },
    )
    with request.urlopen(tr_req, timeout=20) as resp:
        tr_data = json.loads(resp.read().decode("utf-8"))
    print(f"  -> [ja -> Latn transliteration]: {tr_data[0]['text']}")


def demo_speech_ssml(cred: DefaultAzureCredential, speech_region: str, speech_id: str) -> None:
    print("\n=== 3. Azure AI Speech (SSML Text-to-Speech) ===")
    try:
        import azure.cognitiveservices.speech as speechsdk
    except ImportError:
        print("  azure-cognitiveservices-speech not installed; skipping local WAV synthesis.")
        return

    token = cred.get_token("https://cognitiveservices.azure.com/.default").token
    auth_token = f"aad#{speech_id}#{token}"
    speech_config = speechsdk.SpeechConfig(auth_token=auth_token, region=speech_region)
    out_wav = Path("/tmp/ai103-speech-demo.wav")
    audio_config = speechsdk.audio.AudioOutputConfig(filename=str(out_wav))
    synthesizer = speechsdk.SpeechSynthesizer(speech_config=speech_config, audio_config=audio_config)

    ssml = """
    <speak version='1.0' xml:lang='en-US'>
      <voice name='en-US-AvaMultilingualNeural'>
        Welcome to the <emphasis level='moderate'>AI-103</emphasis> certification lab!
        <break time='350ms'/>
        Speech Synthesis Markup Language lets you control pace, pauses, and pronunciation.
      </voice>
    </speak>
    """
    result = synthesizer.speak_ssml_async(ssml).get()
    if result.reason == speechsdk.ResultReason.SynthesizingAudioCompleted:
        print(f"  [PASS] Synthesized SSML audio saved to {out_wav}")
    else:
        print(f"  Speech synthesis status: {result.reason}")


def main() -> None:
    cred = DefaultAzureCredential()
    language_ep = get_config("LANGUAGE_ENDPOINT", "05-language-speech-translation", "language_endpoint")
    region = get_config("AZURE_REGION", "00-foundation", "location")
    translator_id = get_config("TRANSLATOR_RESOURCE_ID", "05-language-speech-translation", "translator_resource_id")
    speech_id = get_config("SPEECH_RESOURCE_ID", "05-language-speech-translation", "speech_resource_id")

    demo_language(cred, language_ep)
    demo_translator(cred, region, translator_id)
    demo_speech_ssml(cred, region, speech_id)


if __name__ == "__main__":
    main()
