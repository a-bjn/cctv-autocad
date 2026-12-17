# Proiect CCTV – Locuința P

Proiectul sistemului de supraveghere video (CCTV) și al instalației electrice care îl alimentează, pentru o locuință parter cu curte. Desenele au fost făcute în AutoCAD 2027, generate automat cu scripturi AutoLISP și skill-ul `autocad-desen-tehnic`, conform SR EN ISO și normativelor românești.

> **Atenție:** dimensiunile, pozițiile și puterile echipamentelor sunt **estimate**. Schița inițială nu avea cote, iar echipamentele sunt valori uzuale de catalog. Ipotezele sunt trecute pe planșa G01. Proiectul trebuie verificat și semnat de un proiectant atestat ANRE, iar execuția trebuie făcută de un electrician autorizat.

> **Prezentare:** scenariul unei prezentări de 5–10 minute despre cum a fost folosit AI-ul în acest proiect se află în [`PREZENTARE.md`](PREZENTARE.md).

## Structura folderului

```
Proiect CCTV Locuinta P/
├── DWG/
│   ├── Proiect_CCTV_Complet.dwg      ← proiectul final, 8 planșe
│   ├── Plan_Casa.dwg                 ← planul casei și al curților (planșa A01)
│   ├── Plan_Casa_CCTV.dwg            ← versiune intermediară (doar CCTV)
│   ├── Plan_Casa_CCTV_Electric.dwg   ← versiune intermediară (alimentare CCTV)
│   └── *.bak                         ← copii de siguranță AutoCAD
├── PDF/                              ← câte un PDF pe planșă
├── Scripturi AutoLISP/               ← scripturile care generează desenele
├── skill/autocad-desen-tehnic/       ← skill-ul Claude Code (bibliotecile AutoLISP + scriptul de rulare)
├── README.md
├── CLAUDE.md                         ← context pentru o sesiune Claude viitoare
└── PREZENTARE.md                     ← scenariul prezentării despre folosirea AI-ului
```

## Planșele proiectului final

| Planșă | Conținut | Format / scară |
|---|---|---|
| G01 | Lista planșelor, ipoteze, lista de cantități, recomandări, programul de control al calității | A1, 1:100 |
| E01 | Plan de alimentare și cablare: tablou TE, rack, circuitul C7, PE, cabluri FTP, antenă | A1, 1:100 |
| E02 | Schema monofilară TD-CCTV, bilanț de puteri, calcul UPS, PoE, stocare, atenuare coax | A2, 1:100 |
| E03 | Schema monofilară a tabloului existent TE, completată cu C7 și SPD tip 2 | A2, 1:100 |
| C01 | Plan CCTV: câmpuri vizuale, distanțe DORI, zone de mascare GDPR, panouri de avertizare | A1, 1:100 |
| C02 | Secțiuni verticale prin câmpul fiecărei camere: înclinare, zonă moartă | A1, 1:50 |
| C03 | Rack 12U (vedere frontală), schema bloc, tabel porturi și adrese IP | A2, 1:10 |
| C04 | Detalii de montaj: cameră pe fațadă, antenă pe consolă, împământare, panou GDPR | A1, 1:10 |
| A01 | Planul casei și al curților (în `Plan_Casa.dwg`) | A3, 1:100 |

## Rezultate principale

| Mărime | Valoare |
|---|---|
| Camere | 6 camere IP, alimentate PoE (CAM06 la poartă, 8 MP varifocală) |
| Consum PoE | 43 W din 65 W (rezervă 34 %) |
| Consum pe UPS | 100,6 W → necesar minim 210 VA; ales 1000 VA / 600 W |
| Autonomie UPS | 1,14 h |
| Stocare 30 de zile, 24 h/zi | 10,37 TB din 12 TB (2 × HDD 6 TB) |
| Circuitul C7 (TE → rack) | 197 W, CYY-F 3×2,5 mm², C16, ΔU = 0,025 % |
| Cablu coaxial antenă | 2,57 dB ≤ 3 dB |
| Cel mai lung cablu FTP | 21,2 m (limita: 90 m) |
| Zone de mascat (GDPR) | cca. 44 m² în afara proprietății |

Normele folosite: SR EN ISO 128, 129, 3098, 5455, 5457, 7200; I7-2011; SR HD 60364; SR EN 60617; SR EN 62676-4; SR EN 50173-1; SR EN 61643-11/-21; SR EN 60728-11; SR EN 62305; GDPR și Legea 190/2018.

## Pașii parcurși

1. **Conectarea la AutoCAD.** AutoCAD 2027 Education, controlat prin COM din PowerShell. Desenele se fac cu scripturi AutoLISP.
2. **Planul casei din schiță.** Dimensiunile au fost estimate la scară din schiță: casa 14,4 × 6,4 m, curțile, terasa și curtea din față. A rezultat `Plan_Casa.dwg`.
3. **Căutarea unui skill AutoCAD.** Nu exista unul care să deseneze, doar documentație Autodesk și câteva pluginuri înrudite.
4. **Construirea skill-ului `autocad-desen-tehnic`.** Ai ales normele SR EN ISO (România); planuri de arhitectură, plan de situație, secțiuni/fațade și desen tehnic general; planșe pe format A cu cartuș.
   - Biblioteca: straturi, grosimi de linie, scris tehnic, cote, hașuri, pereți, uși, ferestre, încăperi cu suprafețe, plan de situație, planșe A4–A0 cu chenar și cartuș.
   - Scriptul de rulare: desenează, salvează și scoate câte un PDF pe planșă.
   - Fișa cu normele folosite și exemple verificate vizual în PDF.
5. **Modulele electric și CCTV.**
   - Electric: simboluri SR EN 60617, trasee, schemă monofilară cu calculul Ib / Iz / ΔU după I7-2011.
   - CCTV: camere cu câmp vizual și zone DORI, cabluri cu verificarea limitei de 90 m, bilanț PoE și stocare, schemă bloc.
6. **Camerele pe planul casei.** 5 camere, switch și NVR (`Plan_Casa_CCTV.dwg`). Am semnalat că unele camere filmează în afara proprietății și trebuie mascate (GDPR).
7. **Curățenie în AutoCAD.** Niciun desen nu era gol; cu acordul tău am închis fără salvare 7 desene de test.
8. **Instalația electrică a sistemului CCTV.** Circuit dedicat C7 din tablou până la rack, tabloul TD-CCTV cu 2 RCBO de 30 mA, împământare, protecție la supratensiuni, bilanț de puteri și calcul UPS (`Plan_Casa_CCTV_Electric.dwg`).
9. **Antena și revizuirea proiectului.** Antenă 4G/LTE pe consolă, cu 2 cabluri coaxiale, calculul atenuării, legare la pământ și protecție la supratensiuni. Au rezultat lista planșelor care lipseau și recomandările.
10. **Proiectul complet** (`Proiect_CCTV_Complet.dwg`), cu toate valorile estimate și recomandările aplicate:
    - camera CAM06 la poartă, 2 HDD de 6 TB, rack de 12U;
    - VLAN separat pentru camere, acces de la distanță numai prin VPN;
    - zone de mascare și panouri GDPR.

    În skill au fost adăugate zone de mascare, panouri, secțiuni, rack, SPD în schemă și mai multe scări în același desen.
11. **Localizarea fișierelor.** Se aflau în `Documents`.
12. **Mutarea în `E:\Projects\proiecte autocad`.** DWG, PDF și scripturi. Modificările nesalvate din `Plan_Casa` au fost păstrate.
13. **Pagini albe și layouturi nefolosite.** Au fost șterse layouturile goale `Layout1` / `Layout2` din toate desenele. Pentru `Plan_Casa` am creat planșa reală A01 (A3, 1:100). De acum skill-ul șterge automat layouturile goale și lucrează și cu desene făcute în metri.
14. **Folder separat pentru proiect.** Totul a fost mutat în `Proiect CCTV Locuinta P`, cu subfolderele DWG, PDF și Scripturi AutoLISP. Copia duplicat `Plan_Casa_original.dwg`, identică cu `Plan_Casa.dwg`, a fost ștearsă.

## Skill-ul `autocad-desen-tehnic`

Folderul `skill/autocad-desen-tehnic/` conține skill-ul Claude Code cu care au fost generate desenele:

| Cale | Conținut |
|---|---|
| `SKILL.md` | instrucțiunile skill-ului și API-ul funcțiilor |
| `lisp/` | bibliotecile AutoLISP: `dt-lib` (bază), `dt-electric`, `dt-cctv` |
| `scripts/ruleaza.ps1` | scriptul care trimite desenul în AutoCAD, salvează și exportă PDF-urile |
| `references/norme.md` | normele aplicate |
| `exemple/` | exemple, inclusiv acest proiect |

Pe un calculator nou, ca Claude Code să găsească skill-ul, copiază-l în folderul de skill-uri al utilizatorului:

```powershell
Copy-Item -Recurse ".\skillutocad-desen-tehnic" "$env:USERPROFILE\.claude\skills"
```

Scriptul de rulare își caută bibliotecile lângă el, deci poate fi folosit și direct din repo, fără instalare:
`.\skillutocad-desen-tehnic\scripts
uleaza.ps1`.

## Regenerarea desenelor

Scripturile din `Scripturi AutoLISP` pot fi rulate din nou, cu AutoCAD deschis, prin skill-ul `autocad-desen-tehnic`. Este util după ce se schimbă cotele reale, pozițiile sau echipamentele:

```powershell
& "$env:USERPROFILE\.claude\skills\autocad-desen-tehnic\scripts\ruleaza.ps1" -Desen ".\Scripturi AutoLISP\proiect-cctv-complet.lsp" -Nou -Salveaza "$PWD\DWG\Proiect_CCTV_Complet.dwg" -Pdf "$PWD\PDF\Proiect_CCTV"
```

| Script | Ce generează |
|---|---|
| `proiect-cctv-complet.lsp` | proiectul final cu 8 planșe |
| `plan-casa-cctv.lsp` | versiunea intermediară doar cu CCTV |
| `cctv-electric.lsp` | versiunea intermediară cu alimentarea CCTV |
| `plan-casa-plansa.lsp` | planșa A01 pentru `Plan_Casa.dwg` (desen în metri) |
| `curata.lsp` | doar șterge layouturile goale dintr-un desen deschis |

## Ce trebuie confirmat înainte de execuție

- Dimensiunile reale ale casei, curților și pereților.
- Poziția reală a tabloului TE, a rack-ului, a porții și a antenei.
- Circuitele existente din TE (C1–C6 sunt presupuse).
- Modelele exacte de camere, NVR, switch și UPS; după alegerea lor se refac calculele.
- Semnalul 4G în punctul antenei și unghiurile camerelor, verificate pe teren cu imagine live.
