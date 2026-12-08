# KERTO CARD – sprievodca panelmi pások Zebra ZC300

Tento sprievodca rozlišuje skutočné panely podporovaných pások od grafických simulácií v KERTO CARD. Dostupnosť konkrétneho SKU závisí od regiónu a variantu tlačiarne. ZC300 je určená na originálne pásky Zebra.

## Základné panely

- **Y – Yellow:** žltá zložka farebného obrazu.
- **M – Magenta:** purpurová zložka farebného obrazu.
- **C – Cyan:** azúrová zložka farebného obrazu.
- **K – Resin Black:** živicová čierna pre ostrý text, linky a čiarové/QR kódy; tlačí binárne čierne/biele dáta.
- **Kd – Dye Black:** čierna farbivová zložka pre plynulé sivé tóny a monochromatické fotografie.
- **Kr – Resin Black:** živicová čierna v kombinácii KrO.
- **O – Overlay:** priehľadný ochranný overlay proti UV vyblednutiu a oderu; nejde o holografickú fóliu.
- **P – Pearlescent:** perleťový panel s farebne meniacim sa vzhľadom; vhodný pre skrytý znak, logo alebo ornament.
- **Sr – Silver resin:** strieborná živicová vrstva pre metalické efekty a podtlač.
- **D – Dye panel:** farebivová čierna vrstva v špeciálnej kombinácii SrDYMCKO.
- **L1/L2 – Laminate panels:** dve špeciálne hrubšie ochranné vrstvy v YMCKLL; pri správnom bitmapovom nastavení môžu vytvoriť watermark/bezpečnostný motív, ktorý fluoreskuje pod UV svetlom.

## Pásky a typické použitie

| Páska | Panely / použitie |
|---|---|
| YMCKO | Y, M, C, K, O – štandardná farebná karta s ochranným overlayom |
| YMCKOK | Y, M, C, K, O, K – druhý K panel pre podporovanú obojstrannú konfiguráciu |
| ½ YMCKO | polovičná šírka farebných Y/M/C panelov; vhodná pre dizajn s menšou farebnou plochou |
| YMCPKO | Y, M, C, P, K, O – perleťové bezpečnostné prvky |
| SrDYMCKO | strieborný panel, dye black, Y/M/C/K a O – metalické podtlače a 3D-pôsobiace efekty |
| YMCKLL | Y/M/C/K + dve L vrstvy – odolnejšia ochrana a bitmapové bezpečnostné prvky |
| KrO | živicová čierna + overlay – odolný text a kódy |
| KdO | čierna farbivová + overlay – plynulé sivé tóny a monochromatické fotografie |
| Monochrome K / gold / silver / white / red / blue | jednofarebná tlač podľa konkrétneho SKU |

## Triky a príprava grafiky

1. **QR kód a mikrotext:** použiť K/Kr, vysoký kontrast, čisté hrany a skúšobnú tlač; živicová K vrstva nie je určená na plynulé fotografické tóny.
2. **Perleťové logo:** v YMCPKO vytvoriť samostatnú bitmapovú masku pre P panel. K a P motívy podľa odporúčania ovládača neprekrývať.
3. **Strieborný podtlač:** v SrDYMCKO vytvoriť samostatnú masku pre Sr panel; striebro môže pokrývať celú kartu alebo konkrétny tvar, pod ktorý sa následne tlačí farebná grafika.
4. **UV watermark:** pri YMCKLL použiť bitmapový motív na L paneli a následne overiť fluorescenciu UV lampou na fyzickej karte.
5. **Ochranné výrezy:** O/L panel možno v ovládači smerovať na celú plochu, definované oblasti alebo oblasti mimo zón; ponechať voľné oblasti pre čip a magnetický prúžok podľa konkrétneho média.
6. **Half-panel úspora:** ½ YMCKO používa farebné panely užšie než K/O. Farebnú grafiku umiestniť do tlačiteľnej šírky a overiť offset v ovládači.

## Dôležité obmedzenia

- Fyzická holografická fólia nie je štandardný farebný panel YMCKO/ YMCKOK. Vyžaduje kompatibilný holografický laminát/overlay a laminovací modul alebo externý proces.
- Perleťový panel P, strieborný Sr a L panely majú samostatné nastavenia v ovládači. Bežný PNG náhľad ich fyzický vzhľad nevie verne simulovať.
- Samostatné P/S/L masky musia byť odovzdané tlačovej ceste spôsobom podporovaným ovládačom. Export bežného farebného PNG ich automaticky neoddelí.
- Typ pásky zobrazený v ovládači nie je automaticky dostupný pre webovú PWA. KERTO potrebuje overenú natívnu/SDK alebo hostiteľskú integráciu na čítanie stavu a posielanie špeciálnych obrazových dát.
- Pred sériovou výrobou vytlačiť testovaciu kartu a overiť nastavenie ovládača, kombináciu strán, zarovnanie a intenzitu.

## Oficiálne zdroje

- Zebra ZC300 datasheet: https://www.zebra.com/us/en/products/spec-sheets/printers/card/zc300-series.html
- Zebra ZC300 support/downloads: https://www.zebra.com/us/en/support-downloads/printers/card/zc300.html
- Zebra ZC100/300 Windows Driver User Guide: https://www.zebra.com/content/dam/support-dam/en/documentation/unrestricted/guide/software/zc100-zc300-series-win-driver-ug-en.pdf
- Zebra ZC100/300 macOS Driver User Guide: https://www.zebra.com/content/dam/support-dam/en/documentation/unrestricted/guide/software/zc100-zc300-series-mac-driver-ug-en.pdf
