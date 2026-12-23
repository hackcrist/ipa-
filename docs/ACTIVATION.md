# Activation keys

3105 requires an activation key bound to the device before the interface is shown.

## How it works

- On the activation screen the app shows a **device code** (for example
  `A1B2-C3D4`). It is derived from a per-device identifier kept in the Keychain.
- A key is 16 characters in Crockford base32, grouped as `XXXX-XXXX-XXXX-XXXX`.
  Dashes and spaces are ignored, and `O`/`I`/`L` are accepted as `0`/`1`.
- The key encodes 10 bytes: expiry (2), serial (2), and a truncated HMAC-SHA256
  (6). The MAC covers both the payload and the device code, so a key only works
  on the device it was issued for.
- Expiry is in days since 2025-01-01 UTC; `0xFFFF` means the key never expires.
- The app embeds a 32-byte HMAC secret (`ActivationVerifier.secretBase64` in
  `helpers/Activation.swift`) and verifies keys offline.
- A valid key is stored in the Keychain and re-validated on every launch.
- No network connection is required.

## Generating keys

The secret lives in `tools/activation-secret.key` (git-ignored).

```sh
node tools/keygen.mjs issue --device A1B2-C3D4                # never expires
node tools/keygen.mjs issue --device A1B2-C3D4 --days 365     # expires in a year
```

Check a key:

```sh
node tools/keygen.mjs verify ZZZR-X01Y-B99T-PHBF --device A1B2-C3D4
```

## Replacing the secret

1. Delete `tools/activation-secret.key`.
2. Run `node tools/keygen.mjs init`.
3. Paste the printed value into `ActivationVerifier.secretBase64`.
4. Rebuild and re-sign the app. Previously issued keys stop working.

## Limitations

- This is a client-side gate: the secret is inside the binary and can be
  extracted, and the check can be patched out. It stops casual sharing, not a
  determined reverse engineer.
- The device identifier lives in the Keychain: it survives reinstalls but is
  lost if the device is wiped, and it can migrate with a backup restore.
- For stronger protection, validate keys against a server and keep the secret
  off customer devices.
