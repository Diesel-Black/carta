#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "$REPO_ROOT/.env" ]]; then
  set -a
  source "$REPO_ROOT/.env"
  set +a
fi

export DB_HOST="${DB_HOST:-localhost}"
export DB_PORT="${DB_PORT:-5432}"
export DB_NAME="${DB_NAME:-carta}"
export DB_USER="${DB_USER:-carta_service}"
export DB_PASSWORD="${DB_PASSWORD:-replace_with_secure_password}"

if [[ -z "${OPENAI_API_KEY:-}" ]]; then
  echo "OPENAI_API_KEY is required to run the sample pipeline."
  exit 1
fi

cd "$REPO_ROOT"
./venv/bin/python - <<'PY'
from src.carta.pipeline import Pipeline

pipeline = Pipeline(store_to_database=True)
conversation_ids = pipeline.process_file("test_data.json", save_intermediates=False)
print(f"Stored {len(conversation_ids)} conversations: {conversation_ids}")
PY
