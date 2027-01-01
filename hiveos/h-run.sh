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

LOG_BASENAME="${CUSTOM_LOG_BASENAME:-/var/log/miner/necklace-m/necklace-m}"
LOG_FILE="${LOG_BASENAME}.log"
STATS_FILE="${NECKLACE_STATS_FILE:-/run/hive/necklace-m-stats.json}"

_HIVE_CFG_ROOT="${NECKLACE_HIVE_CONFIG_DIR:-/hive-config}"
if [[ -d "$_HIVE_CFG_ROOT" && -w "$_HIVE_CFG_ROOT" ]]; then
  DATA_DIR="${_HIVE_CFG_ROOT}/necklace-m"
else
  DATA_DIR="${NECKLACE_FALLBACK_DATA_DIR:-/var/lib/necklace-m}"
fi

mkdir -p "$(dirname "$LOG_FILE")" "$(dirname "$STATS_FILE")" "$DATA_DIR"
chmod 0700 "$DATA_DIR"

# Keep at most 1 previous log file to prevent unbounded disk growth
if [[ -s "$LOG_FILE" ]]; then
  mv -f "$LOG_FILE" "${LOG_FILE}.1"
fi

# Seed an initial minimal stats file so HiveOS sees the miner starting cleanly during first-boot auto-tune
_MINER_VER="${CUSTOM_VERSION:-1.2.0}"
printf '{"ver":"%s","algo":"pearlhash","khs":0,"uptime_sec":1,"accepted":0,"rejected":0,"gpus":[]}\n' "$_MINER_VER" \
  > "${STATS_FILE}.tmp" && mv -f "${STATS_FILE}.tmp" "$STATS_FILE"

# Quote-aware tokenizer without eval or shell globbing (pure-bash fallback when python3 is absent or input has unmatched quotes)
_parse_extra_args_bash() {
  local input="$1"
  local len=${#input}
  local i=0
  local ch=""
  local next=""
  local tok=""
  local in_tok=0
  local quote=""
  EXTRA_ARGS=()

  while (( i < len )); do
    ch="${input:i:1}"
    if [[ -n "$quote" ]]; then
      if [[ "$quote" == "'" ]]; then
        if [[ "$ch" == "'" ]]; then
          quote=""
        else
          tok+="$ch"
        fi
      else
        if [[ "$ch" == '"' ]]; then
          quote=""
        elif [[ "$ch" == '\' && $(( i + 1 )) -lt len ]]; then
          next="${input:i+1:1}"
          case "$next" in
            '"'|'\'|'$'|'`')
              tok+="$next"
              (( i++ ))
              ;;
            *)
              tok+="$ch"
              ;;
          esac
        else
          tok+="$ch"
        fi
      fi
    else
      case "$ch" in
        ' '|$'\t'|$'\n'|$'\r')
          if (( in_tok )); then
            EXTRA_ARGS+=("$tok")
            tok=""
            in_tok=0
          fi
          ;;
        "'"|'"')
          quote="$ch"
          in_tok=1
          ;;
        '\')
          in_tok=1
          if (( i + 1 < len )); then
            (( i++ ))
            tok+="${input:i:1}"
          else
            tok+='\'
          fi
          ;;
        *)
          in_tok=1
          tok+="$ch"
          ;;
      esac
    fi
    (( i++ ))
  done

  if (( in_tok )); then
    EXTRA_ARGS+=("$tok")
  fi
}

_parse_extra_args() {
  local input="$1"
  EXTRA_ARGS=()
  if [[ -z "$input" || -z "${input//[[:space:]]/}" ]]; then
    return 0
  fi
  if [[ "${NECKLACE_FORCE_BASH_TOKENIZER:-0}" != "1" ]] && command -v python3 >/dev/null 2>&1; then
    if python3 -c 'import shlex, sys; shlex.split(sys.argv[1])' "$input" 2>/dev/null; then
      local tok
      while IFS= read -r -d '' tok; do
        EXTRA_ARGS+=("$tok")
      done < <(python3 -c 'import shlex, sys; [sys.stdout.buffer.write(t.encode("utf-8") + b"\0") for t in shlex.split(sys.argv[1])]' "$input")
      return 0
    fi
  fi
  _parse_extra_args_bash "$input"
}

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

if [[ -n "${NECKLACE_USER_CFG_FLAT:-}" && -n "${NECKLACE_USER_CFG_FLAT//[[:space:]]/}" ]]; then
  _parse_extra_args "$NECKLACE_USER_CFG_FLAT"
  if (( ${#EXTRA_ARGS[@]} > 0 )); then
    ARGS+=("${EXTRA_ARGS[@]}")
  fi
fi

cd "$NECKLACE_DIR" || exit 1

if command -v stdbuf >/dev/null 2>&1; then
  stdbuf -oL -eL "$NECKLACE_DIR/necklace-m" "${ARGS[@]}" 2>&1 | tee -i "$LOG_FILE"
else
  "$NECKLACE_DIR/necklace-m" "${ARGS[@]}" 2>&1 | tee -i "$LOG_FILE"
fi
exit "${PIPESTATUS[0]}"
