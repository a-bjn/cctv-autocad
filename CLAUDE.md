# CLAUDE.md – Proiect CCTV Locuința P

Context pentru o sesiune Claude care continuă acest proiect. Pentru istoricul complet și rezultate, vezi `README.md`.

## Despre ce este vorba

Proiect tehnic (faza PT) pentru o locuință parter cu curte:
- un sistem de supraveghere video IP (6 camere PoE, NVR, switch, router 4G cu antenă exterioară);
- instalația electrică care îl alimentează: circuit dedicat din tabloul existent, tablou mic în rack, UPS, împământare, protecție la supratensiuni.

Desenele se fac în **AutoCAD 2027 Education** (Windows), generate integral din scripturi AutoLISP cu skill-ul personal `autocad-desen-tehnic`, conform SR EN ISO și normativelor românești (I7-2011 și celelalte).

**Utilizatorul scrie în română. Răspunde în română.**

## Stare actuală

- Proiectul final: `DWG/Proiect_CCTV_Complet.dwg`, cu 8 planșe (G01, E01–E03, C01–C04); PDF-urile sunt în `PDF/`. Toate au fost verificate vizual și nu au layouturi goale.
- `DWG/Plan_Casa.dwg` este primul plan, desenat **în metri** (INSUNITS 1). Are planșa A01 (A3, 1:100).
- `Plan_Casa_CCTV.dwg` și `Plan_Casa_CCTV_Electric.dwg` sunt versiuni intermediare, înlocuite de proiectul complet.
- **Toate dimensiunile, pozițiile și puterile sunt ESTIMATE.** Utilizatorul a spus explicit că nu poate da dimensiunile reale ale casei și a cerut estimări. Ipotezele sunt pe planșa G01. Nu inventa „date reale”; când apar date noi, actualizează scripturile și regenerează desenele.

## Cum se lucrează (obligatoriu)

1. **Nu edita direct DWG-urile.** Sursa de adevăr sunt scripturile din `Scripturi AutoLISP/`. Modifici `.lsp`-ul, apoi regenerezi desenul.
2. Skill-ul este versionat în acest repo, în `skill/autocad-desen-tehnic/`. Copia instalată, pe care o folosește Claude Code, este în `%USERPROFILE%\.claude\skills\autocad-desen-tehnic\`. Dacă lipsește, instaleaz-o cu `Copy-Item -Recurse .\skill\autocad-desen-tehnic "$env:USERPROFILE\.claude\skills\"`. **Când modifici skill-ul, actualizează ambele copii**, ca repo-ul să rămână sursa completă. Citește `SKILL.md` înainte de lucru, pentru API-ul `dt:` / `dte:` / `dtc:`, capcanele AutoLISP și regulile de securitate.
   - biblioteci: `lisp\dt-lib.lsp`, `dt-electric.lsp`, `dt-cctv.lsp`
   - rulare: `scripts\ruleaza.ps1`
   - normele: `references\norme.md`
   - exemplu complet: `exemple\proiect-cctv-complet.lsp`
3. Comanda de regenerare a proiectului final, rulată din folderul proiectului, cu AutoCAD pornit:
   ```powershell
   & "$env:USERPROFILE\.claude\skills\autocad-desen-tehnic\scripts\ruleaza.ps1" -Desen ".\Scripturi AutoLISP\proiect-cctv-complet.lsp" -Nou -Salveaza "$PWD\DWG\Proiect_CCTV_Complet.dwg" -Pdf "$PWD\PDF\Proiect_CCTV" -Timeout 300
   ```
   - Înainte, închide în AutoCAD documentul cu același nume: `$acad.Documents.Item('Proiect_CCTV_Complet.dwg').Close($false)`. Altfel salvarea eșuează.
   - Șterge PDF-urile vechi `Proiect_CCTV_*.pdf`, ca să nu rămână planșe învechite.
   - Scriptul scrie un jurnal. Rularea trebuie să se termine cu `OK: desen executat`, `avertizari: 0` și `GATA`. Codul de ieșire 1 înseamnă eroare, iar 2 înseamnă timeout.
4. **După fiecare rulare, citește PDF-urile cu Read și verifică-le vizual:** suprapuneri, texte care ies din chenar, încadrare. Abia apoi raportezi.
5. Funcția `dt:plansa` avertizează când desenul nu încape pe format („nu incape pe A1…”). Atunci strângi fereastra sau mărești formatul.

## Organizarea Model space în `proiect-cctv-complet.lsp`

Unitatea este mm; toate zonele sunt în același Model space, la poziții diferite.

| Zonă | Origine / fereastră | Scară | Layout |
|---|---|---|---|
| Plan alimentare | (0,0), lotul de 20,8 × 19,4 m | 1:100 | E01 |
| Schemă TD-CCTV + calcule | x ≈ 60000 | 1:100 | E02 |
| Plan CCTV + GDPR | x ≈ 100000 (`ox`), copie a fundalului | 1:100 | C01 |
| Schemă TE existent | x ≈ 150000 | 1:100 | E03 |
| Borderou, note, cantități | x ≈ 190000 | 1:100 | G01 |
| Secțiuni camere | y ≈ −73000 … −99000 | 1:50 | C02 |
| Rack, rețea | (0, −195000 … −198000) | 1:10 | C03 |
| Detalii montaj | (20000, −195000 … −199000) | 1:10 | C04 |

Pentru zonele la altă scară: `(setq m (dt:scara-locala 10))` … `(dt:scara-gata m 100)`.

Datele de intrare sunt la începutul scriptului:
- `cam-lista`: poziție, direcție, bloc, putere PoE, tip și specificații pentru fiecare cameră;
- puterile echipamentelor, parametrii UPS, atenuarea coax;
- HDD, retenție, `ht` (înălțimea capului țintei, în m);
- `lot-pts`.

Zonele planului în metri:
- casa (4,3; 10,7) – (18,7; 17,1);
- curte spate y 17,1–19,4;
- curte laterală stânga x 0–4,3;
- curte laterală dreapta x 18,7–20,8;
- terasa (0; 7) – (11,9; 10,7);
- curte față (11,9; 0) – (18,7; 10,7);
- strada la y < 0; poarta auto la x 14,5–17,5, portița la x 12,4.

Pozițiile principale (estimate):
- tabloul TE la (4450, 14000);
- rack-ul la (6400, 12550);
- antena ANT1 la (4000, 16200), montată la 6 m;
- CAM06, la poartă, la (13000, 10550), cu direcția 285°.

## Capcane cunoscute

- **Securitate:** nu confirma niciodată dialogul AutoCAD „Unsigned Executable File” și nu modifica `TRUSTEDPATHS` / `SECURELOAD` fără acordul explicit al utilizatorului. Utilizatorul a refuzat deja o astfel de modificare.
- **AutoLISP nu face diferența între litere mari și mici:**
  - nu numi variabile locale `pi`, `t`, `h` sau `H`; `H` este alias pentru `dt:h`;
  - un local `Pi` a stricat deja o schemă.
- Întregii AutoLISP sunt pe 32 de biți. Calculele cu coordonate în mm se fac în `float`.
- Din PowerShell, metodele COM precum `Layers.Add` nu merg prin late binding. Folosește AutoLISP trimis cu `SendCommand`; asta face `ruleaza.ps1`.
- Nu itera `$acad.Documents` în timp ce închizi documente. Închide-le după nume, cu `Documents.Item(nume)`.
- `PSLTSCALE` se setează pe fiecare layout (`dt:plansa` îl pune pe 0). Altfel liniile întrerupte apar continue în PDF.
- Fișierele `.dwl` / `.dwl2` sunt blocări AutoCAD: există cât timp desenul e deschis. Închide desenul înainte să muți fișiere.
- `Plan_Casa.dwg` e în metri: pentru o planșă nouă pe el folosește `(setq dt:*mm-unitate* 1000.0)` înainte de `dt:plansa`.

## Preferințe ale utilizatorului

- Vrea desene „cât mai tehnice”, după norme, cu calcule verificate.
- Acceptă estimări când nu are date, dar ele trebuie marcate clar ca estimate.
- Vrea tot proiectul într-un singur folder (acesta), fără fișiere goale sau layouturi nefolosite.
- Fișierele de test ale skill-ului (`Documents\DT-test`) nu țin de acest proiect.

## Posibili pași următori

- Înlocuirea estimărilor cu date reale: cote, poziția TE și a rack-ului, modelele de echipamente. Apoi se refac calculele din E02, C01 și C02.
- Releveul tabloului existent: circuitele C1–C6 din E03 sunt presupuse.
- Piese scrise: memoriu tehnic, caiet de sarcini.
- Opțional: unirea PDF-urilor într-un singur fișier.
- Orice proiect se verifică și se semnează de un proiectant atestat ANRE.
