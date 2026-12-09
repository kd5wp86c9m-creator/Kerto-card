# KERTO Zebra Control – Windows 7 x86

Toto je zdrojový projekt natívneho lokálneho mosta pre 32-bitový Windows 7. Cieľový framework je .NET Framework 4.8 a platforma x86. Windows 7 musí mať Service Pack 1 a aktualizácie potrebné pre .NET 4.8.

## Build
Projekt sa zostavuje na Windows počítači s Visual Studio Build Tools / MSBuild a .NET Framework 4.8 Developer Pack:

`msbuild native\\KertoZebraControl\\KertoZebraControl.csproj /p:Configuration=Release /p:Platform=x86`

Výstup: `native/KertoZebraControl/bin/Release/KertoZebraControl.exe`

## Použitie
1. Nainštaluj oficiálny Zebra ZC100/300 Windows driver v správnej architektúre.
2. Pripoj ZC300 cez USB alebo ju nastav v rovnakej LAN/Wi-Fi sieti a pridaj ju vo Windows ako sieťovú tlačiareň.
3. Spusť KertoZebraControl.exe. Program sa zobrazí v oznamovacej oblasti.
4. Lokálne API počúva iba na 127.0.0.1:17843:
   - GET /api/health
   - GET /api/printers
   - GET /api/status?printer=...
   - POST /api/print

## Dôležité obmedzenia prototypu
- Tento x86 most zatiaľ používa Windows PrintDocument a WMI; nejde o plnú implementáciu Zebra Card Printer SDK.
- Stav pásky, firmware, laminátora, zostávajúcich snímok a špecializované panelové nastavenia sa zatiaľ nečítajú priamo z hardvéru.
- Tlačová úloha je odovzdaná ovládaču Windows; treba otestovať CR80, okraje, duplex a farebné panely na konkrétnej ZC300.
- Wi-Fi funguje cez Windows sieťovú tlačiareň, ak má tlačiareň Wi-Fi modul. ZC300 má štandardne Ethernet; Wi-Fi je voliteľná výbava.
- Pred distribúciou je potrebné projekt zostaviť, otestovať na Windows 7 SP1 x86 a podpísať inštalátor. Tento zdrojový kód nie je hotový podpísaný inštalačný balík.
