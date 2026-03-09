# 🔍 Exa Search Skill

A powerful web search and research skill for [OpenClaw](https://openclaw.ai) agents — powered by [Exa.ai](https://exa.ai).

Gives your agent semantic web search, content extraction, similar page discovery, and AI-powered answers with citations. Perfect for sales research, competitive intelligence, prospect enrichment, and real-time web context.

## Features

- **Semantic Search** — Find results by meaning, not just keywords
- **Similar Pages** — "Find companies like this one"
- **Content Extraction** — Pull full text, highlights, or AI summaries from any URL
- **AI Answers** — Ask questions, get sourced answers from the web
- **Category Filters** — Scope to companies, news, research papers, tweets, people, and more
- **Date Filtering** — Only get recent results
- **Domain Include/Exclude** — Target or avoid specific sites

## Installation

### Via OpenClaw CLI

```bash
# From the skill directory
openclaw skill install /path/to/exa-search-skill
```

### Manual

Copy the `SKILL.md` and `scripts/` folder into your OpenClaw workspace:

```
~/.openclaw/workspace/skills/exa/
├── SKILL.md
└── scripts/
    └── exa.sh
```

## Setup

1. Get an API key from [exa.ai](https://exa.ai)
2. Set the environment variable:

```bash
export EXA_API_KEY="your-key-here"
```

Or add it to your OpenClaw config:

```json
{
  "env": {
    "vars": {
      "EXA_API_KEY": "your-key-here"
    }
  }
}
```

## Usage

### Search the web
```bash
scripts/exa.sh search "AI startups in healthcare" --num 5 --text
```

### Find similar companies
```bash
scripts/exa.sh similar "https://stripe.com" --num 10 --text
```

### Extract page contents
```bash
scripts/exa.sh contents "https://example.com/about" --text --summary
```

### AI-powered answers
```bash
scripts/exa.sh answer "What is Acme Corp's latest funding round?" --text
```

## Sales & Research Examples

| Use Case | Command |
|----------|---------|
| Research a prospect | `exa.sh search "Acme Corp funding hiring news" --category company --after "2024-06-01" --text` |
| Find competitors | `exa.sh similar "https://competitor.com" --category company --num 10 --text` |
| Get company intel | `exa.sh contents "https://acme.com/about" "https://acme.com/blog" --text --summary` |
| Find decision makers | `exa.sh search "VP of Engineering at Acme Corp" --category people --num 5 --text` |
| Industry research | `exa.sh search "enterprise SaaS trends 2025" --category research paper --num 10 --text` |
| Quick answer | `exa.sh answer "Who are Datadog's main competitors?" --text` |

## Command Reference

### `search`
Semantic web search with filters.

| Flag | Description | Default |
|------|-------------|---------|
| `--type` | `auto\|neural\|fast\|deep\|instant` | `auto` |
| `--category` | `company\|news\|research paper\|tweet\|people\|...` | — |
| `--num` | Number of results (max 100) | `10` |
| `--domains` | Comma-separated domains to include | — |
| `--exclude-domains` | Comma-separated domains to exclude | — |
| `--after` | Published after (ISO date) | — |
| `--before` | Published before (ISO date) | — |
| `--include-text` | Must contain this text | — |
| `--exclude-text` | Must not contain this text | — |
| `--text` | Include full text content | `false` |
| `--highlights` | Include highlighted excerpts | `false` |

### `similar`
Find pages similar to a given URL.

| Flag | Description | Default |
|------|-------------|---------|
| `--num` | Number of results | `10` |
| `--text` | Include text content | `false` |
| `--highlights` | Include highlights | `false` |
| `--domains`, `--after`, `--before`, `--include-text`, `--exclude-text` | Same as search | — |

### `contents`
Extract content from one or more URLs.

| Flag | Description | Default |
|------|-------------|---------|
| `--text` | Include full text | `false` |
| `--highlights` | Include highlights | `false` |
| `--summary` | Include AI summary | `false` |

### `answer`
AI-powered answer with web sources.

| Flag | Description | Default |
|------|-------------|---------|
| `--text` | Include source text | `false` |
| `--stream` | Stream the response | `false` |

## Requirements

- `curl` (standard on all systems)
- `jq` (recommended for pretty output, falls back to raw JSON)
- `EXA_API_KEY` environment variable

## License

MIT

## Credits

Built by [Nick Muldrow](https://github.com/Nick5893) • Powered by [Exa.ai](https://exa.ai) • Made for [OpenClaw](https://openclaw.ai)
