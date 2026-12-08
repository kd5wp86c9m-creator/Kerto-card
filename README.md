# KERTO CARD

Prémiové grafické štúdio klubových a členských kariet v čierno-zlatom dizajne, s existujúcim webovým editorom a natívnym iOS základom.

## Aktuálne grafické štúdio

Pôvodné webové štúdio zostáva zachované. Editor podporuje prednú a zadnú stranu, samostatné textové, obrazové a tvarové vrstvy, ich presúvanie, rozmery, rotáciu a priehľadnosť.

### Fotografické výbery
- Voľné označovanie štetcom s nastaviteľnou veľkosťou.
- Polygonálne laso na výber nepravidelných oblastí.
- Obdĺžnikový a eliptický výber.
- Čarovná palička na súvislé oblasti podobnej farby s nastaviteľnou toleranciou.
- Pridávanie, odoberanie a invertovanie výberu.
- Vrátenie posledných krokov výberu.
- Zmäkčenie okrajov alfa masky.
- Vyrezaná oblasť sa vloží ako samostatná priehľadná PNG vrstva; pôvodná fotografia zostáva zachovaná.

### Úpravy obrazu a vrstiev
Jas, kontrast, sýtosť, odtieň, sépia, rozostrenie a nepriehľadnosť. Filtre sa zohľadňujú aj pri PNG exporte.

## Export pre Zebra ZC300

ZC300 používa 300 dpi a špecifikovaný obrazový raster **1006 × 640 px**. KERTO exportuje PNG v tomto rozmere a zachováva filtre vrstiev. Oficiálne parametre: [Zebra ZC300](https://www.zebra.com/us/en/products/spec-sheets/printers/card/zc300-series.html).

PDF/tlačový dialóg používa rozmer CR80. Presné zarovnanie okrajov sa môže líšiť podľa ovládača a nastavenia tlačiarne; pred sériovou výrobou odporúčame skúšobnú kartu.

PDF workflow podporuje tlač oboch strán ako dvoch strán CR80 výstupu.

V natívnej aplikácii je zatiaľ dostupná diagnostika dosiahnuteľnosti tlačiarne v lokálnej sieti (TCP port 9100). **Nie je to ešte priame odoslanie tlačovej úlohy**: na to treba overenú kompatibilnú tlačovú cestu/SDK alebo hostiteľský ovládač. ZC300 má USB/Ethernet; Wi‑Fi je voliteľná konfigurácia.

## Natívna aplikácia pre iPhone a Mac

Projekt obsahuje dva samostatné natívne ciele: iOS aplikáciu pre iPhone a macOS aplikáciu pre MacBook. Obe používajú existujúce grafické štúdio.

### macOS aplikácia

- Samostatné okno macOS s natívnym horným panelom.
- Navigácia späť/dopredu, obnovenie a režim celej obrazovky.
- Podpora macOS 13 Ventura a novších.
- Výber a import súborov cez systémové rozhranie WebKit.
- GitHub Actions zostavuje aplikáciu a pripravuje ZIP artefakt `KERTO-CARD-macOS`. Tento automatický build zatiaľ nie je podpísaný ani notársky overený na verejnú distribúciu.

### Natívna iOS aplikácia

Priečinok `ios/` obsahuje SwiftUI aplikáciu, ktorá otvára existujúce štúdio cez WKWebView a pridáva:
- Face ID / kód zariadenia,
- automatické uzamknutie po návrate z pozadia,
- kameru a skenovanie dokumentov cez VisionKit,
- import zachyteného obrázka do grafického editora,
- obrazovku diagnostiky pripojenia Zebra ZC300.

## Projekty a súkromná cloudová záloha

Webové štúdio ukladá pracovné návrhy lokálne v prehliadači. V časti **Moje projekty** sú dostupné tlačidlá **Zálohovať do cloudu** a **Obnoviť z cloudu**. Záloha sa ukladá ako JSON do súkromného bucketu `kerto-drive` pod priečinok prihláseného používateľa. Obnovenie zlúči lokálne a cloudové projekty podľa ID a ponechá novšiu verziu. Na použitie treba účet KERTO Drive. Bucket povoľuje JSON a zostáva neverejný; prístup riadia Supabase Auth a RLS.

## Spustenie webového štúdia

Po publikovaní GitHub Pages otvor HTTPS adresu projektu. Na iPhone ju možno pridať na plochu cez Zdieľať → Pridať na plochu.

## Inštalácia na iPhone bez App Store

Webové štúdio je dostupné ako PWA. Na iPhone otvor v Safari adresu `https://kd5wp86c9m-creator.github.io/Kerto-card/`, stlač Zdieľať a vyber **Pridať na plochu**. Spustí sa v samostatnom okne. Po aktualizácii môže byť potrebné aplikáciu úplne zavrieť a znovu otvoriť, aby sa načítala nová verzia.

PWA je inštalovateľné webové štúdio, nie podpísaná natívna iOS aplikácia. Natívnu aplikáciu treba zostaviť a podpísať cez Xcode s Apple Development certifikátom, prípadne distribuovať cez TestFlight.

## Zostavenie natívnej aplikácie pre iPhone a Mac

XcodeGen generuje oba ciele z jedného projektu: `KertoCard` pre iOS a `KertoCardMac` pre macOS. Na zostavenie Mac verzie vyber v Xcode schému `KertoCardMac` a cieľ `My Mac`. Na distribúciu mimo vlastného Macu bude potrebné podpísať aplikáciu Developer ID a pripraviť notarizáciu cez Apple.

## Zostavenie natívnej aplikácie

1. Na Macu nainštaluj Xcode a XcodeGen.
2. Spusti `xcodegen generate --spec ios/project.yml`.
3. Otvor `ios/KertoCard.xcodeproj`.
4. Nastav Apple Development Team a URL publikovaného webového štúdia v `ios/project.yml`.
5. Zostav a otestuj na skutočnom iPhone.

GitHub Actions automaticky zostavuje iOS aplikáciu pre iOS Simulator a publikuje webové štúdio po zmenách v `main`.

## Čo ešte treba pred App Store

Toto ešte nie je podpísaná App Store distribúcia. Pred vydaním treba dokončiť testovanie na reálnom iPhone, Apple podpisovanie a distribúciu (TestFlight/App Store), preveriť import/export na zariadení a implementovať a otestovať skutočnú tlačovú integráciu so ZC300.