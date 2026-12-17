# Cum am folosit AI-ul ca să proiectez un sistem CCTV în AutoCAD

Scenariul unei prezentări de 5–10 minute (circa 7–8 minute, 7 slide-uri) despre cum a fost realizat acest proiect cu ajutorul unui asistent AI (Claude Code).

## 1. Introducere (≈ 45 s)

**Slide:** titlul și o planșă finală (de exemplu C01, planul cu camerele).

> „Vreau să vă arăt cum am realizat un proiect tehnic complet: un sistem de supraveghere video pentru o casă, cu toată instalația electrică care îl alimentează. Nu l-am desenat linie cu linie. Am lucrat cu un asistent AI, Claude Code, pe care l-am conectat direct la AutoCAD. Rezultatul are 8 planșe tehnice, făcute după standardele românești.”

## 2. Punctul de plecare (≈ 45 s)

**Slide:** schița de mână a casei, lângă planul din AutoCAD.

> „Am pornit de la o schiță simplă a casei și a curții, fără cote. Prima cerere a fost: «desenează-mi planul casei în AutoCAD». AI-ul a estimat dimensiunile după proporțiile din schiță și a desenat planul. Atunci am înțeles primul lucru important: AI-ul nu ghicește datele reale. Le estimează și trebuie să-i spui clar ce e real și ce nu.”

## 3. Cum lucrează tehnic (≈ 1 min)

**Slide:** o diagramă simplă:

```
Eu (cerere în română) → Claude → scripturi AutoLISP → AutoCAD → planșe PDF → verificare
```

> „Claude nu «apasă butoane» în AutoCAD. Scrie cod în AutoLISP, limbajul de programare al AutoCAD-ului, și îl trimite programului. Avantajul e că desenul devine reproductibil. Dacă se schimbă o dimensiune, modific o valoare în script și tot proiectul se redesenează, cu toate calculele refăcute. După fiecare rulare, AI-ul se uita la PDF-uri, vedea ce nu e bine, de exemplu texte suprapuse sau planșe care nu încap pe foaie, și corecta.”

## 4. Am construit o unealtă, nu doar un desen (≈ 1 min 15 s)

**Slide:** lista normelor: SR EN ISO 128, SR EN ISO 5457, I7-2011, SR EN 62676-4, GDPR.

> „La un moment dat am cerut ceva mai mult: un «skill», adică un set de reguli pe care AI-ul să le respecte de fiecare dată. Am ales eu normele: standardele SR EN ISO pentru desen tehnic, normativul I7 pentru instalații electrice și normele pentru CCTV. Skill-ul conține o bibliotecă de funcții: pereți, cote, simboluri electrice, camere cu câmp vizual, cartuș, formate de planșă. Așa, fiecare desen nou respectă automat grosimile de linie, scrisul tehnic și formatul corect. Practic, am creat o unealtă pe care o pot refolosi și la alte proiecte.”

Skill-ul se află în acest repo, în [`skill/autocad-desen-tehnic`](skill/autocad-desen-tehnic).

## 5. Proiectul în sine (≈ 2 min)

**Slide-uri:** 2–3 planșe din folderul [`PDF`](PDF), arătate pe rând.

- **Camerele (C01).** „Fiecare cameră are desenat câmpul vizual și zonele DORI, adică distanța până la care poți detecta, observa, recunoaște și identifica o persoană. A ieșit că nicio cameră nu identifica oamenii la poartă, așa că am adăugat o cameră varifocală acolo.”
- **GDPR.** „AI-ul a calculat automat ce parte din imagine iese în afara proprietății, circa 44 mp, care trebuie mascată. Legal, nu ai voie să filmezi strada sau vecinii.”
- **Secțiunile (C02).** „Pentru fiecare cameră a calculat înclinarea și «zona moartă» de sub ea.”
- **Partea electrică (E02).** „Bilanțul de puteri, alegerea UPS-ului, cu o autonomie de aproximativ o oră, căderea de tensiune pe cablu, consumul pe PoE față de cât poate da switch-ul, spațiul de stocare pentru 30 de zile.”
- **Detaliile (C03–C04).** „Rack-ul cu echipamentele, tabelul de adrese IP, cum se montează camera și antena, împământarea.”

> „Fiecare calcul l-am verificat și de mână, cu formulele din normativ.”

## 6. Ce am învățat și care sunt limitele (≈ 1 min 30 s)

**Slide:** două coloane.

| AI-ul a făcut bine | Unde a trebuit să fiu atent |
|---|---|
| Munca repetitivă: sute de linii, cote, tabele | **Datele sunt estimate.** Fără măsurători reale, proiectul arată corect, dar nu e gata de execuție. |
| Calculele, aplicate consecvent | **AI-ul greșește.** Au apărut texte suprapuse, linii întrerupte afișate continuu, pagini albe. Le-am găsit verificând rezultatul și le-am cerut corectate. |
| Propuneri pe care nu le-aș fi știut: protecție la supratensiuni, rețea separată pentru camere, acces prin VPN | **Securitatea.** AutoCAD a cerut permisiunea să ruleze cod nesemnat. Decizia i-am lăsat-o omului, nu AI-ului. |
| | **Responsabilitatea.** Un proiect electric real trebuie verificat și semnat de un proiectant atestat ANRE. AI-ul e o unealtă, nu un inginer cu semnătură. |

> „Cea mai importantă lecție: AI-ul m-a făcut mult mai rapid, dar a trebuit să știu ce să cer și să verific ce primesc. Dacă nu înțelegi domeniul, nu-ți dai seama când greșește.”

## 7. Încheiere (≈ 30 s)

**Slide:** link-ul acestui repo și structura folderului.

> „Tot proiectul e pe GitHub: planșele, PDF-urile, scripturile și unealta AI. Pentru că totul e generat din cod, când voi avea dimensiunile reale ale casei, refac tot proiectul în câteva minute. Vă mulțumesc. Aveți întrebări?”

## Întrebări posibile și răspunsuri scurte

- **„Deci n-ai făcut tu nimic?”** „Am decis eu ce se proiectează, după ce norme și ce soluții se aleg. Am verificat calculele și rezultatul și am găsit greșelile. AI-ul a executat. E ca diferența dintre arhitect și cel care trasează liniile.”
- **„Se poate construi după el?”** „Nu încă. Dimensiunile sunt estimate și lipsește semnătura unui proiectant autorizat.”
- **„Cât a durat?”** Răspunde cu durata reală a lucrului. Pentru comparație, aceeași muncă de mână ar fi durat câteva zile.
- **„De ce cod și nu desen direct?”** „Pentru că e reproductibil și verificabil: schimbi o valoare și se refac automat desenele și calculele.”

## Sfaturi pentru prezentare

- Arată 3–4 planșe, nu toate 8: C01, C02, E02 și un detaliu din C04 sunt cele mai spectaculoase.
- Dacă ai timp, arată live cum se rulează scriptul și apare desenul în AutoCAD. Pregătește și o captură de ecran, ca rezervă.
- Fii sincer cu limitele. Contează mai mult că știi unde greșește AI-ul decât un rezultat „perfect”.

Pentru detaliile proiectului, vezi [`README.md`](README.md).
