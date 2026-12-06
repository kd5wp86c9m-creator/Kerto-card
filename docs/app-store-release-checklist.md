# KERTO CARD – App Store release readiness

This checklist separates repository work from tasks that require the Apple Developer account owner. A green simulator build is necessary but is not evidence of App Store readiness.

## 1. Repository and product checks

- [x] Native SwiftUI target and XcodeGen project definition exist.
- [x] GitHub Actions builds the iOS Simulator target on macOS.
- [x] Existing web studio is retained and hosted in WKWebView.
- [x] Face ID / device-passcode gate is implemented with a five-minute background timeout.
- [x] First NFC workflow reads NDEF records; capability is explicitly limited in the UI.
- [x] Local card-project library supports create, rename, duplicate, delete and persistent project metadata.
- [x] Holographic workspace includes photo import, independent artwork layers, zoom/pan, freehand/lasso-style selections, undo/redo and local selection persistence.
- [ ] Persist imported source images and project artwork as files; do not store image blobs in UserDefaults.
- [ ] Implement real alpha-mask compositing and edge refinement; current selection overlay/clipping is an initial vector selection workflow.
- [ ] Add versioned project document format and migration tests.
- [ ] Validate PNG and print-PDF exports at physical card dimensions and 300 DPI.
- [ ] Add camera capture, Files import/export, error recovery and offline behavior tests.
- [ ] Implement and test printer communication against the exact ZC300 model, firmware, interface and network protocol. Do not claim printer support before a physical print test.
- [ ] Add automated unit/UI tests for project persistence, selection geometry, export and security lock behavior.
- [ ] Review accessibility labels, Dynamic Type, VoiceOver, contrast, localization and iPad layout.
- [ ] Add app icon set, launch experience and required device screenshots.

## 2. Privacy, security and legal

- [ ] Publish a public privacy policy and support URL.
- [ ] Complete App Store privacy nutrition labels based on actual production data flows and third-party SDKs.
- [ ] Add PrivacyInfo.xcprivacy if required by APIs/SDKs used by the final binary; verify required-reason API declarations against Apple's current list.
- [ ] Explain photo, camera, microphone, NFC and local-network permissions at the point of use.
- [ ] Ensure microphone/camera capture is user-initiated and visibly indicated.
- [ ] Verify no credentials, API keys or private tokens are embedded in the client.
- [ ] If accounts are introduced, implement account deletion in-app and the corresponding backend deletion process.
- [ ] Use only user-owned or licensed artwork and clearly label decorative holographic effects as artwork, not authentic security features.
- [ ] Ensure card templates and marketing do not enable impersonation or counterfeit government, payment or access credentials.

## 3. Brand, website and public launch
- [x] Use the public brand address www.kertokart.com on native sample card artwork and the web studio card preview/footer.
- [ ] Verify domain ownership, DNS, HTTPS certificate and that www.kertokart.com resolves to the intended public website.
- [ ] Publish public Privacy Policy, Support and contact pages on the verified domain; add working links in the app and App Store Connect.
- [ ] Confirm the public site is production-ready on mobile and desktop; remove placeholder branding and unfinished feature claims.

## 4. Apple Developer account actions (account owner required)

- [ ] Confirm active Apple Developer Program membership.
- [ ] Register the final explicit Bundle ID and confirm availability/ownership.
- [ ] Configure signing team, certificates and provisioning profiles.
- [ ] Enable only capabilities actually used by the app (including NFC Tag Reading if the final feature set requires it).
- [ ] Verify the App ID has the necessary NFC capability and entitlement approval before relying on Core NFC features.
- [ ] Create the App Store Connect app record and assign the correct SKU, primary language and category.
- [ ] Configure App Store Connect privacy answers, age rating, export compliance and content rights.
- [ ] Add review contact details, demo account/instructions if login is required, and review notes.
- [ ] Archive, validate and upload a signed Release build from Xcode or an approved CI signing pipeline.
- [ ] Test the uploaded build with TestFlight on real supported iPhones, including NFC and camera permissions.
- [ ] Resolve all App Store Connect processing and review issues before submitting for review.

## 5. Current known release blockers

1. Current automated verification is a Simulator build, not a signed device archive.
2. The repository uses the provisional bundle identifier com.kerto.card; final ownership and App Store registration must be confirmed.
3. The App Store privacy policy URL, support URL, metadata, screenshots and legal declarations are not yet supplied.
4. The editor's current selections are vector paths and effect clipping; they are not yet a complete pixel-accurate alpha-mask editing and export pipeline.
5. The native card-project list persists project metadata locally, but the full source artwork and cross-device sync are not yet implemented.
6. Zebra ZC300 network printing has not been physically verified.
7. The current NFC implementation reads NDEF only; it is not a universal smart-card reader or emulator.

## 6. Release acceptance criteria

A release candidate is ready for submission only when all applicable unchecked items above are completed, a signed Release archive passes validation, TestFlight device tests pass, privacy declarations match the binary's actual behavior, and the App Store Connect record is complete. A green GitHub Actions Simulator build alone does not meet this standard.
