# Norme aplicate de biblioteca

Rezumat al regulilor folosite (nu reproduce textul standardelor). Pentru documentatie
oficiala se verifica editia in vigoare a fiecarui standard / normativ.

## Desen tehnic general
| Norma | Ce reglementeaza | Cum e aplicata |
|---|---|---|
| SR EN ISO 128-1, -2 | principii, tipuri si grosimi de linii | serie grosimi 0,13-0,18-0,25-0,35-0,5-0,7-1,0 mm; constructii: raport 1:2:4 (0,13/0,25/0,5 la 1:100+, 0,18/0,35/0,7 la 1:50 si mai detaliat); desen general: gros/subtire 2:1. Contur vizibil gros, muchii ascunse intrerupt subtire (ACAD_ISO02W100), axe linie-punct subtire (ACAD_ISO04W100) |
| SR EN ISO 128-3 | vederi, sectiuni, hasuri | hasura cu linii subtiri la 45 grade; textul nu e hasurat (insule) |
| SR EN ISO 129-1 | cotare | linii de cota si ajutatoare subtiri, depasire 2 mm, text deasupra liniei, lizibil de jos / din dreapta; terminatii: sageata plina (tehnic) sau bara oblica (constructii) |
| SR EN ISO 3098 | scriere | font ISOCPEUR (tip B); inaltimi 1,8 / 2,5 / 3,5 / 5 / 7 mm |
| SR EN ISO 5455 | scari | 1:1, 1:2, 1:5, 1:10, 1:20, 1:50, 1:100, 1:200, 1:500, 1:1000 (avertizare pentru alte scari) |
| SR EN ISO 5457 | formate si chenar | A4 210x297 ... A0 841x1189; chenar 20 mm stanga, 10 mm in rest, linie 0,7 mm; repere de centrare |
| SR EN ISO 7200 | cartus | dreapta-jos, latime 180 mm; campuri: beneficiar, titlu, proiect, faza, scara, data, plansa nr., intocmit, verificat, format/revizie |

## Constructii / arhitectura
| Norma / practica | Aplicare |
|---|---|
| SR ISO 7519, ISO 9431 | prezentarea planselor de constructii, zone de desen si text |
| ISO 4069 | reprezentarea materialelor in sectiune (hasuri) |
| ISO 4157 | notarea axelor (cifre / litere) si a incaperilor |
| ISO 13567 (simplificat) | straturi CAD cu prefix de disciplina: A- arhitectura, S- situatie, G- general, E- electric, C- CCTV, Z- plansa |
| Practica romaneasca | cote in cm pe planuri; niveluri in m fata de +-0,00 (pardoseala finita parter), virgula zecimala; suprafete in mp cu 2 zecimale; tabel de suprafete cu suprafata utila; plan de situatie cu Nord, retrageri si suprafata construita (Sc) |

## Instalatii electrice
| Norma | Aplicare |
|---|---|
| SR EN 60617 (IEC 60617) | forme de simboluri: prize, intrerupatoare, corpuri de iluminat, tablouri, intrerupator automat, dispozitiv diferential |
| SR EN 81346 | notare echipamente: -Q intrerupatoare automate, -W cabluri |
| SR EN 61082-1 | documente electrotehnice: schema monofilara cu tabel de circuite |
| I7-2011 | caderi de tensiune admise: 3% iluminat, 5% alte receptoare; sectiuni minime Cu: 1,5 mm2 iluminat, 2,5 mm2 prize |
| SR HD 60364-4-41 | protectie suplimentara prin RCD 30 mA pe circuitele de prize |
| SR HD 60364-4-43 / 5-52 | Ib <= In <= Iz; Iz pentru Cu/PVC, metoda B2, 30 grade C (1,5: 16,5 A; 2,5: 23 A; 4: 30 A; 6: 38 A; 10: 52 A - 2 conductoare incarcate) |

Formule: Ib = P / (U cos fi) (monofazat, 230 V) sau P / (radical3 x 400 x cos fi);
dU% = 2 L Ib cos fi / (gamma S U) x 100 (monofazat), radical3 in loc de 2 la trifazat;
gamma = 56 m/(ohm mm2) pentru Cu. Simplificari: fara reactanta, fara factori de grupare.

## CCTV
| Norma | Aplicare |
|---|---|
| SR EN 62676-4 | DORI: detectie 25 px/m, observare 62,5 px/m, recunoastere 125 px/m, identificare 250 px/m; d = Rez / (2 x px/m x tg(HFOV/2)) |
| SR EN 62676-1-1 | cerinte de sistem, grade de securitate 1-4 (se precizeaza in memoriu) |
| SR EN 50173-1 / ISO/IEC 11801 | cablare structurata: legatura permanenta max. 90 m, canal max. 100 m |
| IEEE 802.3af/at/bt | PoE: bugetul switch-ului >= suma consumurilor camerelor |
| Legea 333/2003, HG 301/2012 | obiective supuse analizei de risc la securitate fizica: proiect intocmit de persoane inscrise in registrul IGPR (de verificat daca e cazul) |
| GDPR (Reg. UE 2016/679) | semnalizarea zonelor supravegheate; camerele nu filmeaza spatiul public / proprietatea vecinilor dincolo de necesar |
