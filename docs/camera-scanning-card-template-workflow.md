# KERTO CARD — Camera Capture, Document Scanning & Card-Template Workspace

## Primary device target

The first physical-device camera and scanning validation target is **iPhone 18 Pro**. Use Apple's native camera and VisionKit document-scanning frameworks where supported by the app's deployment target. Do not assume undocumented camera or scanner capabilities: verify behavior on the actual iPhone 18 Pro and record the tested iOS version. Keep Photos and Files import as fallbacks.

## Product goal

A user must be able to create and edit a card-sized design entirely inside KERTO CARD on iPhone. Capture and scanning are first-class ways to bring source artwork into the editor; they must not force the user to leave the app. The existing web studio remains available and must not be replaced.

The primary workflow is **choose a card template → capture/import/scan → fit the source to the card canvas → edit as layers → preview → export/print**.

## Main entry points

Add a prominent **Nový projekt** action with:
- **Nová karta zo šablóny** — choose a blank or saved card template.
- **Odfotiť** — open the in-app camera capture flow.
- **Skenovať dokument/kartu** — open the iOS document scanner when available.
- **Importovať fotografiu** — choose one or more images from Photos.
- **Importovať súbor** — choose supported images/PDFs from Files.
- **Skenovať zo sieťového skenera** — discover/connect to a compatible network scanner; show this only when a supported scanner is available/configured.

All capture and import flows return the asset directly to the active KERTO project.

## Card-template workspace

The editor opens on a real card artboard, not a generic photo canvas.

Template properties:
- Width and height in millimetres, with a physical-size preview and pixel dimensions at the selected print resolution.
- Standard ID-1 / CR80 card preset: 85.60 × 53.98 mm, plus custom dimensions.
- Landscape/portrait orientation, front/back sides, bleed and safe-area guides.
- Optional corner-radius and print-margin guides.
- Saved reusable templates with named editable layers and optional front/back artwork.
- Zoom, pan, fit-to-screen, rulers, alignment guides and snapping.
- A visible distinction between the physical card edge, bleed, safe area and printable area.

Do not silently stretch source artwork. Offer **Fit**, **Fill/crop**, **Keep proportions**, **Perspective-correct**, and manual scale/position controls. Show a preview of any crop before applying it.

## In-app camera capture

Use the native iPhone camera inside KERTO:
- Capture a photo without leaving the app.
- Camera permission request with a clear Slovak explanation.
- Focus/exposure controls, flash toggle, retake and confirm.
- Optional live card-edge guide to help align a physical card.
- After capture, allow crop, rotate, perspective correction, glare/shadow cleanup and background removal as separate reversible operations.
- Preserve the untouched original as a source asset; edits are non-destructive.
- Insert the corrected result as a new image layer on the active card artboard.

If camera access is denied or unavailable, provide Photos and Files import alternatives.

## Document and physical-card scanning

Use Apple's VisionKit document camera (where supported) for in-app multi-page capture:
- Detect page/card boundaries, crop, deskew and perspective-correct.
- Allow retake, rotate, reorder and confirm.
- For a card scan, present a card-shaped crop guide and let the user confirm the detected corners.
- Import the result directly as a layer or as a new project background.
- Keep front and back scans as separate, clearly named assets when both sides are captured.

A phone camera is not a calibrated flatbed scanner. Show a short quality hint for reflections, blur, low light and curved cards; let the user correct the result manually.

## Network scanner / multifunction printer support

Provide a separate **Network Scanner** source for compatible devices on the same Wi-Fi network. Prefer standards-based eSCL/AirScan discovery and scanning when the scanner explicitly supports it. Device discovery must be permission-based and must not assume that every printer exposes a scanner interface.

Requirements:
- Discover compatible scanners on the local network, show make/model and connection state, and let the user select a device.
- Configure available options reported by the scanner (resolution, colour/grayscale, source/flatbed/ADF, page size and duplex where supported).
- Start a scan, show progress, handle cancellation/errors, and import completed pages into the current KERTO project.
- Offer a card-size crop/perspective correction step before placing the scan on the card artboard.
- Remember a user-selected scanner only with consent and provide a way to forget it.
- If the scanner is not compatible or discovery fails, explain that the user can scan with the iPhone camera or scan to Files/Photos and import the result.

Do not claim universal compatibility. Network scanning depends on the exact scanner model, firmware, protocol and Wi-Fi network. Zebra ZC300 is a card printer, not a document scanner; printer connectivity and scanner connectivity are separate capabilities. Zebra print support must be implemented and tested separately.

## Editing after capture

Every captured/imported scan becomes an editable asset/layer:
- Move, scale, rotate, crop and perspective-adjust within the card artboard.
- Add independent text, image, vector, shape, background, foil and hologram-preview layers.
- Keep masks and effects non-destructive; retain the original captured file.
- Front/back card sides remain separate but linked in one project.
- Undo/redo, autosave and project reopen must preserve source assets, transformations and layer order.
- Export print-ready PDF and PNG at the chosen physical size/resolution; preserve transparency when requested.
- Show bleed/safe-area preview and a print proof before sending to a printer.

## Privacy and permissions

- Camera, Photos, Files and local-network access are requested only when the user starts the relevant action.
- Explain each permission in Slovak and provide a usable alternative if declined.
- Keep captures local to the device by default; do not upload scans to a server unless a clearly explained feature requires it and the user consents.
- Do not store camera frames or scans longer than needed without the user's explicit save action.

## Legitimate-use boundary

KERTO's card templates and editing tools are for original designs and cards the user is authorized to reproduce or manage, such as club, membership, loyalty, event, business and personal project cards. Do not provide templates or workflows intended to forge, alter, clone or impersonate government identity documents, payment cards, credentials or security features. NFC reading and visual hologram previews must not be represented as cloning a protected chip or creating genuine anti-counterfeit security.

## Suggested implementation sequence

1. Add the card-artboard/template model and a Slovak **Nový projekt** source picker.
2. Implement native camera capture and Photos/Files import; pass the resulting asset into the current editor through a versioned bridge.
3. Add VisionKit document/card scanning, crop, deskew and perspective correction.
4. Implement network scanner discovery and eSCL scanning for verified compatible models; maintain camera/import fallback.
5. Add front/back artboards, physical dimensions, bleed/safe areas and print-resolution export.
6. Test on real iPhones and actual scanner/printer models; do not mark hardware support complete based only on simulator builds.

## Acceptance criteria

- A user can create a blank card project from a template entirely in the iPhone app.
- A user can capture a photo, scan a document/card, or import a photo/file without leaving KERTO.
- A completed capture appears as an editable layer on the active card artboard.
- Perspective/crop changes are previewable, reversible and do not destroy the original.
- A compatible network scanner can be discovered and its scan imported; unsupported devices receive a clear explanation and fallback.
- A saved project reopens with its template, dimensions, front/back sides, source assets and layer transforms intact.
- PNG/PDF output uses the requested physical card dimensions and selected print resolution.
- Existing web studio functionality remains available and is not regressed.
