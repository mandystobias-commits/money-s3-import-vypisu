# Převodník bankovních výpisů do Money S3

Webová stránka, která převede **PDF výpis z účtu** na **XML pro import bankovních dokladů do Money S3**.

**Vyzkoušej:** https://prevodnik-vypisu.vercel.app

**Offline verze:** [aplikace pro Windows](https://prevodnik-vypisu.vercel.app/stahnout/Prevodnik-vypisu.exe) nebo [jeden HTML soubor](https://prevodnik-vypisu.vercel.app/stahnout/Prevodnik-vypisu.html) pro jakýkoli systém. Obě fungují bez internetu a nic se neinstaluje.

Vznikla pro účty, u kterých banka nenabízí export ve formátu GPC/ABO a Money S3 tak výpis neumí načíst samo.

## Co umí

- Přečte PDF výpis a vytáhne z něj pohyby: datum, příjem/výdaj, částku, protiúčet, VS, KS, SS a popis.
- **Zkontroluje součty.** Porovná načtené příjmy a výdaje se součty uvedenými ve výpisu, takže hned vidíš, jestli se nic neztratilo.
- Pohyby ukáže v tabulce, kde jde cokoli opravit nebo odškrtnout.
- **Čísluje doklady.** Příjmy a výdaje mají každý svou číselnou řadu a další doklad je vždy o 1 vyšší. Po stažení si stránka zapamatuje, kde má příští výpis navázat.
- Nastaví zkratku bankovního účtu a předkontaci zvlášť pro příjmy a pro výdaje.
- Vytvoří XML podle oficiálních schémat (XSD) Money S3. Výstup je ověřený proti `_Document.xsd`.

## Podporované banky

| Banka | Stav |
| --- | --- |
| Raiffeisenbank | ✅ ověřeno na skutečném výpisu |
| Komerční banka | ✅ ověřeno na skutečném výpisu |

Máš výpis z jiné banky nebo ti něco nesedí? Založ issue a přilož ukázku výpisu se začerněnými osobními údaji.

## Soukromí

Všechno běží **jen v prohlížeči**. PDF se nikam neodesílá a na žádném serveru se neukládá. Stránka si z internetu stahuje jen knihovnu [PDF.js](https://mozilla.github.io/pdf.js/) na čtení PDF, offline verze ji má v sobě.

## Import do Money S3

1. Nahraj PDF výpis a zkontroluj tabulku.
2. Vyplň zkratku bankovního účtu z Money a první čísla dokladů pro příjmy a výdaje.
3. Stáhni XML.
4. V Money S3 otevři *Účetnictví → Banka → Bankovní doklady → XML přenosy → Import z XML*.

Před prvním importem si udělej zálohu agendy.

## Jak to funguje

Celá aplikace je jeden soubor [`index.html`](index.html) bez sestavování a bez závislostí kromě PDF.js z CDN.

- PDF.js vytáhne text i s pozicemi na stránce.
- U výpisů z Raiffeisenbank a Komerční banky se pohyby rozpoznávají podle sloupců v záhlaví tabulky. U KB jsou VS, KS a SS pod sebou bez popisků, takže se poznají podle výšky v řádku. U ostatních bank se použije obecné rozpoznávání podle řádků, které začínají datem.
- XML má pořadí elementů podle typu `banDoklType` ze schémat Money S3.

Spuštění u sebe: stačí otevřít `index.html` v prohlížeči.

### Offline verze

`build/build.ps1` vloží PDF.js do stránky a výsledek uloží do `stahnout/` jako jeden HTML soubor a jako program pro Windows. Po každé změně `index.html` ho spusť znovu:

```
powershell -ExecutionPolicy Bypass -File build\build.ps1
```

Program ([`build/Program.cs`](build/Program.cs)) jen rozbalí stránku do `%LOCALAPPDATA%\PrevodnikVypisu` a otevře ji ve vlastním okně Microsoft Edge. Není digitálně podepsaný, proto ho Windows při prvním spuštění může zastavit (*Další informace → Přesto spustit*).

PDF.js ve složce `build/vendor` je pod licencí Apache 2.0.

## Licence

[MIT](LICENSE)
