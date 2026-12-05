# KERTO CARD – native iOS foundation

This folder adds a native SwiftUI iOS container while keeping the existing `index.html` graphic studio intact. The studio is rendered inside `WKWebView`, so its current card editor, layers, PNG asset library, PDF tools and visual effects remain the web app's source of truth.

## Current status

- Native SwiftUI app entry point and screen.
- WKWebView container for the existing HTTPS studio.
- Native LocalAuthentication lock after five minutes in the background.
- Dark / gold native launch and lock surfaces.
- XcodeGen project configuration.

This is a foundation, not a finished App Store build. It still needs an HTTPS deployment URL, an Xcode build/signing pass, device testing and native integration testing for file import/export and printing.

## Build

1. Install Xcode and XcodeGen.
2. Publish the repository's existing web app to HTTPS (GitHub Pages is suitable).
3. Set `INFOPLIST_KEY_KERTO_WEB_APP_URL` in `project.yml` to that exact HTTPS URL.
4. Run `xcodegen generate --spec ios/project.yml`.
5. Open `KertoCard.xcodeproj`, select your Apple development team, then build on an iPhone.

## Important architecture boundary

The existing web studio is not replaced or rewritten. Native capabilities should be added behind clear Swift interfaces (camera/photo import, biometric unlock, secure storage, file export, AirPrint and Zebra networking) while the existing editor remains available. Never treat the convenience lock as server-side authentication or as protection for exported files.
