# KERTO — Chatovací a hlasový režim asistenta

## Požiadavka používateľa

KERTO AI musí ponúkať dva rovnocenné režimy, medzi ktorými používateľ slobodne prepína. Zatvorenie chatovacieho okna nesmie vypnúť asistenta.

## 1. Chatovací režim
- Plnohodnotné chatovacie okno s históriou konverzácie.
- Písanie otázok a čítanie odpovedí.
- Možnosť poslať obrázok alebo povolený kontext aktuálneho návrhu.
- Prepínač na prechod do hlasového režimu.

## 2. Hlasový režim
- Po zatvorení chatovacieho okna zostane na plátne malá elegantná plávajúca značka mikrofónu.
- Klepnutím používateľ spustí hlasovú otázku.
- Asistent odpovedá prirodzeným slovenským hlasom.
- Počas odpovede môže byť nad kartou zobrazený krátky textový prepis v kompaktnom plávajúcom paneli.
- Panel sa po odpovedi automaticky skryje; pracovná plocha zostáva na mieste a nič neprekrýva natrvalo.
- Dostupné ovládanie: zastaviť počúvanie, prerušiť hlasovú odpoveď, zopakovať odpoveď a otvoriť chat.
- Mikrofón má jasné stavy: pripravený, počúvam, spracúvam, hovorím a chyba.
- Používateľ môže chat znovu otvoriť kedykoľvek, bez straty konverzácie.

## Kontext a bezpečnosť
- Asistent odpovedá po slovensky a rozumie aktuálnemu nástroju a dokumentu iba v rozsahu povolenom používateľom.
- Mikrofón sa aktivuje vedomým klepnutím; žiadne skryté nepretržité počúvanie.
- Po skončení požiadavky sa nahrávanie zastaví.
- Viditeľný indikátor nahrávania, možnosť okamžitého zrušenia.
- Citlivý obsah dokumentu sa nesmie posielať do AI bez jasného súhlasu používateľa.
- Editor zostáva plne použiteľný, aj keď AI služba nie je dostupná.

## Technické rozdelenie
- Natívna iOS vrstva rieši oprávnenie mikrofónu, zachytenie zvuku a prehrávanie odpovede.
- Grafické štúdio zobrazuje plávajúcu ikonu a dočasný panel odpovede nad plátnom.
- Chat a hlasový režim zdieľajú jednu konverzáciu a kontext, nie dve oddelené identity asistenta.
- Zmeny v dokumente sa vykonávajú len cez validované editorové operácie; dôležité zmeny vyžadujú potvrdenie a musia byť vratné.
- Tajné API kľúče sú iba na zabezpečenom serveri, nikdy v aplikácii.

## Akceptačné kritériá
- Používateľ môže zavrieť chat a naďalej používať hlasového asistenta cez mikrofón.
- Chat možno znovu otvoriť bez straty histórie.
- Hlasová odpoveď sa prehrá po slovensky a dočasný textový panel po odpovedi zmizne.
- Plátno si zachová aktuálny stav, zoom, výber a vrstvy.
- Používateľ má vždy kontrolu nad mikrofónom a prehrávaním.
