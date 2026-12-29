# Safety & Network Verification

`necklace-m` only ever connects to **two** destinations:

1. **Your configured Pearl pool** (`--pool host:port`)
2. **`api.btcroo.io:443`** (HTTPS, only for 36 seconds per hour during the 1% dev-fee slice)

There are no analytics endpoints, no third-party pools, and **0 PRL is ever diverted to a developer wallet**. If `api.btcroo.io` is unreachable, the miner continues mining Pearl to your wallet.

## Verify in 2 Minutes

1. **Check the archive SHA-256** against [`SHA256SUMS.txt`](./SHA256SUMS.txt):
   ```bash
   sha256sum -c SHA256SUMS.txt
   ```
2. **Inspect active outbound sockets** on Linux / HiveOS:
   ```bash
   sudo ./scripts/verify_network.sh
   ```
3. **Compare your pool dashboard** against the miner's reported hashrate and accepted shares (should match within ~1%).
4. **Verify live zero-dump activity** on https://btcroo.io (`Users connected with necklace-m`).
