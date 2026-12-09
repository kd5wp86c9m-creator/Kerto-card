# KERTO ZEBRA CONTROL – bridge integration contract

## Goal
Connect the KERTO CARD web UI to an installed, official Zebra ZC100/300 driver through a separately installed native desktop companion. A web/PWA page cannot install kernel/system printer drivers or access arbitrary USB printer interfaces on its own.

## Supported architecture
- KERTO CARD UI: ribbon profile selection, front/back artwork, layer masks, preview and job queue.
- KERTO Print Bridge (Windows/macOS native companion): local authenticated IPC/localhost endpoint or desktop-app IPC.
- Official Zebra ZC100/300 driver: owns device communication, ribbon authentication, print preferences, panel extraction and hardware diagnostics.
- Zebra Card Printer SDK: use for device status/control where supported; use the OS print pipeline and driver preferences for raster/card print jobs.

## Proposed bridge API exposed to the UI
The UI looks for `window.kertoZebraBridge` with:
- `getStatus()`: returns { printerModel, connected, interface, driverVersion, firmwareVersion, ribbonProfile, ribbonPartNumber, ribbonImagesRemaining, duplex, laminator, statusCode, statusText }.
- `configurePrint({ printer, ribbonProfile, manualRibbonOverride, panels, side, mode })`: validates requested profile against driver and device capabilities, applies supported print preferences, returns the applied settings and any warnings.
- `print({ printer, ribbonProfile, panels, front, back, duplex })`: validates and submits a job through the installed driver/SDK; returns a job ID and state.
- Optional future methods: `getCapabilities()`, `getJobStatus(jobId)`, `cancelJob(jobId)`, `runTestCard()`, `getDiagnostics()`, `getSupplies()`.

## Manual ribbon selection behavior
Manual selection is an application-side expected-media profile. It is useful when automatic identification is unavailable or inaccurate, so the operator can prepare the intended job and panel artwork. It must not disable or bypass the printer's physical ribbon authentication, compatibility checks, jam sensors, cover sensors, or safety interlocks. The bridge must ask the driver to apply only settings supported by that exact printer/driver/ribbon combination. If the printer rejects the ribbon or reports an incompatible SKU, the UI must stop and show the hardware error.

## Required printer settings
- Card source and destination
- Card size / image size (CR80 default 1006 × 640 px for ZC300)
- Front/back and duplex mode, subject to installed flipper
- Ribbon type and ribbon combination, as exposed by the driver
- Front K extraction / Back K extraction
- Front overlay / Back overlay
- Color correction and black-panel quality
- Magnetic encoding, only when encoder hardware is installed
- Smart-card/contactless encoding, only when corresponding encoder hardware is installed
- Laminator and laminate selection, only when physically installed and supported
- Printer status, firmware, driver version, interface, ribbon part number and remaining images
- Job status, error details, test card, calibration and diagnostics

## Security and reliability
- Bind local bridge only to loopback or use desktop-app IPC; never expose unauthenticated printer control to the public internet.
- Require explicit user confirmation before printing or encoding.
- Do not silently retry a failed card job; a card may already have been partially processed.
- Keep an audit record of selected profile, actual detected profile, driver response and job result.
- Report detected and manually selected ribbon separately.
- Do not promise that manual selection can make an incompatible physical ribbon work.

## Current state in this branch
The KERTO UI includes manual ribbon profile selection, panel explanation and an optional bridge interface. The native companion is not included or installed by this web-only branch, so actual driver configuration and direct printing remain unavailable until the bridge is implemented, signed, installed and tested against the user's exact ZC300, OS and driver version.
