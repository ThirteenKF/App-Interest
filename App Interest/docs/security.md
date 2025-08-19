## Интерес — Security Protocols

- E2EE: X25519 key agreement, HKDF-SHA256 KDF, ChaCha20-Poly1305 AEAD.
- Prekeys: each user publishes one-time prekeys in `users/{id}/prekeys`.
- Identity: Firebase Auth uid is bound to long-term identity key (stored locally, not uploaded).
- BLE Privacy: Rotate ephemeral IDs every ~60s; resolution happens via Cloud Function `resolveEphemeralId` with visibility and block list checks.
- Metadata Minimization: Scans/ads contain only ephemeral IDs; profile fetch occurs server-side gated by policy.
- Ratings: Server-authoritative write via callable function `updateRating`.
- Verification: `isVerified` flag set by admins only; protected in Firestore rules.
- Abuse: Block/Report writes under `users/{id}` with rules preventing write to others.


