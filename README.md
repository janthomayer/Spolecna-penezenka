# Společná peněženka 1.0

Soukromá PWA pro dvě osoby, EUR a CZK, jedna společná účetní kniha.

## Co je v balíčku
- `index.html`, `style.css`, `app.js`, `config.js` – mobilní aplikace
- `manifest.webmanifest`, `sw.js`, `icon-192.png`, `icon-512.png` – instalace na plochu iPhonu
- `schema.sql` – databáze s RLS, kontrolou autora a neměnnou historií

## Nasazení (nový projekt, nezávislý na MyPilot)
1. V Supabase založ samostatný projekt (ověř dostupnost bezplatného tarifu před založením). V SQL Editoru spusť `schema.sql` jednou. Nevkládej jej do produkční databáze MyPilot.
2. V Authentication > Users vytvoř dva účty s jejich skutečnými e-maily; hesla ať uživatelé zadávají soukromě. V konfiguraci Auth vypni veřejnou registraci a anonymní přihlášení. Zapiš pouze UUID účtů a jejich jména do `wallet_members` podle příkladu na konci SQL souboru. Členství je řízeno databází, ne údaji v prohlížeči.
3. V Project Settings/API najdi URL a veřejný publishable klíč. Vyplň `config.js`. Nikdy tam neukládej service_role, secret key, heslo ani skutečné zůstatky.
4. Založ prázdný samostatný GitHub repozitář `spolecna-penezenka`. Pro bezplatné veřejné GitHub Pages může být veřejný pouze zdrojový kód bez citlivých údajů; databáze zůstává chráněná RLS. Pokud chceš neveřejný zdrojový kód, ověř tarif pro Pages nebo zvol jiný hosting. Nahraj soubory v kořeni balíčku; `schema.sql` a README nejsou pro běh webu nutné. V Settings > Pages zvol Deploy from a branch, main, /(root).
5. V Supabase Auth URL Configuration nastav Site URL a povolenou Redirect URL na skutečnou HTTPS adresu GitHub Pages včetně koncového lomítka. Pro obnovení hesel obou uživatelů nastav funkční SMTP a ověř doručení resetovacího e-mailu (výchozí SMTP může doručovat jen členům organizace a mít limity).
6. Otestuj přihlášení obou účtů, nemožnost přístupu třetí osoby, vložení 1,23 EUR, nákup 0,23 EUR, výběr CZK, současný přístup, storno, obnovu relace a historii. Testovací záznamy proveď nejlépe v samostatném testovacím projektu, aby neznečistily skutečnou historii.
7. Ověř počáteční zůstatky ze staré peněženky. Pokud přenášíš pouze zůstatek, zadej počáteční vklad (nebo výběr u záporného zůstatku) s poznámkou „Převod počátečního zůstatku“. Tyto záznamy se započítají do statistik měsíce. Skutečné hodnoty nebyly dodány; aplikace není předvyplněna.
8. Na obou iPhonech otevři URL v Safari, Sdílet > Přidat na plochu, následně se přihlas v aplikaci z její ikony.

## Chování a bezpečnost
- Přesné částky v celých centech/haléřích; zůstatek je součet historie. Vklad plus, nákup a výběr minus. Záporný stav je povolen, aby evidence mohla zachytit reálné pohyby nebo nesrovnalost.
- Autor a čas jsou stanoveny databází, členové nemohou měnit nebo mazat uložené transakce. Storno uloží jediný opačný pohyb a zachová původní záznam. Statistiky vkladů/výdajů vyřazují stornované záznamy; historický vývoj zůstatku zachycuje samotný okamžik storna.
- Realtime plus kontrolní obnovení při návratu do aplikace a každých 20 s v popředí. Ukládání skutečných transakcí vyžaduje internet. Bez ověření zápisu aplikace nepovažuje transakci za potvrzenou. Opakování téhož nepotvrzeného zápisu v otevřené relaci používá původní UUID. Po zavření stránky nejprve zkontroluj historii, zda zápis proběhl.
- Relace je uložena SDK na zařízení. Odhlášení ji ukončí lokálně. Face ID není součástí 1.0. Zabezpeč iPhone systémovým kódem; v produkci nastav vhodná pravidla přístupu a záloh.
- CSV export je citlivý; ukládej ho soukromě. Export nenahrazuje pravidelnou databázovou zálohu.
- `?demo=1` otevře jasně označenou lokální ukázku, která se nikdy nepřipojuje ke skutečným účtům ani databázi. Ukázková data nejsou synchronizována.
- SDK používá pevnou verzi 2.119.2 z CDN, po nasazení ověř dostupnost a funkčnost.

## Stav ověření
Provedena kontrola syntaxe JS, manifestu a simulace mobilního rozhraní v Chromium s testovací pamětí prohlížeče: vklad 100,50 EUR, nákup 25,25 EUR, výběr 30 CZK, opětovné načtení z testovací paměti, storno, společné statistiky. Skutečné přihlášení, databáze, synchronizace, service worker a iOS Safari zatím nejsou ověřeny v nasazeném prostředí.