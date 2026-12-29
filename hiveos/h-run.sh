#!/usr/bin/env bash
set -o pipefail

NECKLACE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=h-manifest.conf
. "$NECKLACE_DIR/h-manifest.conf"

if [[ -z "${CUSTOM_CONFIG_FILENAME:-}" || ! -f "$CUSTOM_CONFIG_FILENAME" ]]; then
  echo "ERROR: Missing config file ${CUSTOM_CONFIG_FILENAME:-<unset>}" >&2
  exit 1
fi
# shellcheck disable=SC1090
. "$CUSTOM_CONFIG_FILENAME"

if [[ -z "${NECKLACE_POOL_URL:-}" || -z "${NECKLACE_WALLET_WORKER:-}" ]]; then
  echo "ERROR: Invalid config in $CUSTOM_CONFIG_FILENAME (missing pool or wallet)" >&2
  exit 1
fi

LOG_BASENAME="${CUSTOM_LOG_BASENAME:-/var/log/miner/custom/necklace-m/necklace-m}"
LOG_FILE="${LOG_BASENAME}.log"
STATS_FILE="${NECKLACE_STATS_FILE:-/run/hive/necklace-m-stats.json}"
DATA_DIR="${NECKLACE_DIR}/data"

mkdir -p "$(dirname "$LOG_FILE")" "$(dirname "$STATS_FILE")" "$DATA_DIR"
rm -f "$STATS_FILE"

ARGS=(
  --pool "$NECKLACE_POOL_URL"
  --user "$NECKLACE_WALLET_WORKER"
  --pass "${NECKLACE_POOL_PASS:-x}"
  --stats-file "$STATS_FILE"
  --data-dir "$DATA_DIR"
  --no-tui
)

if [[ -n "${NECKLACE_CERT_VERSION:-}" ]]; then
  ARGS+=(--cert-version "$NECKLACE_CERT_VERSION")
fi

if [[ -n "${NECKLACE_USER_CFG_FLAT:-}" && -n "${NECKLACE_USER_CFG_FLAT// /}" ]]; then
  read -r -a EXTRA_ARGS <<< "$NECKLACE_USER_CFG_FLAT"
  if (( ${#EXTRA_ARGS[@]} > 0 )); then
    ARGS+=("${EXTRA_ARGS[@]}")
  fi
fi

cd "$NECKLACE_DIR" || exit 1

if command -v stdbuf >/dev/null 2>&1; then
  stdbuf -oL -eL "$NECKLACE_DIR/necklace-m" "${ARGS[@]}" 2>&1 | tee -i -a "$LOG_FILE"
else
  "$NECKLACE_DIR/necklace-m" "${ARGS[@]}" 2>&1 | tee -i -a "$LOG_FILE"
fi
exit "${PIPESTATUS[0]}"
