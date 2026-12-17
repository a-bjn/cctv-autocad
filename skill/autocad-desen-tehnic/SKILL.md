---
name: autocad-desen-tehnic
description: Deseneaza in AutoCAD (Windows, prin COM + AutoLISP) planse tehnice corecte dupa normele SR EN ISO si normativele romanesti - planuri de arhitectura (pereti, usi, ferestre, cote, axe, incaperi cu suprafete), plan de situatie, sectiuni/fatade, desen tehnic general, instalatii electrice (simboluri SR EN 60617, trasee, schema monofilara cu calcul Ib/Iz/dU dupa I7-2011) si instalatii CCTV (camere, camp vizual, zone DORI SR EN 62676-4, PoE, stocare, schema bloc), cu layout pe format ISO A, chenar, cartus si export PDF. Foloseste-l cand utilizatorul cere un desen / plan / plansa / schema in AutoCAD, "deseneaza-mi in autocad", plan casa, plan de situatie, schema electrica, tablou electric, instalatie de supraveghere / camere video, sau orice desen "dupa norme".
---

# Desen tehnic in AutoCAD dupa norme (SR EN ISO / I7 / SR EN 62676)

Desenul se face scriind un fisier AutoLISP cu `(defun desen () ...)` care apeleaza
biblioteca din `lisp/` si se ruleaza in AutoCAD-ul deschis cu `scripts/ruleaza.ps1`.
Biblioteca aplica automat straturile, grosimile de linie, scrisul, cotele, formatul
si cartusul conform normelor (vezi `references/norme.md`).

## Flux de lucru (respecta-l mereu)

1. **Date de intrare.** Nu inventa dimensiuni. Daca utilizatorul da o schita fara cote,
   intreaba dimensiunile reale sau deseneaza cu valori estimate si spune clar ca sunt
   estimate (si scrie asta in raspuns). Afla: tipul planei, scara, formatul, datele
   pentru cartus (beneficiar, proiect, faza, plansa nr.).
2. **Scara si formatul** (SR EN ISO 5455 / 5457): arhitectura 1:50 (detaliat) sau 1:100;
   plan de situatie 1:200 sau 1:500; detalii 1:20 / 1:10 / 1:5; scheme electrice si
   bloc: 1:1 in Model sau scara planului (simbolurile sunt in mm de hartie).
   Format: cel mai mic format A in care incape (A4 portret, A3-A0 vedere).
   `dt:plansa` avertizeaza daca desenul nu incape.
3. **Scrie scriptul** intr-un fisier `.lsp` in folderul de lucru al sesiunii (nu in folderul skill-ului).
   Porneste de la exemplele din `exemple/`. Toate coordonatele sunt in **mm**.
4. **Ruleaza:**
   ```powershell
   & "$env:USERPROFILE\.claude\skills\autocad-desen-tehnic\scripts\ruleaza.ps1" -Desen <cale.lsp> -Nou -Salveaza <cale.dwg> -Pdf <cale-baza>
   ```
   `-Nou` = desen nou din acadiso.dwt; fara `-Nou` lucreaza in desenul activ.
   `-Pdf <baza>` creeaza cate un PDF pe plansa: `<baza>_<NUME_PLANSA>.pdf`.
   Raportul (log) se afiseaza la final: `OK` / `EROARE`, `ATENTIE: ...` si `VERIFICARE`.
5. **Verifica.** Citeste raportul: orice `EROARE` sau `ATENTIE` se rezolva sau se
   raporteaza utilizatorului (ex. `circuit C4: Ib>In` = calcul de dimensionare picat).
   Apoi deschide PDF-ul cu Read si verifica vizual: suprapuneri de text, cote, text
   care iese din casute, simboluri orientate gresit. Corecteaza si ruleaza din nou.
6. **Raporteaza** caile .dwg / .pdf, ce s-a verificat, valorile estimate si
   avertizarile de calcul ramase.

Daca AutoCAD afiseaza fereastra „Unsigned Executable File” la incarcarea fisierelor
.lsp, NU o confirma tu si nu modifica TRUSTEDPATHS / SECURELOAD fara acordul explicit
al utilizatorului: cere-i sa apese el „Load Once” / „Always Load” sau sa adauge folderul
`lisp` la Trusted Locations (Options > Files).

## Capcane AutoLISP (au produs erori reale)
- AutoLISP NU face diferenta intre litere mari si mici: nu folosi ca variabile locale
  `pi`/`Pi`, `t`/`T`, si nici `h`/`H` in functii care folosesc variabila `H` = `dt:h`.
- Numerele intregi sunt pe 32 biti: produse de coordonate in mm depasesc limita ->
  foloseste `float` (biblioteca o face deja in `dt:arie`, `dt:centru`).
- Erorile aparute dupa un `(command ...)` nu sunt prinse de `vl-catch-all-apply`;
  `dt:executa` raporteaza totusi „desenul s-a oprit inainte de final”.
- Textele cu diacritice: evita-le in fisierele .lsp (scrie fara diacritice) - fontul si
  codarea pot afisa gresit.

## API (prefix dt: general, dte: electric, dtc: CCTV)

Conventii: puncte `'(x y)` in mm; unghiuri in **grade**; `h` de text si marimi de simbol in
**mm pe hartie** (se inmultesc automat cu scara: `(dt:h 5)` = 5 mm pe plansa in unitati model).
Inaltimi text ISO 3098: 1.8, 2.5, 3.5, 5, 7.

### General (`lisp/dt-lib.lsp`)
| Functie | Ce face |
|---|---|
| `(dt:setup scara)` | unitati mm, straturi, stil text DT-ISO, stiluri cote; primul apel obligatoriu |
| `(dt:mod 'arhitectura / 'situatie / 'tehnic / 'electric)` | stilul de cote: cm (arh.), m cu 2 zecimale (situatie), mm (tehnic) |
| `(dt:linie p1 p2 strat)` `(dt:pl pts strat inchis)` `(dt:cerc c r strat)` `(dt:arc c r g1 g2 strat)` `(dt:dreptunghi p1 p2 strat)` | primitive pe straturi |
| `(dt:text p h txt strat just grd)` | just: `'stanga 'centru 'stanga-mijloc 'dreapta-mijloc 'jos-centru 'sus-stanga` |
| `(dt:mtext p h latime txt strat)` | text multilinie (`\\P` = rand nou) |
| `(dt:cota p1 p2 dist)` `(dt:cote-lant pts dist)` `(dt:cote-ext pts dist)` | cote aliniate; dist > 0 = spre stanga lui p1->p2; `cote-ext` adauga cota totala |
| `(dt:hasura pts material strat-contur)` | material: zidarie beton beton-armat teren umplutura izolatie metal lemn plin |
| `(dt:tabel p latimi randuri strat h)` | tabel generic (latimi in mm hartie) |
| `(dt:plansa nume fmt scara pmin pmax campuri)` | layout ISO A4-A0: chenar, repere centrare, cartus ISO 7200, viewport la scara, setari PDF |
| campuri cartus | `beneficiar proiect titlu faza data plansa intocmit verificat revizie` |

### Arhitectura
| Functie | Ce face |
|---|---|
| `(dt:perete-contur pts-axa grosime)` | perete exterior inchis dupa axa |
| `(dt:perete p1 p2 grosime)` | perete drept intre puncte de AXA (imbinari automate) |
| `(dt:usa p grd latime grosime parte balama)` | p = centrul golului pe axa; parte +1/-1 = fata spre care se deschide (+1 stanga directiei grd); balama +1/-1 |
| `(dt:fereastra p grd latime grosime)` | gol + simbol fereastra |
| `(dt:gol p grd latime grosime)` | gol fara tamplarie |
| `(dt:pereti-final)` | OBLIGATORIU dupa pereti/goluri: reuneste, taie golurile, hasureaza |
| `(dt:incapere nr nume pts-interior)` | eticheta + suprafata (mp, 2 zecimale) |
| `(dt:tabel-incaperi p)` | tabel suprafete + total suprafata utila |
| `(dt:cota-nivel p val)` / `(dt:cota-nivel-plan p val)` | niveluri in m fata de +-0,00 |
| `(dt:axa p1 p2 eticheta)` | axa linie-punct cu bulina |
| `(dt:marcaj-sectiune p1 p2 litera parte)` | traseu sectiune cu sageti |
| `(dt:teren x1 x2 y)` | linie teren cu hasura (fatade/sectiuni) |

### Plan de situatie
`(dt:lot pts)`, `(dt:constructie pts nume)` (hasurata + Sc), `(dt:zona pts nume)` (curti,
terase, alei + suprafata), `(dt:nord p)`, cote cu `(dt:mod 'situatie)`.

### Desen tehnic general
`(dt:g-linie p1 p2 tip)` `(dt:g-pl pts tip inchis)` `(dt:g-cerc c r tip)` cu tip
`'vizibil 'ascuns 'axa`; `(dt:g-axe-cerc c r)`; `(dt:g-cota-diametru c r grd)`;
`(dt:g-cota-raza c r grd)`; foloseste `(dt:mod 'tehnic)` (cote in mm, sageti pline).

### Electric (`lisp/dt-electric.lsp`)
| Functie | Ce face |
|---|---|
| `(dte:setup)` | straturi E-*, blocuri simboluri (dupa `dt:setup`) |
| `(dte:simbol nume p grd circuit eticheta)` | nume: E-PRIZA E-PRIZA-DUBLA E-PRIZA-3F E-INTRERUPATOR E-COMUTATOR E-CAP-SCARA E-CORP E-APLICA E-TABLOU E-DOZA; p pe fata peretelui, grd = directia spre incapere (90 = perete jos); eticheta ex. "IP44", "h=1,10" |
| `(dte:tablou p grd nume)` | tablou + denumire |
| `(dte:traseu pts circuit 'perete / 'pardoseala)` | traseu + lungime cumulata pe circuit |
| `(dte:schema-tablou p tablou circuite)` | schema monofilara + tabel + calcul + bilant |
| `(dte:legenda p)` `(dte:cantitati p)` | legenda simbolurilor folosite; lista de cantitati (buc + m) |

`tablou` = `'(("nume" . "TE") ("cablu" . "CYY-F 3x10") ("L" . 12) ("In" . 40) ("rcd" . nil) ("ks" . 0.7))`
circuit = `(id denumire tip P[W] L[m]/nil S[mm2] In[A] curba RCD[mA]/nil faza nr-conductoare [tip-cablu])` (tip-cablu optional, implicit "CYY-F"),
tip: `"iluminat" "priza" "receptor" "trifazat"` (faza `"L1L2L3"` pentru trifazat).
`L` = nil -> lungimea din trasee x 1,1 + 2 m. Verificari: Ib <= In <= Iz, dU (3% iluminat /
5% restul), sectiune minima (1,5 iluminat / 2,5 prize), RCD 30 mA pe prize.

### CCTV (`lisp/dt-cctv.lsp`)
| Functie | Ce face |
|---|---|
| `(dtc:setup)` | straturi C-*, blocuri camere |
| `(dtc:camera nume p dir tip spec)` | tip "bullet" "dome" "ptz"; spec: `rez` (px orizontal: 2MP=1920, 4MP=2560, 8MP=3840), `hfov` (grade), `dist` (m, raza utila desenata), `poe` (W), `mbps`, `model`, `h` (m) - deseneaza FOV + arce DORI |
| `(dtc:echipament nume p tip)` | NVR / SWITCH PoE / UPS / RACK |
| `(dtc:cablu pts camera)` | traseu UTP; lungime = traseu x 1,1 + 3 m; verificare <= 90 m |
| `(dtc:tabel p buget-poe-W zile ore-pe-zi)` | tabel camere (D/O/R/I in m), PoE, Mbps, cablu + bilant PoE si stocare TB |
| `(dtc:schema-bloc p nume-switch nume-nvr)` | camere -> switch PoE -> NVR -> monitor / router, UPS |
| `(dtc:antena nume p tip h-montaj)` | antena exterioara (simbol SR EN 60617), ex. 4G/LTE pentru router |
| `(dtc:coax pts eticheta)` | cablu coaxial pe stratul C-COAX; intoarce lungimea [m] = traseu x 1,1 + 3 m |
| `(dtc:mascare lot-pts)` | hasureaza partea din campul fiecarei camere care iese din lot (zona de mascare GDPR); intoarce aria [mp] |
| `(dtc:panou p grd)` | panou de avertizare "zona supravegheata video" (GDPR) |
| `(dtc:sectiune cam p sens ht)` | sectiune verticala prin campul camerei (`cam` = element din `dtc:*camere*`): inclinare automata, VFOV 16:9, zona moarta pentru capul tintei la `ht` m; intoarce (inclinare vfov zona-moarta) |
| `(dtc:rack p nU elemente)` | vedere frontala rack 19" de perete (600 mm), sloturi U numerotate; elemente = `((U-jos nrU "text") ...)`; recomandat 1:10 |
| `(dtc:legenda p)` | legenda simboluri si zone DORI |

Antena exterioara: suportul/catargul se leaga la priza de pamant / bara principala de
egalizare cu conductor Cu min. 16 mm2 si cablul coaxial primeste SPD la intrarea in
cladire (SR EN 60728-11); daca exista paratrasnet, antena trebuie sa fie in zona protejata
(SR EN 62305-3). Straturi: C-ANTENE, C-COAX, C-IMPAMANTARE.

## Exemple testate (in `exemple/`)
- `plan-situatie.lsp` - plan de situatie A3 1:200
- `plan-parter.lsp` - plan arhitectura A2 1:50 (pereti, tamplarie, axe, cote, sectiune, tabel)
- `plan-electric.lsp` - plan prize/iluminat + schema monofilara TE (2 planse A2)
- `plan-cctv.lsp` - plan camere cu DORI, tabel bilant, schema bloc (A1 1:100)

## Limite (spune-le utilizatorului cand conteaza)
Biblioteca aplica conventiile de reprezentare; nu inlocuieste proiectantul autorizat.
Documentatia pentru autorizatie (DTAC/PT) trebuie verificata si semnata de arhitect /
inginer atestat (instalatii electrice: proiectant atestat ANRE; sisteme de securitate:
proiectant inscris conform Legii 333/2003, unde se aplica). Calculul electric e
simplificat (fara reactanta, fara factori de corectie pentru grupare/temperatura).

## Mai multe scari in acelasi Model

Fiecare plansa are un singur viewport cu o singura scara, dar desenul poate avea zone la
scari diferite (plan 1:100, sectiuni 1:50, detalii 1:10), plasate departe una de alta in Model:

```lisp
(setq m (dt:scara-locala 10))   ; textele, blocurile, hasurile si cotele urmeaza noua scara
... desen detalii ...
(dt:scara-gata m 100)           ; corecteaza scara tipurilor de linie si revine la 1:100
(dt:plansa "C04 DETALII" "A1" 10 pmin pmax campuri)
```

`dt:cota` pune factorul de scara pe fiecare cota, deci cotele raman corecte la orice scara.
In `dte:schema-tablou`, cheia optionala `("spd" . "text")` deseneaza descarcatorul SPD pe bara
(MCB de protectie + SPD + legatura la PE). Exemplu complet (8 planse: borderou, plan alimentare,
scheme, plan CCTV cu GDPR, sectiuni, rack, detalii): `exemple/proiect-cctv-complet.lsp`.

## Layouturi goale si desene in metri

`ruleaza.ps1` apeleaza `(dt:sterge-layouturi-goale)` inainte de salvare: Layout1 / Layout2 si
orice layout fara obiecte se sterg daca exista cel putin o plansa reala. Pentru un desen
existent facut in metri (INSUNITS 6 sau 1 cu cote de ordinul 20 pentru 20 m) se pune
`(setq dt:*mm-unitate* 1000.0)` inainte de `dt:plansa`, ca scara viewport-ului si verificarea
incadrarii sa fie corecte; textele noi se dau atunci tot prin `dt:h`, impartit la 1000.
