KERTO CARD – Zebra ZC300 Driver Packages
==========================================

The desktop application supports optional vendor-driver packaging.

Windows package:
  DZCG.01.11.00.00.exe
  Place at drivers/windows/DZCG.01.11.00.00.exe

macOS package:
  Signed_Zebra_ZC_Card_Printer_Mac_Driver-DZCG.1.0.10.0.pkg
  Place at drivers/macos/Signed_Zebra_ZC_Card_Printer_Mac_Driver-DZCG.1.0.10.0.pkg

When present at build time, these files are copied into the desktop installer.
The Print Studio checks the actual packaged files before offering local installation.
If a package is absent, the app opens Zebra's official support page instead.

Official support:
https://www.zebra.com/us/en/support-downloads/printers/card/zc300.html

Installation guidance:
- Disconnect the printer USB cable before installing the driver.
- On Windows, approve the administrator prompt.
- On macOS, complete the signed PKG installer and approve any required system prompts.
- Reconnect the printer only when the installer instructs you to do so, then refresh printers in KERTO CARD.

Important:
Vendor installers are not committed to this repository. The supplied Windows EXE and macOS PKG must be staged in the paths above before building if they are to be bundled. KERTO CARD does not claim an installer is bundled when the file is absent.
