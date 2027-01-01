# necklace-m

High-hashrate, low-power Pearl miner for NVIDIA and AMD RDNA 4 GPU rigs on Linux, HiveOS, and Windows.

- **Website:** https://necklace.work
- **Downloads:** https://github.com/btcroo-io/necklace-m/releases
- **Live Zero-Dump Counter:** https://btcroo.io (`Users connected with necklace-m`)

## Why Miners Run `necklace-m`

- **High hashrate out of the box:** Runs stock clocks by default with automatic per-GPU kernel selection, plus an opt-in stability-first auto-tuner (`--oc-profile balanced|turbo`, ~35s once per GPU UUID, cached `0600`, restores stock clocks on exit).
- **Automatic Pearl V3 -> V4 switch:** `--cert-version auto` (the default; `-a pearlhash` maps to `auto`) runs both Pearl V3 and Pearl V4 and switches automatically at the fork boundary without a restart.
- **TCP and TLS Stratum pools:** Supports both `stratum+tcp://` (e.g. `stratum+tcp://pearl-us-1.pearlhash.io:9000`) and TLS (`stratum+ssl://` / `stratum+tls://`, e.g. `stratum+ssl://pool.peryn.ai:3443`), plus `--tls-insecure` and `--flag=value` syntax.
- **Built for 24/7 stability:** Built-in thermal guard, clean `[q]` / `SIGTERM` shutdown, per-GPU telemetry, live split-screen terminal UI, and plain log mode (`--no-tui`) for HiveOS.
- **1% zero-PRL-dump dev fee:** Instead of mining and selling PRL on exchanges, `necklace-m` contributes **36 seconds per hour (1.00%)** to [btcroo.io](https://btcroo.io). **0 PRL is ever sent to a developer wallet**, zero Pearl wallet/pool info is sent to `btcroo.io`, and if `api.btcroo.io` is unreachable the miner fails open to **0% fee** on your Pearl pool.

## Supported GPUs & Drivers

| Algorithm | Supported GPUs | Minimum Driver |
| --- | --- | --- |
| **Pearl V3** | NVIDIA RTX 20 / 30 / 40 / 50 series &amp; AMD RDNA 4 (RX 9070 / RX 9070 XT) | NVIDIA 550+ (570+ for RTX 50) · AMD Adrenalin (HIP 6/7) |
| **Pearl V4** | NVIDIA RTX 40 / 50 series | NVIDIA 550+ (570+ for RTX 50) |

## Quickstart

### HiveOS (Custom Miner)
1. Copy the `necklace-m-1.2.0.tar.gz` download URL from [Releases](https://github.com/btcroo-io/necklace-m/releases).
2. In your Flight Sheet, choose **Custom** miner and set:
   - **Miner name:** `necklace-m`
   - **Installation URL:** `https://github.com/btcroo-io/necklace-m/releases/download/v1.2.0/necklace-m-1.2.0.tar.gz`
   - **Hash algorithm:** `pearlhash`
   - **Wallet and worker template:** `%WAL%.%WORKER_NAME%`
   - **Pool URL:** `stratum+tcp://pearl-us-1.pearlhash.io:9000` (or TLS: `stratum+ssl://pool.peryn.ai:3443`)
   - **Pass:** `x`
   - **Extra config arguments:** `--cert-version auto`

**HiveOS OC note:** Use **either** HiveOS OC templates (keep default `--oc-profile stock`) **or** add `--oc-profile balanced` with HiveOS OC cleared — never both.

The HiveOS integration scripts are included in [`hiveos/`](./hiveos/).

### Linux x86_64
```bash
tar -xzf necklace-m-linux-x86_64.tar.gz
cd necklace-m
./necklace-m \
  --pool stratum+tcp://pearl-us-1.pearlhash.io:9000 \
  --wallet prl1yourwalletaddress \
  --worker rig01
```

For TLS pools, use `--pool stratum+ssl://pool.peryn.ai:3443`. Add `sudo` and `--oc-profile balanced` to enable opt-in closed-loop NVML auto-tuning.

### Windows x86_64
1. Download and extract `necklace-m-windows-x86_64.zip` from [Releases](https://github.com/btcroo-io/necklace-m/releases).
2. Edit `POOL`, `WALLET`, and `WORKER` in [`windows/start.bat`](./windows/start.bat) and double-click `start.bat` (runs stock clocks by default).
3. Optional auto-tuning: uncomment `--oc-profile balanced` in `start.bat`, then right-click `start.bat` -> **Run as Administrator** (~35s once per GPU UUID; restores stock clocks on exit).

## Useful Options

All options accept both `--flag value` and `--flag=value` syntax.

- `--cert-version auto|3|4` — Pearl algorithm mode (default: `auto`; `-a pearlhash` maps to `auto`)
- `--tls-insecure` — Skip TLS certificate verification on `stratum+ssl://` / `stratum+tls://` pools
- `--oc-profile stock|balanced|turbo` — Opt-in stability-first NVML auto-tuner (default: `stock`; requires root/Administrator; ~35s once per GPU UUID, cached `0600`, suspends V/F offset during dev-fee slice, restores stock clocks on exit)
- `--oc-retune` — Force re-running per-GPU auto-tune (ignores cached curve)
- `--lock-mclk <mhz>` / `--lock-cclk <mhz>` / `--cclk-offset <mhz>` / `--power-limit <watts>` — Manual NVML clock and power overrides
- `--devices 0,1` — Mine on specific GPUs (default: all supported GPUs)
- `--no-tui` — Plain line-by-line logs instead of the split-screen terminal UI
- `--btcroo-profile eco|balanced|high` — Thermal guard during the 1% dev-fee slice (default: `high`)
- `--data-dir <dir>` — Checkpoint and OC profile directory (default: `/var/lib/necklace-m` as root, `$XDG_STATE_HOME/necklace-m` or `$HOME/.local/state/necklace-m` as non-root, `%LOCALAPPDATA%\necklace-m` on Windows)
- `--bench` — Run a quick local GPU hashrate test
- `--selftest` — Verify GPU output integrity before mining

## Safety & Verification

Every official release archive is listed in [`SHA256SUMS.txt`](./SHA256SUMS.txt):

```bash
sha256sum -c SHA256SUMS.txt
```

See [`VERIFY.md`](./VERIFY.md) to verify Linux/Windows SHA-256 hashes, outbound connections, and pool hashrate in under two minutes, and [`SECURITY.md`](./SECURITY.md) for official download links and reporting.

Faster miners for other coins (`puzzle@btcroo.io`).
