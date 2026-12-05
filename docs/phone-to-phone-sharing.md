# KERTO CARD – phone-to-phone tap and information exchange

## Product goal

A user should be able to bring two phones close together and intentionally share or retrieve a KERTO card/member profile. The experience should feel like a tap, but must use transport methods supported by both devices rather than assuming that iOS exposes arbitrary phone-to-phone NFC.

## Important platform reality

- Core NFC on iPhone supports compatible NFC tags and certain supported tag/card protocols. It is not a general-purpose API for exchanging arbitrary app data directly with another iPhone.
- iPhone apps cannot assume they can emulate any NFC card or behave as a generic NFC peer.
- Android Beam is discontinued; do not design around it.
- Apple system experiences such as NameDrop are system-controlled and are not a general third-party app API.
- An NDEF tag can launch KERTO or open a secure handoff URL, but a second phone is not itself a generic NDEF tag.

## Proposed cross-platform handoff

1. Both devices open KERTO's "Receive / Share" screen. The sending phone creates a short-lived, single-use handoff session.
2. Preferred proximity channel: Bluetooth Low Energy (BLE) discovers the nearby KERTO receiver and negotiates a session. Validate iOS advertising, privacy and entitlement constraints before implementation.
3. Universal fallback: display a dynamic QR code containing only a short-lived opaque session token or HTTPS handoff link.
4. Optional NFC trigger: a compatible NDEF tag/sticker or accessory may launch the handoff flow. Never put private member data or credentials directly on the tag.
5. After both users confirm, fetch authorized data over HTTPS from the KERTO backend, or transfer an encrypted payload over an authenticated channel.
6. The sender selects fields; the receiver previews and accepts. Keep a minimal audit event without logging secrets.
7. Never silently harvest another person's contacts, identity, payment, access-card or other personal data.

## Information that may be shared

- KERTO member/card profile and card artwork preview
- Display name or organization name, if selected by the owner
- Membership number or public card identifier, if selected
- Membership validity/status verified by the KERTO backend
- Optional contact details only with explicit permission
- A signed verification result rather than protected source credentials

## UX modes

- **Show my card:** sender presents a shareable digital member card.
- **Read / verify card:** receiver checks a KERTO-issued card or signed QR/NFC token with the backend.
- **Exchange contact:** both people approve the fields they send.
- **Device pairing:** owner links a trusted device to their KERTO account after strong authentication.

## Security requirements

- Short-lived, single-use session tokens; server-side expiry and replay prevention.
- TLS for network transfer; encryption at rest for sensitive records.
- Face ID / passcode to authorize sensitive actions, not as a substitute for server authorization.
- Explicit preview, consent and revocation; least-privilege fields.
- Do not store raw payment-card credentials, government-ID secrets, access-card keys or third-party authentication secrets.
- Rate limits, audit trail and abuse detection.

## Implementation sequence

1. Build a working QR-based share/receive flow with a mock payload and no sensitive fields.
2. Add authenticated backend sessions, expiry, single-use tokens and user consent.
3. Add BLE proximity discovery as a convenience when supported by both devices; retain QR fallback.
4. Add optional NDEF tag/accessory launch support.
5. Test iPhone-to-iPhone, iPhone-to-Android and Android-to-iPhone on real devices.
6. Only then add protocol-specific NFC card verification that is authorized and supported.

This design makes "tap phones together" a product experience while remaining honest about platform NFC limitations.