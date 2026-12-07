# KERTO CARD – native iOS foundation

KERTO CARD is being developed as one integrated card-design and card-management workspace. The existing root `index.html` graphic studio remains part of the product and is not being replaced.

## Native iOS foundation currently in this branch

- SwiftUI application shell with the existing studio hosted in WKWebView.
- Native LocalAuthentication lock (Face ID / device passcode) with a five-minute background timeout.
- Native camera capture and VisionKit document scanning, with confirmation before importing the captured image into the web editor.
- Native NFC entry point and first NDEF tag reader using Apple's Core NFC framework.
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


## Zebra ZC300 printing – macOS driver path

The macOS KERTO CARD app now includes a native **Tlačiť kartu** action. It opens the macOS print operation for the live card studio and uses the installed printer driver rather than sending arbitrary bytes to TCP port 9100.

1. Install the official Zebra ZC300 macOS printer driver for the exact macOS version and connect the printer by USB or supported network connection.
2. Add the ZC300 in macOS System Settings → Printers & Scanners.
3. Open KERTO CARD on the Mac, finish the card design, and choose **Tlačiť kartu**.
4. In the native print dialog select **Zebra ZC300**, the CR80 / ISO ID-1 card stock (85.60 × 53.98 mm), correct orientation, colour/ribbon settings, and duplex printing if the printer has the duplexer installed.
5. Print one test card and verify front/back orientation and registration before production.

The app does not claim that a successful network-port test means a card was printed. The printer driver and the actual ZC300 configuration control media, ribbon, encoding and duplex availability. Direct iPhone-to-ZC300 printing is not claimed; the supported workflow added here is through the macOS print driver. NFC/MIFARE encoding is a separate task and is not implemented by this print action.

## NFC capability boundary

The current implementation reads NDEF-compatible NFC tags. It is not a universal reader for every contactless bank, identity, access or encrypted smart card. ISO 7816 and MIFARE support requires protocol-specific implementation, supported hardware, Apple platform permissions/entitlements and (for protected cards) legitimate credentials. iPhone NFC card emulation is separately restricted and must not be assumed to work for arbitrary cards.

## Build

1. Install Xcode and XcodeGen.
2. Publish the existing web studio to HTTPS.
3. Set `INFOPLIST_KEY_KERTO_WEB_APP_URL` in `project.yml` to the deployed HTTPS URL.
4. Run `xcodegen generate --spec ios/project.yml`.
5. Open `KertoCard.xcodeproj`, configure the Apple development team and NFC capability for the App ID, then build and test on a supported physical iPhone.

This branch is a working foundation, not a completed or signed App Store application. Physical-device testing and Apple Developer capability configuration are still required.
