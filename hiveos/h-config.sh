#!/usr/bin/env bash
# Sourced by HiveOS /hive/miners/custom/h-config.sh (do NOT set -e/-u or overwrite MINER_DIR).

_NECKLACE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "${CUSTOM_CONFIG_FILENAME:-}" && -f "$_NECKLACE_DIR/h-manifest.conf" ]]; then
  # shellcheck source=h-manifest.conf
  . "$_NECKLACE_DIR/h-manifest.conf"
fi

if [[ -z "${CUSTOM_CONFIG_FILENAME:-}" ]]; then
  echo "ERROR: CUSTOM_CONFIG_FILENAME is empty" >&2
  unset _NECKLACE_DIR
  return 1 2>/dev/null || exit 1
fi

_NECKLACE_POOL_URL="$(printf '%s\n' "${CUSTOM_URL:-}" | tr -d '\r' | awk 'NF {print $1; exit}')"
_NECKLACE_WALLET_WORKER="${CUSTOM_TEMPLATE:-}"
_NECKLACE_POOL_PASS="${CUSTOM_PASS:-x}"
_NECKLACE_ALGO="$(printf '%s' "${CUSTOM_ALGO:-}" | tr '[:upper:]' '[:lower:]' | tr -d '\r\n ')"
_NECKLACE_USER_CFG="${CUSTOM_USER_CONFIG:-}"
_NECKLACE_STATS_FILE="${NECKLACE_STATS_FILE:-/run/hive/necklace-m-stats.json}"

if [[ -z "$_NECKLACE_POOL_URL" ]]; then
  echo "ERROR: CUSTOM_URL (pool URL) is empty" >&2
  unset _NECKLACE_DIR _NECKLACE_POOL_URL _NECKLACE_WALLET_WORKER _NECKLACE_POOL_PASS _NECKLACE_ALGO _NECKLACE_USER_CFG _NECKLACE_STATS_FILE
  return 1 2>/dev/null || exit 1
fi

if [[ -z "$_NECKLACE_WALLET_WORKER" ]]; then
  echo "ERROR: CUSTOM_TEMPLATE (wallet.worker) is empty" >&2
  unset _NECKLACE_DIR _NECKLACE_POOL_URL _NECKLACE_WALLET_WORKER _NECKLACE_POOL_PASS _NECKLACE_ALGO _NECKLACE_USER_CFG _NECKLACE_STATS_FILE
  return 1 2>/dev/null || exit 1
fi

_NECKLACE_USER_CFG_FLAT="$(printf '%s' "$_NECKLACE_USER_CFG" | tr '\r\n' '  ')"
_NECKLACE_CERT_VERSION=""

# Default to automatic V3 -> V4 switch unless overridden in Extra config arguments
if ! printf ' %s ' "$_NECKLACE_USER_CFG_FLAT" | grep -qE ' (--cert-version|--algo|-a)([[:space:]]|=)'; then
  case "$_NECKLACE_ALGO" in
    pearlhash-v4|pearl-v4|v4)
      _NECKLACE_CERT_VERSION="4"
      ;;
    pearlhash-v3|pearl-v3|v3)
      _NECKLACE_CERT_VERSION="3"
      ;;
    *)
      _NECKLACE_CERT_VERSION="auto"
      ;;
  esac
fi

mkdir -p "$(dirname "$CUSTOM_CONFIG_FILENAME")"
: > "$CUSTOM_CONFIG_FILENAME"
chmod 0600 "$CUSTOM_CONFIG_FILENAME"
{
  printf 'NECKLACE_POOL_URL=%q\n' "$_NECKLACE_POOL_URL"
  printf 'NECKLACE_WALLET_WORKER=%q\n' "$_NECKLACE_WALLET_WORKER"
  printf 'NECKLACE_POOL_PASS=%q\n' "$_NECKLACE_POOL_PASS"
  printf 'NECKLACE_STATS_FILE=%q\n' "$_NECKLACE_STATS_FILE"
  printf 'NECKLACE_CERT_VERSION=%q\n' "$_NECKLACE_CERT_VERSION"
  printf 'NECKLACE_USER_CFG_FLAT=%q\n' "$_NECKLACE_USER_CFG_FLAT"
} > "$CUSTOM_CONFIG_FILENAME"
chmod 0600 "$CUSTOM_CONFIG_FILENAME"

unset _NECKLACE_DIR _NECKLACE_POOL_URL _NECKLACE_WALLET_WORKER _NECKLACE_POOL_PASS \
  _NECKLACE_ALGO _NECKLACE_USER_CFG _NECKLACE_STATS_FILE _NECKLACE_USER_CFG_FLAT _NECKLACE_CERT_VERSION
