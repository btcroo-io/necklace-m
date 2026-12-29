#!/usr/bin/env bash
set -euo pipefail

# Inspect active outbound sockets for running necklace-m processes.
# Usage: sudo ./scripts/verify_network.sh [PID[,PID...]]

if [[ $# -ge 1 && -n "${1:-}" ]]; then
  PIDS_CSV="${1// /,}"
  PID_REGEX="$(printf '%s' "$PIDS_CSV" | tr ',' '|')"
else
  RAW_PIDS="$(pgrep -x necklace-m || true)"
  if [[ -z "$RAW_PIDS" ]]; then
    echo "necklace-m is not running. Pass a PID explicitly: $0 <pid>" >&2
    exit 1
  fi
  PIDS_CSV="$(printf '%s\n' "$RAW_PIDS" | paste -sd, -)"
  PID_REGEX="$(printf '%s\n' "$RAW_PIDS" | paste -sd'|' -)"
fi

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Tip: run with sudo on HiveOS or root-owned rigs so socket PIDs are visible." >&2
fi

echo "=== Active outbound sockets for necklace-m (PIDs: $PIDS_CSV) ==="
if command -v ss >/dev/null 2>&1; then
  ss -tnp 2>/dev/null | grep -E "pid=(${PID_REGEX})," || echo "(no active sockets right now; btcroo.io connects for 36s/hr)"
elif command -v lsof >/dev/null 2>&1; then
  lsof -nP -iTCP -a -p "$PIDS_CSV" || echo "(no active sockets right now; btcroo.io connects for 36s/hr)"
else
  echo "Install 'ss' (iproute2) or 'lsof' to inspect sockets." >&2
  exit 1
fi

echo
echo "Expected destinations only:"
echo "  1. Your configured Pearl pool (--pool host:port)"
echo "  2. api.btcroo.io:443 (only during the 36s/hr 1% dev-fee slice)"
