# shellcheck shell=bash
# The release scripts only need the Cloudflare account id. The old Worker/KV
# deployment helpers were removed with the original site and market; the public
# tree's wrangler.jsonc is only an R2 bucket placeholder.

ACCOUNT_FILE=${CF_ACCOUNT_ID_FILE:-$HOME/keys/dshgo-cloudflare-account-id}

# wrangler.jsonc as JSON: comments and trailing commas dropped.
wrangler_json() {
  python3 - <<'PY'
import json, re, sys
text = open("wrangler.jsonc", encoding="utf-8").read()
text = re.sub(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/', lambda m: m.group(0) if m.group(0).startswith('"') else "", text, flags=re.S)
json.dump(json.loads(re.sub(r",(\s*[}\]])", r"\1", text)), sys.stdout)
PY
}

cf_id() { # VALUE FILE JQ-PATH: VALUE, else FILE's content, else that value in wrangler.jsonc
  if [[ -n "$1" ]]; then printf '%s' "$1"
  elif [[ -r "$2" ]]; then tr -d '[:space:]' <"$2"
  else wrangler_json | jq -r "$3 // empty"
  fi
}
ACCOUNT=$(cf_id "${CF_ACCOUNT_ID:-}" "$ACCOUNT_FILE" .account_id)

# 32 hex digits, and not the placeholder.
real_id() { [[ "$1" =~ ^[0-9a-f]{32}$ && "$1" != 00000000000000000000000000000000 ]]; }

