# KERTO CARD – native iOS foundation

KERTO CARD is being developed as one integrated card-design and card-management workspace. The existing root `index.html` graphic studio remains part of the product and is not being replaced.

## Native iOS foundation currently in this branch

- SwiftUI application shell with the existing studio hosted in WKWebView.
- Native LocalAuthentication lock (Face ID / device passcode) with a five-minute background timeout.
- Native NFC entry point and first NDEF tag reader using Apple's Core NFC framework.
- Local card-project library with create, rename, duplicate, delete and persistent project metadata.
- Holographic workspace with photo import, independent artwork layers, zoom/pan, freehand/lasso-style selections, undo/redo and local selection persistence.
- Optional clipping of holographic and micro-pattern effects to closed selection paths.
- NFC reader reports decoded NDEF records and their payloads.
- XcodeGen project configuration and NFC reader-session entitlement.

## Product roadmap – integrated modules

1. **Graphic studio:** preserve and evolve the current editor, layers, templates, effects, holographic looks, asset library and card layouts.
2. **Card and member management:** card profiles, membership records, QR/barcodes, serial numbers, validity, permissions and audit history.
3. **NFC:** NDEF reading first; then compatible ISO 7816 / MIFARE workflows where supported by the device, Apple's entitlements and the specific chip. Secure-card access must be designed around authorized keys and APIs.
4. **Printing:** print-ready PDF/PNG pipelines, AirPrint, printer profiles and Zebra ZC300 network printing after testing the exact printer configuration and protocol.
5. **Native media and files:** photo/camera import, Files integration, exports, share sheet and reliable document handling.
6. **Security:** Face ID/passcode, Keychain-backed secrets, role-based access and secure server-side validation where needed.
7. **Backend and sync:** accounts, encrypted transport, database, backups, multi-device sync and admin functions.

## NFC capability boundary

The current implementation reads NDEF-compatible NFC tags. It is not a universal reader for every contactless bank, identity, access or encrypted smart card. ISO 7816 and MIFARE support requires protocol-specific implementation, supported hardware, Apple platform permissions/entitlements and (for protected cards) legitimate credentials. iPhone NFC card emulation is separately restricted and must not be assumed to work for arbitrary cards.

## Build

1. Install Xcode and XcodeGen.
2. Publish the existing web studio to HTTPS.
3. Set `INFOPLIST_KEY_KERTO_WEB_APP_URL` in `project.yml` to the deployed HTTPS URL.
4. Run `xcodegen generate --spec ios/project.yml`.
5. Open `KertoCard.xcodeproj`, configure the Apple development team and NFC capability for the App ID, then build and test on a supported physical iPhone.

This branch is a working foundation, not a completed or signed App Store application. Physical-device testing, full-resolution export validation, project asset persistence, accessibility review, privacy disclosures, App Store metadata/screenshots, Apple Developer capability configuration and signing are still required. See `docs/app-store-release-checklist.md`.
