---
name: exa
description: Search the web, find similar content, extract page contents, and get AI-powered answers using the Exa.ai API.
homepage: https://exa.ai
metadata:
  {
    "openclaw":
      {
        "emoji": "🔍",
        "requires": { "bins": ["curl"], "env": ["EXA_API_KEY"] },
        "install": [],
      },
  }
---

# Exa.ai — Web Search & Research

Powerful semantic search, content extraction, and AI-powered answers via the Exa API.

## When to use (trigger phrases)

- "research this company"
- "find similar pages/companies to..."
- "what's the latest news about..."
- "get the contents of this URL"
- "find companies like..."
- "any recent funding/hiring news for..."
- "competitive intelligence on..."
- "answer this with web sources"
- Any time you need real-time web context beyond what `web_search` provides (semantic search, content extraction, structured answers)

## Requirements

- `EXA_API_KEY` environment variable must be set
- `curl` (standard on all systems)
- `jq` recommended for pretty output (falls back to raw JSON)

## Quick start

```bash
# Search
skills/exa/exa.sh search "AI startups in healthcare" --num 5 --text

# Find similar sites
skills/exa/exa.sh similar "https://stripe.com" --num 10 --text

# Get page contents
skills/exa/exa.sh contents "https://example.com" --text --summary

# AI-powered answer with sources
skills/exa/exa.sh answer "What is Acme Corp's latest funding round?"
```

## Commands

### search — Semantic web search

```bash
exa.sh search "query" [options]
  --type auto|neural|fast|deep|instant   # Search type (default: auto)
  --category company|research paper|news|tweet|personal site|financial report|people
  --num N                                 # Number of results (max 100, default 10)
  --domains "d1.com,d2.com"              # Only include these domains
  --exclude-domains "d1.com"             # Exclude these domains
  --after "2024-01-01"                   # Published after (ISO 8601)
  --before "2025-01-01"                  # Published before (ISO 8601)
  --include-text "keyword"               # Must contain this text
  --exclude-text "keyword"               # Must not contain this text
  --text                                  # Include full text content
  --highlights                            # Include highlighted excerpts
```

### similar — Find similar pages

```bash
exa.sh similar "https://url.com" [options]
  --num N        # Number of results
  --text         # Include text content
  --highlights   # Include highlights
  --domains, --after, --before, --include-text, --exclude-text also supported
```

### contents — Extract page contents

```bash
exa.sh contents "url1" "url2" ... [options]
  --text         # Include full text
  --highlights   # Include highlights
  --summary      # Include AI summary
```

### answer — AI-powered answer with web sources

```bash
exa.sh answer "question" [options]
  --text         # Include source text
  --stream       # Stream the response
```

## Sales & Research Examples

### Research a prospect company
```bash
exa.sh search "Acme Corp funding hiring news" --category company --after "2024-06-01" --text --num 5
```

### Find competitor mentions
```bash
exa.sh search "CompetitorName product launch OR announcement" --category news --after "2024-01-01" --num 10 --text
```

### Find companies similar to a prospect
```bash
exa.sh similar "https://acmecorp.com" --category company --num 10 --text
```

### Get intel from a company's website
```bash
exa.sh contents "https://acmecorp.com/about" "https://acmecorp.com/blog" --text --summary
```

### Quick answer about a company
```bash
exa.sh answer "What does Acme Corp do and who are their main competitors?" --text
```

### Industry research
```bash
exa.sh search "enterprise SaaS trends 2025" --category research paper --num 10 --text --highlights
```

### Find decision makers
```bash
exa.sh search "VP of Engineering at Acme Corp" --category people --num 5 --text
```
