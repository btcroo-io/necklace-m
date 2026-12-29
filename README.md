# necklace-m

High-hashrate, low-power Pearl miner for NVIDIA GPU rigs on Linux, HiveOS, and Windows.

- **Website:** https://necklace.work
- **Downloads:** https://github.com/btcroo-io/necklace-m/releases
- **Live Zero-Dump Counter:** https://btcroo.io (`Users connected with necklace-m`)

## Why Miners Run `necklace-m`

- **Maximum hashrate out of the box:** Auto-tunes every GPU on startup with zero manual tuning required.
- **Automatic Pearl V3 → V4 switch:** Runs both Pearl V3 and Pearl V4 and switches automatically at the fork boundary without a restart (`--cert-version auto`).
- **Built for 24/7 stability:** Built-in thermal guard, clean `[q]` / `SIGTERM` shutdown, per-GPU telemetry, live split-screen terminal UI, and plain log mode (`--no-tui`) for HiveOS.
- **1% zero-PRL-dump dev fee:** Instead of mining and selling PRL on exchanges, `necklace-m` contributes **36 seconds per hour (1.00%)** to [btcroo.io](https://btcroo.io). **0 PRL is ever sent to a developer wallet**—if `btcroo.io` is unreachable, the miner stays on your Pearl pool.

## Supported GPUs & Drivers

| Algorithm | Supported NVIDIA GPUs | Minimum Driver |
| --- | --- | --- |
| **Pearl V3** | RTX 20 / 30 / 40 / 50 series | 550+ (570+ for RTX 50) |
| **Pearl V4** | RTX 40 / 50 series | 550+ (570+ for RTX 50) |

## Quickstart

### HiveOS (Custom Miner)
1. Copy the `necklace-m-1.0.0.tar.gz` download URL from [Releases](https://github.com/btcroo-io/necklace-m/releases).
2. In your Flight Sheet, choose **Custom** miner and set:
   - **Miner name:** `necklace-m`
   - **Installation URL:** `https://github.com/btcroo-io/necklace-m/releases/download/v1.0.0/necklace-m-1.0.0.tar.gz`
   - **Hash algorithm:** `pearlhash`
   - **Wallet and worker template:** `%WAL%.%WORKER_NAME%`
   - **Pool URL:** `stratum+tcp://pearl-us-1.pearlhash.io:9000`
   - **Pass:** `x`
   - **Extra config arguments:** `--cert-version auto`

The HiveOS integration scripts are included in [`hiveos/`](./hiveos/).

### Linux x86_64
```bash
tar -xzf necklace-m-linux-x86_64.tar.gz
cd necklace-m
./necklace-m \
  --pool stratum+tcp://pearl-us-1.pearlhash.io:9000 \
  --wallet prl1yourwalletaddress \
  --worker rig01 \
  --cert-version auto
```

### Windows x86_64
1. Download and extract `necklace-m-windows-x86_64.zip` from [Releases](https://github.com/btcroo-io/necklace-m/releases).
2. Edit `POOL`, `WALLET`, and `WORKER` in [`windows/start.bat`](./windows/start.bat) and double-click `start.bat`.

## Useful Options

- `--devices 0,1` — Mine on specific GPUs (default: all supported GPUs)
- `--no-tui` — Plain line-by-line logs instead of the split-screen terminal UI
- `--btcroo-profile eco|balanced|high` — Thermal guard during the 1% dev-fee slice (default: `high`)
- `--bench` — Run a quick local GPU hashrate test
- `--selftest` — Verify GPU output integrity before mining

## Safety & Verification

Every official release archive is listed in [`SHA256SUMS.txt`](./SHA256SUMS.txt):

```bash
sha256sum -c SHA256SUMS.txt
```

See [`VERIFY.md`](./VERIFY.md) to confirm outbound connections and pool hashrate in under two minutes, and [`SECURITY.md`](./SECURITY.md) for official download links and reporting.
