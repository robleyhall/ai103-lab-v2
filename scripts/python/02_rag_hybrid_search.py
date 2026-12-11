#!/usr/bin/env python3
"""Module 02: End-to-End RAG with Azure AI Search (Lexical, Vector, Hybrid + Semantic Reranking).

Demonstrates:
- Generating embeddings via Foundry deployment `text-embedding-3-small`
- Creating an Azure AI Search index with vector search (HNSW) and semantic configuration
- Uploading chunked Contoso AI Policy sections from assets/sample-data/contoso-ai-policy.md
- Comparing Lexical vs. Vector vs. Hybrid+Semantic retrieval results
- Grounding a Foundry Responses API call with retrieved chunks and mandatory citations
"""

from __future__ import annotations

from pathlib import Path

from azure.core.credentials import AzureKeyCredential
from azure.identity import DefaultAzureCredential, get_bearer_token_provider
from azure.search.documents import SearchClient
from azure.search.documents.indexes import SearchIndexClient
from azure.search.documents.indexes.models import (
    HnswAlgorithmConfiguration,
    SearchField,
    SearchFieldDataType,
    SearchIndex,
    SearchableField,
    SemanticConfiguration,
    SemanticField,
    SemanticPrioritizedFields,
    SemanticSearch,
    SimpleField,
    VectorSearch,
    VectorSearchProfile,
)
from azure.search.documents.models import VectorizedQuery
from openai import OpenAI

from _lab_env import ROOT_DIR, get_config

INDEX_NAME = "contoso-ai-policy-idx"


def chunk_markdown(path: Path) -> list[dict[str, str]]:
    text = path.read_text(encoding="utf-8")
    sections = [s.strip() for s in text.split("\n## ") if s.strip()]
    chunks = []
    for i, sec in enumerate(sections, start=1):
        lines = sec.splitlines()
        title = lines[0].lstrip("# ").strip()
        body = "\n".join(lines[1:]).strip() or title
        chunks.append({"id": f"chunk-{i}", "title": title, "content": body})
    return chunks


def ensure_index(index_client: SearchIndexClient) -> None:
    fields = [
        SimpleField(name="id", type=SearchFieldDataType.String, key=True),
        SearchableField(name="title", type=SearchFieldDataType.String),
        SearchableField(name="content", type=SearchFieldDataType.String),
        SearchField(
            name="content_vector",
            type=SearchFieldDataType.Collection(SearchFieldDataType.Single),
            searchable=True,
            vector_search_dimensions=1536,
            vector_search_profile_name="hnsw-profile",
        ),
    ]
    vector_search = VectorSearch(
        algorithms=[HnswAlgorithmConfiguration(name="hnsw-algo")],
        profiles=[VectorSearchProfile(name="hnsw-profile", algorithm_configuration_name="hnsw-algo")],
    )
    semantic_search = SemanticSearch(
        configurations=[
            SemanticConfiguration(
                name="policy-semantic-config",
                prioritized_fields=SemanticPrioritizedFields(
                    title_field=SemanticField(field_name="title"),
                    content_fields=[SemanticField(field_name="content")],
                ),
            )
        ]
    )
    index = SearchIndex(
        name=INDEX_NAME,
        fields=fields,
        vector_search=vector_search,
        semantic_search=semantic_search,
    )
    index_client.create_or_update_index(index)


def main() -> None:
    cred = DefaultAzureCredential()
    foundry_ep = get_config("FOUNDRY_OPENAI_V1_ENDPOINT", "01-foundry-and-models", "openai_v1_endpoint")
    chat_model = get_config("FOUNDRY_MODEL", "01-foundry-and-models", "primary_deployment_name")
    embed_model = get_config("EMBEDDING_MODEL", "02-retrieval-and-grounding", "embedding_deployment_name")
    search_ep = get_config("SEARCH_ENDPOINT", "02-retrieval-and-grounding", "search_endpoint")

    oai = OpenAI(base_url=foundry_ep, api_key=get_bearer_token_provider(cred, "https://ai.azure.com/.default"))
    index_client = SearchIndexClient(endpoint=search_ep, credential=cred)
    search_client = SearchClient(endpoint=search_ep, index_name=INDEX_NAME, credential=cred)

    print(f"Ensuring Azure AI Search index '{INDEX_NAME}' on {search_ep}...")
    ensure_index(index_client)

    chunks = chunk_markdown(ROOT_DIR / "assets" / "sample-data" / "contoso-ai-policy.md")
    for doc in chunks:
        emb = oai.embeddings.create(model=embed_model, input=f"{doc['title']}\n{doc['content']}")
        doc["content_vector"] = emb.data[0].embedding

    search_client.upload_documents(documents=chunks)
    print(f"Uploaded {len(chunks)} chunked policy documents with 1536-dim embeddings.")

    question = "What deployment SKU is required for EU residency and how long are logs kept?"
    q_vec = oai.embeddings.create(model=embed_model, input=question).data[0].embedding

    print(f"\nQuery: {question}")

    print("\n--- 1. Lexical Search (BM25) ---")
    for r in search_client.search(search_text=question, top=2):
        print(f"  [{r['id']}] score={r['@search.score']:.4f} | {r['title']}")

    print("\n--- 2. Pure Vector Search (HNSW Cosine) ---")
    vq = VectorizedQuery(vector=q_vec, k_nearest_neighbors=2, fields="content_vector")
    for r in search_client.search(search_text=None, vector_queries=[vq], top=2):
        print(f"  [{r['id']}] score={r['@search.score']:.4f} | {r['title']}")

    print("\n--- 3. Hybrid + Semantic Reranking ---")
    hybrid_docs = list(
        search_client.search(
            search_text=question,
            vector_queries=[vq],
            query_type="semantic",
            semantic_configuration_name="policy-semantic-config",
            top=3,
        )
    )
    context_lines = []
    for r in hybrid_docs:
        reranker = r.get("@search.reranker_score")
        print(f"  [{r['id']}] score={r['@search.score']:.4f} reranker={reranker} | {r['title']}")
        context_lines.append(f"[{r['id']} - {r['title']}]\n{r['content']}")

    print("\n--- 4. Grounded Answer (Foundry Responses API) ---")
    grounded = oai.responses.create(
        model=chat_model,
        instructions=(
            "Answer ONLY using the provided Contoso policy excerpts. "
            "Cite chunk IDs like [chunk-2] for every factual claim. If the answer is missing, say so."
        ),
        input=f"Context:\n{chr(10).join(context_lines)}\n\nQuestion: {question}",
    )
    print(grounded.output_text)


if __name__ == "__main__":
    main()
