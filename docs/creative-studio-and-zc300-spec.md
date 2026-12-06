# KERTO CARD – visual studio and Zebra ZC300 integration specification

This document records the product direction and the verified device constraints. It is an implementation specification, not a claim that printer integration is already complete.

## 1. Brand system – mandatory across the entire product

The entire KERTO CARD experience uses one consistent black-and-gold identity. This applies to the Home Screen icon, launch experience, native navigation, every module, editor panels, card mockups, export screens, printer status and onboarding.

- Base: deep black / graphite surfaces with restrained dark-gold gradients.
- Accent: warm metallic gold for primary actions, selection, focus and important status; champagne gold for secondary highlights.
- Text: white for primary content and muted warm grey for secondary content.
- Avoid unrelated blue, purple, cyan or bright multicolour accents in standard controls and panels. A holographic artwork layer may simulate spectral reflection inside the artwork itself, but the KERTO interface and logo remain black and gold.
- The KERTO CARD wordmark and the paired-card brand mark should appear consistently in the main dashboard, studio, card artwork, module headers and key export/print previews. Do not stamp the logo over every customer artwork element; provide a deliberate, editable brand layer so the user controls its placement.
- All sample card designs use the same black-and-gold palette and carry the KERTO CARD brand mark.

## 2. App icon and identity

iOS does not provide a continuously animated Home Screen app icon. KERTO will therefore use:
- A layered, dimensional 1024 × 1024 primary icon: two offset premium cards, dark graphite/black base, restrained gold foil edge and a subtle holographic spectrum.
- Dark and tinted appearance variants that preserve the same recognizable card motif.
- Optional alternate static icons (for example, a single rotating-card pose or two-card composition) only if the user chooses them in KERTO Settings. iOS will display the system icon-change confirmation.
- The live rotating card animation belongs inside the app, not on the Home Screen icon.

## 3. KERTO Creative Studio – target capabilities

The studio should be a professional, non-destructive card-artwork environment. It must preserve the existing web editor while native capabilities are integrated in stages.

### Canvas and precision
- CR80 card preset and custom dimensions, physical units (mm/inches), pixel dimensions and DPI.
- Front/back artboards with linked alignment guides and safe areas.
- Pinch zoom, two-finger pan, fit-to-screen, rotation and pixel-level inspection.
- Rulers, grids, snap guides, bleed, trim and safe-area overlays.
- Layers, groups, reorder, lock, hide, rename, duplicate and opacity/blend controls.
- Undo/redo history and autosave/recovery.

### Artwork and effects
- Vector shapes, text, paths, gradients, image placement/crop, masks and non-destructive adjustment layers.
- Holographic/rainbow foil artwork, metallic gradients, spot-colour guides and simulated reflective finishes.
- Watermark artwork: repeating patterns, low-opacity logos, micro-patterns, fine-line backgrounds, serialised text and UV/foil effect simulation where the final print process supports it.
- QR/barcode and variable-data fields for legitimate membership, loyalty and event cards.
- Asset library, templates, swatches, typography controls and reusable brand kits.
- Transparent PNG, high-quality print PDF and project-package export with explicit output dimensions and DPI.

### Watermark distinction
A visual watermark or fine-line design printed in ordinary colour is a graphic feature, not a cryptographic or tamper-proof security feature. KERTO must label simulated hologram/foil/UV effects honestly and must not imply that a printed design is an authentic government, payment or access credential security feature.

## 4. Zebra ZC300 – verified baseline

Zebra's ZC300 specification lists:
- 300 dpi print resolution.
- Nominal image size 1006 × 640 pixels.
- USB 2.0 and built-in 10/100 Ethernet as standard.
- 802.11ac Wi-Fi as an optional interface, not universal on every ZC300.
- Dye-sublimation thermal transfer direct-to-card printing.
- Full-colour or monochrome output and single- or dual-sided variants.
- Edge-to-edge printing on standard CR-80 media.
- Optional/field-upgradeable card flipper for dual-sided printing.

Before enabling a transport, KERTO must identify the exact printer configuration and confirm Wi-Fi is actually installed and provisioned. Do not assume every ZC300 has Wi-Fi or duplex hardware.

## 5. Printer workflow to implement

1. Discover or manually add the printer on the same local network; allow manual IP entry as a fallback.
2. Show connection state, model, serial/firmware when available, and selected interface.
3. Query printer readiness/status before accepting a job; surface cover-open, ribbon/media, card-feed and communication errors where the supported interface reports them.
4. Prepare a print job with front/back previews, CR80 size, 300 dpi target, bleed/safe-area checks, colour/monochrome choice, number of copies and duplex only when the printer has the required flipper.
5. Convert artwork into the printer's supported image/job format and preserve orientation and edge-to-edge dimensions.
6. Send a single test card first; show job progress and allow cancellation only where the protocol supports it.
7. Record job result locally without storing sensitive cardholder data unnecessarily.

## 6. Integration strategy and constraints

- Evaluate Zebra's Card Printer SDK first for ZC300-specific controls, status, card handling and any supported encoding operations.
- Evaluate the iOS Link-OS API separately. Zebra's iOS API documents TCP/IP printing, graphics and printer status for supported Zebra devices; its general existence does not itself prove ZC300 card-printer compatibility.
- If the current iOS SDK does not expose the required ZC300 card-printer functions, use a small, authenticated desktop/network print bridge running a supported Zebra card-printer SDK. The iPhone app will submit a validated print job to that bridge over authenticated HTTPS on the local network.
- Never hardcode a generic raw TCP port or assume a command language until Zebra's current ZC300 SDK/manual confirms it for the exact firmware.
- Keep all network I/O off the main/UI thread, protect printer credentials, use TLS/authentication for any bridge, and do not expose printer administration to the public internet.
- Separate print artwork from electronic encoding. Magnetic stripe or chip encoding is only available if the exact printer has the optional encoder hardware, required SDK/API support and authorised credentials. A printed image does not encode a chip.

## 7. Acceptance tests before claiming support

- Detect the exact ZC300 model and actual interface configuration.
- Connect over the user's confirmed Wi-Fi/Ethernet setup and recover cleanly after disconnect.
- Read status and display meaningful printer errors.
- Print a calibration/test image at the correct CR80 orientation and 300 dpi.
- Verify front-only printing and duplex printing only on a verified dual-sided unit with card flipper.
- Verify colour, black panel and any specialty ribbon behaviour against the installed ribbon and driver/SDK.
- Verify edge-to-edge alignment and repeatability with multiple physical cards.
- Confirm all printer operations work on a physical iPhone and do not block the UI.
- Confirm any SDK, entitlement, privacy, App Store and Zebra app-registration requirements before release.

## 8. Implementation status

The repository currently has a placeholder Zebra module, not a verified ZC300 network-printing implementation. This specification is the approved engineering direction. The next implementation step is to inspect the actual ZC300 SDK package/release notes and determine which direct iOS functions are supported; only then should transport and job code be committed.
