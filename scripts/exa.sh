#!/usr/bin/env bash
set -euo pipefail

# Exa.ai CLI wrapper
# Usage: exa.sh <command> [args] [options]

BASE_URL="https://api.exa.ai"

if [[ -z "${EXA_API_KEY:-}" ]]; then
  echo "Error: EXA_API_KEY environment variable is not set" >&2
  exit 1
fi

# --- Helpers ---

json_output() {
  if command -v jq &>/dev/null; then
    jq .
  else
    cat
  fi
}

api_call() {
  local endpoint="$1"
  local payload="$2"
  local response
  local http_code

  response=$(curl -s -w "\n%{http_code}" -X POST "${BASE_URL}${endpoint}" \
    -H "Content-Type: application/json" \
    -H "x-api-key: ${EXA_API_KEY}" \
    -d "$payload" 2>&1)

  http_code=$(echo "$response" | tail -1)
  local body
  body=$(echo "$response" | sed '$d')

  if [[ "$http_code" -ge 400 ]]; then
    echo "Error (HTTP $http_code):" >&2
    echo "$body" | json_output >&2
    exit 1
  fi

  echo "$body" | json_output
}

# --- Build JSON helpers ---

# Builds contents sub-object from flags
build_contents() {
  local text="$1" highlights="$2" summary="${3:-false}"
  local parts=()
  [[ "$text" == "true" ]] && parts+=("\"text\":true")
  [[ "$highlights" == "true" ]] && parts+=("\"highlights\":true")
  [[ "$summary" == "true" ]] && parts+=("\"summary\":true")
  if [[ ${#parts[@]} -gt 0 ]]; then
    echo ",\"contents\":{$(IFS=,; echo "${parts[*]}")}"
  fi
}

# --- Commands ---

cmd_search() {
  local query="" type="auto" category="" num=10 domains="" exclude_domains=""
  local after="" before="" include_text="" exclude_text=""
  local text=false highlights=false

  # First positional arg is query
  [[ $# -gt 0 && "${1:0:2}" != "--" ]] && { query="$1"; shift; }

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --type) type="$2"; shift 2;;
      --category) category="$2"; shift 2;;
      --num) num="$2"; shift 2;;
      --domains) domains="$2"; shift 2;;
      --exclude-domains) exclude_domains="$2"; shift 2;;
      --after) after="$2"; shift 2;;
      --before) before="$2"; shift 2;;
      --include-text) include_text="$2"; shift 2;;
      --exclude-text) exclude_text="$2"; shift 2;;
      --text) text=true; shift;;
      --highlights) highlights=true; shift;;
      *) echo "Unknown option: $1" >&2; exit 1;;
    esac
  done

  if [[ -z "$query" ]]; then
    echo "Usage: exa.sh search \"query\" [options]" >&2
    exit 1
  fi

  local payload="{\"query\":$(printf '%s' "$query" | jq -Rs .),\"type\":\"$type\",\"numResults\":$num"
  [[ -n "$category" ]] && payload+=",\"category\":\"$category\""
  [[ -n "$domains" ]] && payload+=",\"includeDomains\":[$(echo "$domains" | sed 's/,/","/g; s/^/"/; s/$/"/' )]"
  [[ -n "$exclude_domains" ]] && payload+=",\"excludeDomains\":[$(echo "$exclude_domains" | sed 's/,/","/g; s/^/"/; s/$/"/' )]"
  [[ -n "$after" ]] && payload+=",\"startPublishedDate\":\"${after}T00:00:00.000Z\""
  [[ -n "$before" ]] && payload+=",\"endPublishedDate\":\"${before}T00:00:00.000Z\""
  [[ -n "$include_text" ]] && payload+=",\"includeText\":[$(printf '%s' "$include_text" | jq -Rs .)]"
  [[ -n "$exclude_text" ]] && payload+=",\"excludeText\":[$(printf '%s' "$exclude_text" | jq -Rs .)]"
  payload+="$(build_contents "$text" "$highlights")"
  payload+="}"

  api_call "/search" "$payload"
}

cmd_similar() {
  local url="" num=10 text=false highlights=false
  local domains="" after="" before="" include_text="" exclude_text=""

  [[ $# -gt 0 && "${1:0:2}" != "--" ]] && { url="$1"; shift; }

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --num) num="$2"; shift 2;;
      --text) text=true; shift;;
      --highlights) highlights=true; shift;;
      --domains) domains="$2"; shift 2;;
      --after) after="$2"; shift 2;;
      --before) before="$2"; shift 2;;
      --include-text) include_text="$2"; shift 2;;
      --exclude-text) exclude_text="$2"; shift 2;;
      *) echo "Unknown option: $1" >&2; exit 1;;
    esac
  done

  if [[ -z "$url" ]]; then
    echo "Usage: exa.sh similar \"https://url.com\" [options]" >&2
    exit 1
  fi

  local payload="{\"url\":$(printf '%s' "$url" | jq -Rs .),\"numResults\":$num"
  [[ -n "$domains" ]] && payload+=",\"includeDomains\":[$(echo "$domains" | sed 's/,/","/g; s/^/"/; s/$/"/' )]"
  [[ -n "$after" ]] && payload+=",\"startPublishedDate\":\"${after}T00:00:00.000Z\""
  [[ -n "$before" ]] && payload+=",\"endPublishedDate\":\"${before}T00:00:00.000Z\""
  [[ -n "$include_text" ]] && payload+=",\"includeText\":[$(printf '%s' "$include_text" | jq -Rs .)]"
  [[ -n "$exclude_text" ]] && payload+=",\"excludeText\":[$(printf '%s' "$exclude_text" | jq -Rs .)]"
  payload+="$(build_contents "$text" "$highlights")"
  payload+="}"

  api_call "/findSimilar" "$payload"
}

cmd_contents() {
  local urls=() text=false highlights=false summary=false

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --text) text=true; shift;;
      --highlights) highlights=true; shift;;
      --summary) summary=true; shift;;
      *) urls+=("$1"); shift;;
    esac
  done

  if [[ ${#urls[@]} -eq 0 ]]; then
    echo "Usage: exa.sh contents \"url1\" \"url2\" [--text] [--highlights] [--summary]" >&2
    exit 1
  fi

  local url_json="["
  for i in "${!urls[@]}"; do
    [[ $i -gt 0 ]] && url_json+=","
    url_json+="$(printf '%s' "${urls[$i]}" | jq -Rs .)"
  done
  url_json+="]"

  local payload="{\"urls\":$url_json"
  [[ "$text" == "true" ]] && payload+=",\"text\":true"
  [[ "$highlights" == "true" ]] && payload+=",\"highlights\":true"
  [[ "$summary" == "true" ]] && payload+=",\"summary\":true"
  payload+="}"

  api_call "/contents" "$payload"
}

cmd_answer() {
  local query="" text=false stream=false

  [[ $# -gt 0 && "${1:0:2}" != "--" ]] && { query="$1"; shift; }

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --text) text=true; shift;;
      --stream) stream=true; shift;;
      *) echo "Unknown option: $1" >&2; exit 1;;
    esac
  done

  if [[ -z "$query" ]]; then
    echo "Usage: exa.sh answer \"question\" [--text] [--stream]" >&2
    exit 1
  fi

  local payload="{\"query\":$(printf '%s' "$query" | jq -Rs .)"
  [[ "$text" == "true" ]] && payload+=",\"text\":true"
  [[ "$stream" == "true" ]] && payload+=",\"stream\":true"
  payload+="}"

  if [[ "$stream" == "true" ]]; then
    curl -s -N -X POST "${BASE_URL}/answer" \
      -H "Content-Type: application/json" \
      -H "x-api-key: ${EXA_API_KEY}" \
      -d "$payload"
  else
    api_call "/answer" "$payload"
  fi
}

# --- Main ---

if [[ $# -eq 0 ]]; then
  echo "Usage: exa.sh <command> [args]"
  echo "Commands: search, similar, contents, answer"
  exit 1
fi

command="$1"; shift
case "$command" in
  search)   cmd_search "$@";;
  similar)  cmd_similar "$@";;
  contents) cmd_contents "$@";;
  answer)   cmd_answer "$@";;
  *)        echo "Unknown command: $command. Use: search, similar, contents, answer" >&2; exit 1;;
esac
