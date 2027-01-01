necklace-m v1.2.0 - Windows x86_64
==================================

Requirements
------------
- Windows 10 or Windows 11 (64-bit)
- NVIDIA GPU (Driver 550+, 570+ for RTX 50 series):
  * Pearl V3: RTX 20 / 30 / 40 / 50 series
  * Pearl V4: RTX 40 / 50 series
- AMD GPU (Adrenalin HIP 6/7 drivers, no ROCm SDK install required):
  * Pearl V3: AMD RDNA 4 (RX 9070 / RX 9070 XT)

Quick Start
-----------
1. Right-click start.bat -> Edit and set POOL, WALLET, and WORKER.
   - Standard TCP pool: stratum+tcp://pearl-us-1.pearlhash.io:9000
   - TLS pool:          stratum+ssl://pool.peryn.ai:3443 (or stratum+tls://...)
2. Double-click start.bat.
   - Runs at stock clocks by default (--oc-profile stock).
   - Uses --cert-version auto by default to switch automatically from Pearl V3
     to Pearl V4 at the fork boundary without restarting.
3. Optional closed-loop auto-tuning:
   - Uncomment set "EXTRA_ARGS=--oc-profile balanced" (or turbo) in start.bat.
   - Right-click start.bat -> Run as Administrator so NVML can apply clocks.
   - First-run auto-tuning takes ~35 seconds once per GPU UUID (cached under
     %LOCALAPPDATA%\necklace-m), suspends V/F offsets during the 36s/hr dev-fee
     slice, and restores stock clocks cleanly on exit.
4. Press [q] to quit cleanly and save checkpoints.

Useful Options
--------------
All options support both --flag value and --flag=value syntax.

  --cert-version <mode>  auto (default: V3->V4 switch), 3 (V3), or 4 (V4)
  --algo, -a <alg>       Algorithm alias: pearlhash (=auto), pearlhash-v3, pearlhash-v4
  --tls-insecure         Skip TLS certificate verification on stratum+ssl:// pools
  --oc-profile <mode>    Stability-first NVML auto-tuner: stock (default), balanced, turbo
                         (Run as Administrator; ~35s once per GPU UUID; restores stock on exit)
  --oc-retune            Force re-running per-GPU auto-tune (ignores cached curve)
  --lock-mclk <mhz>      Lock VRAM clock low in MHz (e.g. 810)
  --lock-cclk <mhz>      Cap GPU core clock in MHz (e.g. 2820)
  --cclk-offset <mhz>    Core V/F curve offset in MHz (e.g. 180)
  --power-limit <w>      Hard GPU power limit in Watts
  --devices 0,1          Select specific GPUs (default: all supported GPUs)
  --data-dir <dir>       Checkpoint and OC profile directory (default: %LOCALAPPDATA%\necklace-m)
  --no-tui               Plain line-by-line logs instead of split-screen TUI
  --bench                Run a short local hashrate benchmark
  --selftest             Verify GPU output integrity before mining

Windows Defender & SHA-256 Verification
---------------------------------------
Always verify the downloaded archive against SHA256SUMS.txt from the official
release page (https://github.com/btcroo-io/necklace-m/releases):

  Command Prompt:
    certutil -hashfile necklace-m-windows-x86_64.zip SHA256

  PowerShell:
    Get-FileHash -Algorithm SHA256 necklace-m-windows-x86_64.zip

If Windows Defender flags the binary after verifying the SHA-256 hash, add an
exclusion for the extracted necklace-m folder under:
  Windows Security -> Virus & threat protection -> Manage settings -> Exclusions
