import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv
from google import genai
from google.genai import types

load_dotenv(encoding="utf-8-sig")
client = genai.Client()  # reads GEMINI_API_KEY

# 1. One chunk per non-empty line
chunks = []
for path in Path("docs").glob("*.txt"):
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        if line.strip():
            chunks.append((path.name, line.strip()))

if not chunks:
    raise SystemExit("No text found in the docs folder")

# 2. Embed all chunks in one request
result = client.models.embed_content(
    model="gemini-embedding-001",
    contents=[text for _, text in chunks],
    config=types.EmbedContentConfig(
        task_type="RETRIEVAL_DOCUMENT",
        output_dimensionality=768,
    ),
)

# 3. Replace old chunks in one transaction
with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
    conn.execute("DELETE FROM doc_chunks")
    for (source, text), emb in zip(chunks, result.embeddings):
        conn.execute(
            "INSERT INTO doc_chunks (source, content, embedding) "
            "VALUES (%s, %s, %s::vector)",
            (source, text, str(emb.values)),
        )

print(f"Saved {len(chunks)} chunks")
