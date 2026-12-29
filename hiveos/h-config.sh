#!/usr/bin/env bash
set -euo pipefail

MINER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=h-manifest.conf
. "$MINER_DIR/h-manifest.conf"

POOL_URL="$(echo "${CUSTOM_URL:-}" | head -n1 | tr -d '\r' | awk '{print $1}')"
WALLET_WORKER="${CUSTOM_TEMPLATE:-}"
POOL_PASS="${CUSTOM_PASS:-x}"
USER_CFG="${CUSTOM_USER_CONFIG:-}"
STATS_FILE="/run/hive/necklace-m-stats.json"

if [[ -z "$POOL_URL" ]]; then
  echo "ERROR: CUSTOM_URL (pool URL) is empty" >&2
  exit 1
fi
if [[ -z "$WALLET_WORKER" ]]; then
  echo "ERROR: CUSTOM_TEMPLATE (wallet.worker) is empty" >&2
  exit 1
fi

USER_CFG_FLAT="$(printf '%s' "$USER_CFG" | tr '\r\n' '  ')"
CLI_ARGS="--pool ${POOL_URL} --user ${WALLET_WORKER} --pass ${POOL_PASS} --stats-file ${STATS_FILE}"
AUTO_CERT_FLAG=""

# Default to automatic V3 -> V4 crossover if not overridden in Extra config arguments
if ! printf ' %s ' "$USER_CFG_FLAT" | grep -qE ' (--cert-version|--algo|-a)([[:space:]]|=)'; then
  AUTO_CERT_FLAG="--cert-version auto"
  CLI_ARGS="${CLI_ARGS} ${AUTO_CERT_FLAG}"
fi

if [[ -n "${USER_CFG_FLAT// /}" ]]; then
  CLI_ARGS="${CLI_ARGS} ${USER_CFG_FLAT}"
fi

mkdir -p "$(dirname "$CUSTOM_CONFIG_FILENAME")"
{
  printf 'CLI_ARGS=%q\n' "$CLI_ARGS"
  printf 'STATS_FILE=%q\n' "$STATS_FILE"
  printf 'POOL_URL=%q\n' "$POOL_URL"
  printf 'WALLET_WORKER=%q\n' "$WALLET_WORKER"
  printf 'POOL_PASS=%q\n' "$POOL_PASS"
  printf 'AUTO_CERT_FLAG=%q\n' "$AUTO_CERT_FLAG"
  printf 'USER_CFG_FLAT=%q\n' "$USER_CFG_FLAT"
} > "$CUSTOM_CONFIG_FILENAME"
