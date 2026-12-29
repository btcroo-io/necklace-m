necklace-m v1.0.0 — Windows x86_64
==================================

Requirements
------------
- Windows 10 or Windows 11 (64-bit)
- NVIDIA GPU:
  * Pearl V3: RTX 20 / 30 / 40 / 50 series
  * Pearl V4: RTX 40 / 50 series
- NVIDIA Driver: 550+ (570+ for RTX 50 series)

Quick Start
-----------
1. Right-click start.bat -> Edit and set POOL, WALLET, and WORKER.
2. Double-click start.bat (auto-tunes every GPU and switches V3 -> V4 cleanly).
3. Press [q] to quit cleanly and save checkpoints.

Useful Options
--------------
  --devices 0,1        Select specific GPUs (default: all supported GPUs)
  --no-tui             Plain line-by-line logs instead of split-screen TUI
  --bench              Run a short local hashrate benchmark
  --selftest           Verify GPU output integrity before mining

Windows Defender
----------------
If Windows Defender flags the binary, add an exclusion for the extracted
necklace-m folder under Windows Security -> Virus & threat protection ->
Manage settings -> Exclusions, and verify the SHA-256 hash against
SHA256SUMS.txt from the official release page.
