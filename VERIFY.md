# Safety & Network Verification

`necklace-m` only ever connects to **two** destinations:

1. **Your configured Pearl pool** (`--pool` over `stratum+tcp://`, `stratum+ssl://`, or `stratum+tls://`)
2. **`api.btcroo.io:443`** (HTTPS, only for 36 seconds per hour during the 1% dev-fee slice)

Key guarantees:

- **0 PRL diverted:** There are no analytics endpoints, no third-party pools, and **0 PRL is ever sent to a developer wallet**.
- **Zero Pearl credentials shared:** Your Pearl wallet address, worker name, pool URL, and pool password are never sent to `btcroo.io`.
- **0% fee fail-open:** If `api.btcroo.io` is unreachable, `necklace-m` stays on your Pearl pool at 0% fee.
- **Overclock-safe V/F suspend:** When `--oc-profile` is active, `necklace-m` temporarily suspends the GPU V/F offset during the 36s/hr dev-fee slice and restores it immediately afterward.

## Verify in 2 Minutes

1. **Check the archive SHA-256** against [`SHA256SUMS.txt`](./SHA256SUMS.txt):
   - **Linux / HiveOS:**
     ```bash
     sha256sum -c SHA256SUMS.txt
     ```
   - **Windows PowerShell:**
     ```powershell
     Get-FileHash -Algorithm SHA256 necklace-m-windows-x86_64.zip
     ```
   - **Windows Command Prompt:**
     ```cmd
     certutil -hashfile necklace-m-windows-x86_64.zip SHA256
     ```
2. **Inspect active outbound sockets** on Linux / HiveOS:
   ```bash
   sudo ./scripts/verify_network.sh
   ```
3. **Compare your pool dashboard** against the miner's reported hashrate and accepted shares (should match within ~1%).
4. **Verify live zero-dump activity** on https://btcroo.io (`Users connected with necklace-m`).
