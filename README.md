# KERŤO CARD

Existing web-based card graphic studio and the native iOS application foundation.

## Web studio
The existing root-level `index.html` remains the current graphic studio. Its editor, effects, asset library and PDF workflow are intentionally preserved.

## Native iOS app
The `ios/` folder contains a SwiftUI app shell. It hosts the existing studio inside WKWebView and adds a native authentication gate using Face ID / device passcode after five minutes in the background.

### Build locally
1. Install Xcode and XcodeGen.
2. Run `xcodegen generate --spec ios/project.yml`.
3. Set `INFOPLIST_KEY_KERTO_WEB_APP_URL` in `ios/project.yml` to the published HTTPS URL of this repository's web studio.
4. Open `KertoCard.xcodeproj`, select an Apple Development team and build for a connected iPhone.

### Automation
The GitHub Actions workflow builds the iOS app on macOS for the iOS Simulator. After changes reach `main`, it also publishes the existing root web studio to GitHub Pages. GitHub Pages must be enabled with the GitHub Actions source in repository Settings.

### Current limitations
This is not yet an App Store-ready release. A successful simulator build, real-device testing, Apple signing, privacy review, and native integration tests for imports, exports and Zebra printer networking are still required. The current native shell deliberately does not replace the existing editor.

## In-app camera, scanning and card templates

The roadmap now includes an in-app camera, iPhone document/card scanning, Photos/Files import, compatible Wi-Fi network scanner support, and a physical-size card-template workspace with front/back sides, bleed and safe-area guides. Captured scans are inserted as editable layers on the active card artboard. Network scanning is model/protocol dependent; Zebra ZC300 is a card printer, not a document scanner. See [the camera, scanning and card-template workflow](docs/camera-scanning-card-template-workflow.md).

## Phone-to-phone sharing
The roadmap includes a consent-based tap-like handoff between phones. Because iOS does not expose generic app-to-app NFC peer transfer, KERTO will use BLE proximity discovery with a dynamic QR / secure HTTPS handoff fallback, and optional NDEF tags only as launch triggers. See [the phone-to-phone design](docs/phone-to-phone-sharing.md).

## Precision masks and hologram studio
KERTO's editor roadmap includes precise freehand, lasso, shape and color-range selection; non-destructive alpha masks; edge refinement; transparent PNG export; and independently editable hologram/foil layers clipped to the exact selected region. The original artwork remains intact outside the mask. See [the precision mask and hologram design](docs/precision-mask-and-hologram-studio.md).

## Slovak interface and AI assistant
Slovak is the default product language, including tooltips, contextual explanations, tutorials, errors, settings, import/export and the AI assistant. Every tool should explain what it does and how to use it. The integrated KERTO AI assistant is planned to explain, advise, analyze the active design and propose reversible editor operations, with user confirmation before applying changes. See [the Slovak interface and AI assistant specification](docs/slovak-interface-and-ai-assistant.md).

## Chat and floating voice assistant
KERTO AI has two modes sharing one conversation: a full chat window and a voice-first mode. The existing web studio now includes a floating microphone control, a compact answer overlay, browser speech recognition where supported, and spoken playback where available. The overlay can open the existing chat and hides after the spoken response. This is an initial browser-side interaction prototype: the production AI service and native iOS speech bridge are not connected yet. Recording is explicitly started and visibly indicated. See [the chat and voice assistant specification](docs/chat-and-voice-assistant.md).
