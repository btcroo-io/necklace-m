#!/usr/bin/env bash
set -euo pipefail

MINER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=h-manifest.conf
. "$MINER_DIR/h-manifest.conf"

if [[ ! -f "$CUSTOM_CONFIG_FILENAME" ]]; then
  echo "ERROR: Missing config file $CUSTOM_CONFIG_FILENAME" >&2
  exit 1
fi
# shellcheck disable=SC1090
. "$CUSTOM_CONFIG_FILENAME"

mkdir -p "$CUSTOM_LOG_BASEDIR"
LOG_FILE="${CUSTOM_LOG_BASEDIR}/${CUSTOM_NAME}.log"

cd "$MINER_DIR"
exec > >(tee -a "$LOG_FILE") 2>&1

if [[ -n "${POOL_URL:-}" && -n "${WALLET_WORKER:-}" ]]; then
  ARGS=(--pool "$POOL_URL" --user "$WALLET_WORKER" --pass "${POOL_PASS:-x}" --stats-file "${STATS_FILE:-/run/hive/necklace-m-stats.json}" --no-tui)
  if [[ -n "${AUTO_CERT_FLAG:-}" ]]; then
    ARGS+=(--cert-version auto)
  fi
  if [[ -n "${USER_CFG_FLAT:-}" && -n "${USER_CFG_FLAT// /}" ]]; then
    read -r -a EXTRA_ARGS <<< "$USER_CFG_FLAT"
    if (( ${#EXTRA_ARGS[@]} > 0 )); then
      ARGS+=("${EXTRA_ARGS[@]}")
    fi
  fi
else
  read -r -a ARGS <<< "${CLI_ARGS:-}"
  ARGS+=(--no-tui)
fi

exec "$MINER_DIR/necklace-m" "${ARGS[@]}"
