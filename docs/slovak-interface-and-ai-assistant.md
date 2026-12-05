# KERTO CARD — Slovenské rozhranie a AI asistent

## Jazyková požiadavka

KERTO CARD má mať slovenčinu ako predvolený a úplne podporovaný jazyk. Preklady sa týkajú celého produktu, nie iba hlavných tlačidiel:
- navigácia, ponuky, panely, názvy nástrojov a vrstiev,
- vysvetľujúce popisy pri každej funkcii,
- kontextová pomoc, tipy, návody a prvé spustenie,
- chybové hlásenia, potvrdenia, upozornenia a stavové správy,
- import, export, tlač, nastavenia, zabezpečenie a zdieľanie,
- AI asistent, jeho odpovede, návrhy a hlasové pokyny.

Nepoužívať náhodne zmiešané anglické a slovenské texty. Technické názvy možno uviesť v zátvorke, ak to pomáha porozumeniu. Texty majú byť prirodzené, gramaticky správne a zrozumiteľné aj začiatočníkovi. Architektúra má umožniť ďalšie jazyky bez prepisovania obrazoviek.

## Vysvetlenie každej funkcie

Každý nástroj má mať:
- krátky názov v slovenčine,
- stručné vysvetlenie „Na čo slúži“,
- praktický postup „Ako ho použiť“,
- príklad výsledku alebo živý náhľad, ak je vhodný,
- upozornenie na dôsledky, napríklad pri zmazaní, zlúčení vrstiev alebo strate priehľadnosti.

Pomoc sa má zobrazovať podľa kontextu: používateľ otvorí výber oblasti a pomoc vysvetlí výber; otvorí masku a pomoc vysvetlí masku. Dostupné majú byť aj tipy pri prvom použití a voliteľný režim sprievodcu krok za krokom. Pomoc nesmie prekrývať pracovnú plochu ani nútiť používateľa absolvovať dlhé návody.

## AI asistent KERTO

AI asistent je integrovaná súčasť grafického štúdia a natívnej aplikácie. Má rozumieť aktuálnemu dokumentu a vybranému objektu/oblasti iba v rozsahu, ktorý používateľ povolí.

### Režimy
1. **Vysvetliť** — vysvetlí nástroj, nastavenie alebo postup jednoduchou slovenčinou.
2. **Poradiť** — odporučí pracovný postup podľa cieľa a aktuálneho dokumentu.
3. **Analyzovať** — na požiadanie skontroluje rozloženie, vrstvy, masky, priehľadnosť, rozmery a exportné nastavenia.
4. **Upraviť so mnou** — navrhne konkrétne zmeny, zobrazí náhľad a po potvrdení ich aplikuje cez bezpečné editorové akcie.
5. **Naučiť ma** — vedie používateľa krok za krokom a vysvetľuje, čo sa deje.

### Príklady požiadaviek
- „Vysvetli mi, na čo slúži táto funkcia.“
- „Nastav priehľadnosť iba vo vybranej oblasti na 35 %.“
- „Navrhni holografický efekt do tejto masky.“
- „Skontroluj, či sa pri exporte zachová alfa kanál.“
- „Priprav mi náhľad karty na tlač.“
- „Ukáž mi, ktoré vrstvy ovplyvňujú túto časť obrázka.“

### Kontext a ovládanie
- Asistent môže pracovať s aktívnym dokumentom, výberom, vrstvami a nastaveniami iba s jasným súhlasom a primeraným rozsahom prístupu.
- Používateľ môže priložiť obrázok alebo vybranú oblasť do konverzácie.
- Asistent má rozlišovať medzi návrhom a vykonanou zmenou. Nikdy nesmie tvrdiť, že niečo upravil, ak editor nepotvrdil úspešnú operáciu.
- Pred zmenou s väčším dopadom ukáže súhrn a náhľad; používateľ potvrdí alebo odmietne.
- Každá úprava vykonaná asistentom musí byť vratná cez históriu krokov.
- Používateľ môže vypnúť kontextový prístup, vymazať konverzáciu a rozhodovať, ktoré dokumenty alebo obrázky zdieľa.
- Citlivé údaje z členských kariet, identifikačných dokumentov, účtov a súkromných profilov sa nesmú odosielať modelu bez výslovného rozhodnutia používateľa. Pred zdieľaním má byť jasné, aký obsah sa odosiela.

### Bezpečná architektúra
- AI nesmie priamo meniť ľubovoľné súbory ani obchádzať editor. Používa iba definované, validované operácie editora.
- Každá operácia má mať schému, kontrolu parametrov, oprávnenia a výsledok.
- Kľúče API nesmú byť uložené v aplikácii ani v repozitári; volania AI majú ísť cez zabezpečenú serverovú vrstvu.
- Zaznamenať vykonané zmeny v lokálnej histórii projektu; používateľ ich môže vrátiť.
- Pri nedostupnej sieti musí editor a existujúce grafické nástroje naďalej fungovať. Asistent má jasne oznámiť, že AI funkcie sú dočasne nedostupné.

## Vizuálne a používateľské zásady

- Zachovať identitu KERTO v čiernej a zlatej farbe.
- Asistent má byť dostupný ako bočný panel alebo rozbaľovateľný panel, nie ako prekážajúce prekrytie.
- Návrhy majú byť konkrétne a ak je to možné, obsahovať tlačidlo na zobrazenie náhľadu.
- Používateľ má vždy vedieť, či asistent iba vysvetľuje, navrhuje alebo vykonáva zmenu.

## Akceptačné kritériá

- Všetky používateľské texty v aplikácii a grafickom štúdiu sú po slovensky.
- Každý nástroj má kontextové vysvetlenie a praktický postup.
- AI odpovedá po slovensky a vie vysvetliť funkciu, ktorú má používateľ otvorenú.
- AI dokáže navrhnúť operáciu nad aktuálnou vrstvou alebo výberom, ale zmenu vykoná až po potvrdení.
- Zmena vykonaná AI je vratná a nemení nevybrané oblasti dokumentu.
- Aplikácia funguje aj bez AI pripojenia a nikdy neukladá tajné kľúče v klientovi.
