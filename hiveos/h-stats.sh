#!/usr/bin/env bash

STATS_FILE="/run/hive/necklace-m-stats.json"
khs=0
stats="null"

if [[ ! -s "$STATS_FILE" ]]; then
  return 0 2>/dev/null || exit 0
fi

# Ignore stale telemetry older than 120 seconds
NOW_TS="$(date +%s)"
FILE_TS="$(stat -c %Y "$STATS_FILE" 2>/dev/null || echo 0)"
if [[ $((NOW_TS - FILE_TS)) -gt 120 ]]; then
  return 0 2>/dev/null || exit 0
fi

if ! command -v jq >/dev/null 2>&1; then
  return 0 2>/dev/null || exit 0
fi

khs="$(jq -r '.khs // 0' "$STATS_FILE" 2>/dev/null || echo 0)"
stats="$(jq -c '{
  hs: ([.gpus[]?.ghs // 0]),
  hs_units: "ghs",
  temp: ([.gpus[]? | if (.temp_c // 0) >= 0 then (.temp_c // 0) else 0 end]),
  fan: ([.gpus[]? | if (.fan_pct // 0) >= 0 then (.fan_pct // 0) else 0 end]),
  uptime: (.uptime_sec // 0),
  ver: (.ver // "1.0.0"),
  ar: [(.accepted // 0), (.rejected // 0)],
  algo: (.algo // "pearlhash"),
  bus_numbers: ([.gpus[]?.bus_num // 0])
}' "$STATS_FILE" 2>/dev/null || echo "null")"
