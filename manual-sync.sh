#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/.env"

if [[ ! -f "${ENV_FILE}" ]]; then
  echo "Error: ${ENV_FILE} not found. Copy .env.example to .env and fill in your values." >&2
  exit 1
fi

set -a
# shellcheck source=/dev/null
source "${ENV_FILE}"
set +a

: "${ACTUAL_SERVER_PASSWORD:?ACTUAL_SERVER_PASSWORD is required in .env}"
: "${ACTUAL_BUDGET_SYNC_ID:?ACTUAL_BUDGET_SYNC_ID is required in .env}"

docker run --rm -it \
  --name actualbudget-backup-manual \
  --network host \
  -v "${SCRIPT_DIR}/actualbudget-rclone-data:/config" \
  -e ACTUAL_BUDGET_URL="${ACTUAL_MANUAL_SYNC_URL:-http://127.0.0.1:5006}" \
  -e ACTUAL_BUDGET_PASSWORD="${ACTUAL_SERVER_PASSWORD}" \
  -e ACTUAL_BUDGET_SYNC_ID="${ACTUAL_BUDGET_SYNC_ID}" \
  -e RCLONE_GLOBAL_FLAG="--config /config/rclone/rclone.conf" \
  -e RCLONE_REMOTE_NAME="${RCLONE_REMOTE_NAME:-ActualBudgetBackup}" \
  -e RCLONE_REMOTE_DIR="${RCLONE_REMOTE_DIR:-/actualbudget-backup}" \
  -e TIMEZONE="${TIMEZONE:-Asia/Bangkok}" \
  rodriguestiago0/actualbudget-backup:v1.0.8
