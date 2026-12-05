# KERTO — Plávajúci hlasový asistent

## Cieľ
AI asistent je dostupný priamo nad pracovnou plochou grafického štúdia. Používateľ nemusí otvárať samostatné chatovacie okno ani opustiť rozpracovanú kartu. Malá ikona mikrofónu zostáva dostupná v rohu editora.

## Základný priebeh
1. Používateľ klepne na ikonu mikrofónu.
2. Aplikácia zobrazí stav počúvania a viditeľnú indikáciu nahrávania.
3. Používateľ položí otázku prirodzenou slovenčinou.
4. Asistent spracuje otázku s povoleným kontextom aktívneho nástroja, výberu a dokumentu.
5. Odpovie hlasom a zároveň zobrazí krátku textovú odpoveď v malom plávajúcom paneli nad plátnom.
6. Panel sa po odpovedi automaticky skryje. Používateľ môže odpoveď zastaviť, zopakovať alebo rozbaliť.
7. Editor zostane na tom istom mieste a zachová zoom, výber, vrstvy aj rozpracované úpravy.

## Rozhranie
- Trvalo dostupná malá ikona mikrofónu, nie veľké chatovacie okno.
- Stavy: pripravený, počúvam, spracúvam, odpovedám, chyba/nedostupné.
- Jemná zvuková vlna počas počúvania a hovorenia.
- Kompaktný panel s krátkou odpoveďou, ktorý nezakrýva dôležitú časť karty.
- Automatické zmiznutie po odpovedi; možnosť pripnúť panel alebo otvoriť plnú konverzáciu.
- Tlačidlo na prerušenie odpovede a zopakovanie otázky.
- Všetky popisy a hlasové odpovede predvolene po slovensky.

## Kontextová inteligencia
Ak používateľ pracuje s maskou, hologramom, vrstvou alebo exportom, asistent má vedieť, ktorý nástroj je aktívny, a vysvetliť ho. Kontext sa poskytuje iba v nevyhnutnom rozsahu a podľa oprávnení používateľa. Pred odoslaním obrázka alebo citlivých údajov do AI sa musí jasne oznámiť, aké údaje sa posielajú, a vyžiadať súhlas.

## Hlasové ovládanie zmien
Asistent môže navrhovať operácie ako „nastav priehľadnosť vybratej oblasti na 40 percent“ alebo „pridaj hologram do tejto masky“. Pred vykonaním významnej zmeny ukáže potvrdenie alebo náhľad. Všetky zmeny musia byť vratné a vykonané cez validované funkcie editora.

## Súkromie a ovládanie
- Mikrofón sa aktivuje po vedomom klepnutí.
- Po ukončení požiadavky sa nahrávanie zastaví.
- Viditeľný indikátor mikrofónu počas nahrávania.
- Používateľ môže kedykoľvek stlačiť Stop alebo zrušiť otázku.
- Žiadne skryté nepretržité počúvanie.
- Jasne uviesť, či sa zvuk spracúva v zariadení alebo cez zabezpečenú službu.
- API kľúče a tajomstvá nesmú byť uložené v klientovi.

## Technická architektúra
- Natívna vrstva iOS: oprávnenie mikrofónu, zachytenie zvuku, prehrávanie hlasovej odpovede a stavové indikátory.
- Webové štúdio: kompaktný overlay nad plátnom, ktorý zachová stav editora.
- Most medzi natívnou a webovou vrstvou: úzko definované správy pre hlasovú reláciu, prepis, odpoveď a bezpečné editorové akcie.
- Serverová vrstva: autentifikácia, bezpečné volanie AI služieb, limity a ochrana tajomstiev.
- Prístupnosť: VoiceOver, textový prepis a možnosť vypnúť hlasové odpovede.

## Akceptačné kritériá
- Používateľ položí otázku jedným klepnutím na mikrofón bez otvorenia chatu.
- Odpoveď sa zobrazí v kompaktnom overlayi a zaznie po slovensky.
- Overlay po odpovedi zmizne a plátno zostane v rovnakom stave.
- Používateľ môže odpoveď prerušiť alebo zopakovať.
- Počas nahrávania je viditeľný stav mikrofónu a nahrávanie sa po požiadavke zastaví.
- Hlasová funkcia neblokuje existujúce grafické štúdio.
- Pri výpadku siete editor funguje ďalej a asistent oznámi nedostupnosť.
