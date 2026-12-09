# Zebra ZC300 SDK integration notes

## What was inspected

The supplied archive is `SDK_PC-.NET-Card_v3.01.332.zip`. Its desktop sample projects target `net8.0-windows10.0.17763.0` and use WPF/Windows Forms. The sample references `SdkApi.Card.Core`, `SdkApi.Card.Desktop`, `SdkApi.Core`, `SdkApi.Desktop`, and `SdkApi.Desktop.Usb`.

## Compatibility boundary

The supplied .NET desktop sample is built for Windows 10 1809 or later and .NET 8. It is not a drop-in bridge for the existing Electron 22 Windows 7 x86 build. Do not package those binaries into the Windows 7 build or claim SDK-level status/encoding support there without a separately supported legacy SDK and runtime.

## Current application integration

KERTO CARD currently submits CR80 PNG artwork through the operating system print subsystem. This supports ordinary print jobs only; it does not prove access to firmware-level ribbon, sensor, cleaning, encoding, or error telemetry.

## Next implementation stage

Build and test a separate Windows 10/11 x64 native helper against the supplied SDK. Start with device discovery and read-only printer status, then add validated media/ribbon telemetry and job monitoring. Keep the Electron IPC contract versioned and capability-based. The existing Windows 7 x86 build must continue using the system driver path unless Zebra provides a compatible SDK for that platform.

## Driver packaging

The build can package optional vendor installers from `drivers/windows/` and `drivers/macos/` when the exact installer files are present. Those vendor binaries are intentionally not committed to this repository. The UI checks actual file presence and does not claim that an absent installer is bundled.
