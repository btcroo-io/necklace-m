#!/usr/bin/env bash
# Sourced by HiveOS /hive/bin/agent via /hive/miners/custom/h-stats.sh (no set -e/-u, no exit).

khs=0
stats="null"

_NECKLACE_STATS_FILE="${NECKLACE_STATS_FILE:-/run/hive/necklace-m-stats.json}"

if [[ -s "$_NECKLACE_STATS_FILE" ]] && pgrep -x necklace-m >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
  _NECKLACE_NOW="$(date +%s)"
  _NECKLACE_MTIME="$(stat -c %Y "$_NECKLACE_STATS_FILE" 2>/dev/null || stat -f %m "$_NECKLACE_STATS_FILE" 2>/dev/null || echo 0)"
  if [[ $(( _NECKLACE_NOW - _NECKLACE_MTIME )) -le 60 ]]; then
    _NECKLACE_KHS="$(jq -r '(.khs // 0) | tostring' "$_NECKLACE_STATS_FILE" 2>/dev/null)"
    _NECKLACE_STATS="$(jq -c '{
      hs: ([.gpus[]? | (.ghs // 0)]),
      hs_units: "ghs",
      temp: ([.gpus[]? | if (.temp_c // -1) >= 0 then .temp_c else 0 end]),
      fan: ([.gpus[]? | if (.fan_pct // -1) >= 0 then .fan_pct else 0 end]),
      uptime: (.uptime_sec // 0),
      ver: (.ver // "1.1.0"),
      ar: [(.accepted // 0), (.rejected // 0)],
      algo: (.algo // "pearlhash"),
      bus_numbers: ([.gpus[]? | (.bus_num // 0)])
    }' "$_NECKLACE_STATS_FILE" 2>/dev/null)"
    if [[ -n "$_NECKLACE_STATS" && "$_NECKLACE_STATS" != "null" && -n "$_NECKLACE_KHS" ]]; then
      khs="$_NECKLACE_KHS"
      stats="$_NECKLACE_STATS"
    fi
  fi
fi

unset _NECKLACE_STATS_FILE _NECKLACE_NOW _NECKLACE_MTIME _NECKLACE_KHS _NECKLACE_STATS
