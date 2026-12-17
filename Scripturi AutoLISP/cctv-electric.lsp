;;; Proiect: instalatia electrica a sistemului CCTV - locuinta P
;;; Plansa E01: plan alimentare + impamantare + cabluri camere (A2, 1:100)
;;; Plansa E02: schema monofilara TD-CCTV, bilant puteri, calcul UPS, note (A2, 1:100)
;;; Pozitiile si dimensiunile sunt ESTIMATE (schita fara cote); puterile sunt valori uzuale de catalog.

;; ------------------------------------------------------------ date de proiect
(setq cam-lista
  '(("CAM01" (15300 10550) 270 "C-CAM-BULLET" 6.5)
    ("CAM02" (8000 10550)  270 "C-CAM-DOME"   5.5)
    ("CAM03" (4150 10850)  116 "C-CAM-BULLET" 6.5)
    ("CAM04" (18550 17250) 180 "C-CAM-BULLET" 9.0)
    ("CAM05" (18850 10850) 90  "C-CAM-BULLET" 6.5)))
(setq sw-propriu 10.0  ef-poe 0.85      ; switch: consum propriu [W], randament sursa PoE
      p-nvr 23.0 p-router 12.0 p-monitor 25.0 p-incarcare 60.0
      ups-ef 0.9 ups-pf 0.6 ups-rez 1.25 bat-ef 0.85 bat-dod 0.8 t-aut 1.0
      bat-wh 168.0                      ; UPS ales: 1000 VA / 600 W, 2 x 12 V / 7 Ah
      a-coax 0.3 a-max 3.0)             ; atenuare coax low-loss ~0,3 dB/m la 1800 MHz (estimat), max. admis 3 dB

;; ------------------------------------------------------------ fundal: situatie
(defun fundal ()
  (dt:zona '((0 10700) (4300 10700) (4300 19400) (0 19400)) "Curte lat. st.")
  (dt:zona '((4300 17100) (18700 17100) (18700 19400) (4300 19400)) "Curte spate")
  (dt:zona '((18700 10700) (20800 10700) (20800 19400) (18700 19400)) nil)
  (dt:zona '((0 7000) (11900 7000) (11900 10700) (0 10700)) "Terasa")
  (dt:zona '((11900 0) (18700 0) (18700 10700) (11900 10700)) "Curte fata")
  (dt:pl '((4300 10700) (18700 10700) (18700 17100) (4300 17100)) "S-CONSTRUCTIE" T)
  (dt:text '(12500 14600) 3.5 "C1 - LOCUINTA P" "S-TEXT" 'centru 0)
  (dt:lot '((0 0) (20800 0) (20800 19400) (0 19400)))
  (dt:nord '(23000 17500)))

(defun legenda-proiect (p / y rand)
  (defun rand (desen-fn txt)
    (apply desen-fn (list (list (car p) y)))
    (dt:text (list (+ (car p) (dt:h 12)) y) 2.5 txt "E-ETICHETE" 'stanga-mijloc 0)
    (setq y (- y (dt:h 7.5))))
  (dt:text p 3.5 "LEGENDA" "E-ETICHETE" 'stanga 0)
  (setq y (- (cadr p) (dt:h 9)))
  (rand '(lambda (q) (dt:insereaza "E-TABLOU" (dt:xy q (dt:h 4) (dt:h -1.5)) 0 "E-LEGENDA")) "Tablou electric general existent (TE)")
  (rand '(lambda (q) (dt:dreptunghi (dt:xy q 0 (dt:h -2)) (dt:xy q (dt:h 8) (dt:h 2)) "C-LEGENDA")) "Rack CCTV 9U: TD-CCTV, UPS, switch PoE, NVR, router")
  (rand '(lambda (q) (dt:insereaza "C-CAM-BULLET" (dt:xy q (dt:h 4) 0) 0 "C-LEGENDA")) "Camera IP bullet, alimentata PoE (sageata = directia de vizare)")
  (rand '(lambda (q) (dt:insereaza "C-CAM-DOME" (dt:xy q (dt:h 4) 0) 0 "C-LEGENDA")) "Camera IP dome, alimentata PoE")
  (rand '(lambda (q) (dt:linie q (dt:xy q (dt:h 8) 0) "E-TRASEE")) "Circuit 230 V C7: CYY-F 3x2,5 mm2 in tub, TE -> TD-CCTV")
  (rand '(lambda (q) (dt:linie q (dt:xy q (dt:h 8) 0) "E-TRASEE-PARDOSEALA")) "Conductor de protectie PE: MYF 6 mm2 G/V, bara PE TE -> bara PE rack")
  (rand '(lambda (q) (dt:linie q (dt:xy q (dt:h 8) 0) "C-CABLURI")) "Cablu FTP Cat6 exterior (date + PoE), in tub")
  (rand '(lambda (q) (dt:insereaza "C-ANTENA" (dt:xy q (dt:h 4) (dt:h -2.5)) 0 "C-LEGENDA")) "Antena exterioara 4G/LTE MIMO 2x2 pentru router (pe consola)")
  (rand '(lambda (q) (dt:linie q (dt:xy q (dt:h 8) 0) "C-COAX")) "2 cabluri coaxiale 50 ohm low-loss, antena -> router")
  (rand '(lambda (q) (dt:linie q (dt:xy q (dt:h 8) 0) "C-IMPAMANTARE")) "Legatura la pamant consola antena: Cu 16 mm2 -> BPE")
  (rand '(lambda (q) (dt:text (dt:xy q (dt:h 4) 0) 2.5 "SPD" "E-ETICHETE" 'centru 0)) "Protectie la supratensiuni (SPD)")
  y)

;; ------------------------------------------------------------ desen
(defun desen (/ Lcoax Lmas pierd poe-tot p-sw p-ups s-min e-nec aut p-c1 p-c2 L7 Lpe rows c fp rez7 tot-ftp lungi)
  (dt:setup 100)
  (dte:setup)
  (dtc:setup)
  (dt:mod 'situatie)
  (fundal)
  ;; ---- bilant puteri
  (setq poe-tot (apply '+ (mapcar 'last cam-lista)))
  (setq p-sw (+ sw-propriu (/ poe-tot ef-poe))
        p-ups (+ p-sw p-nvr p-router)
        s-min (* (/ p-ups ups-pf) ups-rez)
        e-nec (/ (* p-ups t-aut) (* bat-ef bat-dod))
        aut (/ (* bat-wh bat-ef bat-dod) p-ups)
        p-c1 (+ (/ p-ups ups-ef) p-incarcare)
        p-c2 p-monitor)
  (if (> e-nec bat-wh) (dt:avertizare "bateriile UPS nu asigura autonomia ceruta"))
  ;; ---- TE, rack, camere
  (dte:tablou '(4450 14000) 0 "TE")
  (dtc:echipament "9U" '(6400 12550) "RACK CCTV")
  ;; eticheta cu linie de indicatie, departe de traseele aglomerate
  (dt:pl '((7100 12850) (8300 14000) (11300 14000)) "E-ETICHETE" nil)
  (dt:text '(8400 14150) 1.8 "Rack: TD-CCTV, UPS, switch PoE, NVR," "E-ETICHETE" 'stanga 0)
  (dt:text '(8400 13650) 1.8 "SPD PoE x5, SPD coax x2, bara PE" "E-ETICHETE" 'stanga 0)
  (foreach c cam-lista
    (dt:insereaza (nth 3 c) (nth 1 c) (nth 2 c) "C-CAMERE")
    (dt:text (dt:+ (nth 1 c) (dt:* (dt:u (dt:rad (+ (nth 2 c) 180))) (dt:h 6))) 2.5 (car c) "C-ETICHETE" 'centru 0))
  ;; ---- circuit 230 V si conductor PE
  (dte:traseu '((4750 14000) (5250 14000) (5250 12550) (5700 12550)) "C7" 'perete)
  (dte:traseu '((4750 13800) (5050 13800) (5050 12350) (5700 12350)) "PE" 'pardoseala)
  ;; ---- cabluri FTP rack -> camere
  (dtc:cablu '((7100 12400) (15300 12400) (15300 10550)) "CAM01")
  (dtc:cablu '((6400 12250) (6400 11800) (8000 11800) (8000 10550)) "CAM02")
  (dtc:cablu '((5700 12250) (4850 12250) (4850 11000) (4150 10850)) "CAM03")
  (dtc:cablu '((6400 12850) (6400 16700) (18550 16700) (18550 17250)) "CAM04")
  (dtc:cablu '((7100 12700) (18400 12700) (18400 10850) (18850 10850)) "CAM05")
  ;; ---- antena 4G/LTE pe consola, fatada stanga, langa streasina
  (dtc:antena "ANT1" '(4000 16200) "4G/LTE MIMO 2x2" 6.0)
  (setq Lcoax (dtc:coax '((4000 16200) (4000 15200) (5600 15200) (5600 12850) (5700 12850)) "2 x coax"))
  (dt:pl '((3900 16200) (3700 16200) (3700 14000) (4300 14000)) "C-IMPAMANTARE" nil)
  (dt:text '(3550 15100) 1.8 "Cu 16 mm2 -> BPE" "E-ETICHETE" 'centru 90)
  (setq Lmas (+ (* 1.1 (/ (dt:lungime '((3900 16200) (3700 16200) (3700 14000) (4300 14000))) 1000.0)) 2.0)
        pierd (* Lcoax a-coax))
  (if (> pierd a-max) (dt:avertizare (strcat "atenuare coax " (dt:nr pierd 1) " dB > " (dt:nr a-max 1) " dB")))
  ;; ---- lungimi
  (setq L7 (+ (* 1.1 (/ (cdr (assoc "C7" dte:*trasee*)) 1000.0)) 2.0)
        Lpe (+ (* 1.1 (/ (cdr (assoc "PE" dte:*trasee*)) 1000.0)) 2.0))
  (setq lungi (mapcar '(lambda (c) (cons (car c) (dtc:lung-cablu (car c)))) cam-lista)
        tot-ftp (apply '+ (mapcar 'cdr lungi)))
  (foreach l lungi (if (> (cdr l) 90.0) (dt:avertizare (strcat (car l) ": FTP > 90 m"))))
  ;; ---- verificare circuit de alimentare C7 (TE -> TD-CCTV)
  (setq rez7 (dte:calcul (list "C7" "TE -> TD-CCTV" "receptor" (+ p-c1 p-c2) L7 2.5 16 "C" nil "L1" 3)))
  ;; ---- legenda, lista cabluri, cantitati (plansa E01)
  (legenda-proiect '(25000 30000))
  (setq rows (list (list "Cod" "Traseu" "Tip cablu" "L [m]")
                   (list "-W7" "TE -> TD-CCTV (rack)" "CYY-F 3x2,5 mm2" (dt:nr L7 1))
                   (list "-WPE" "Bara PE TE -> bara PE rack" "MYF 6 mm2 G/V" (dt:nr Lpe 1))))
  (setq rows (append rows (list (list "-WANT1" "ANT1 -> router (rack)" "Coax 50 ohm low-loss" (dt:nr Lcoax 1))
                                (list "-WANT2" "ANT1 -> router (rack)" "Coax 50 ohm low-loss" (dt:nr Lcoax 1))
                                (list "-WMAS" "Consola ANT1 -> BPE" "Cu 16 mm2 G/V" (dt:nr Lmas 1)))))
  (foreach l lungi
    (setq rows (append rows (list (list (strcat "-W" (car l)) (strcat "Rack -> " (car l)) "FTP Cat6 exterior" (dt:nr (cdr l) 1))))))
  (dt:text '(25000 20300) 3.5 "LISTA DE CABLURI" "E-ETICHETE" 'stanga 0)
  (dt:tabel '(25000 20000) '(22 50 40 14) rows "E-TABEL" 2.5)
  (setq rows (list (list "Nr." "Denumire" "UM" "Cant.")
    (list "1" "Intrerupator automat C16, 1P+N, 6 kA (in TE, circuit C7)" "buc" "1")
    (list "2" "RCBO C10, 1P+N, 30 mA, tip A (TD-CCTV)" "buc" "2")
    (list "3" "Rack 9U cu bara PE, PDU 230 V si cutie TD-CCTV" "buc" "1")
    (list "4" "UPS line-interactive 1000 VA / 600 W, 2 x 12 V / 7 Ah" "buc" "1")
    (list "5" "Priza dubla 16 A cu contact de protectie (service, monitor)" "buc" "1")
    (list "6" "SPD pentru linii date/PoE, Cat6 (SR EN 61643-21)" "buc" "5")
    (list "7" "SPD tip 2 in TE (numai daca nu exista)" "buc" "1")
    (list "8" "Cablu CYY-F 3x2,5 mm2" "m" (dt:nr L7 1))
    (list "9" "Conductor MYF 6 mm2 galben-verde" "m" (dt:nr Lpe 1))
    (list "10" "Cablu FTP Cat6 pentru exterior (UV)" "m" (dt:nr tot-ftp 1))
    (list "11" "Tub de protectie PVC flexibil, D 20-25 mm" "m" (dt:nr (+ L7 Lpe tot-ftp Lcoax) 1))
    (list "12" "Antena exterioara 4G/LTE MIMO 2x2, cu consola de fatada" "buc" "1")
    (list "13" "Cablu coaxial 50 ohm low-loss (tip H155 / LMR-240)" "m" (dt:nr (* 2 Lcoax) 1))
    (list "14" "SPD coaxial (descarcator cu gaz), conectori N" "buc" "2")
    (list "15" "Conectori coaxiali (N la antena, SMA la router)" "buc" "4")
    (list "16" "Conductor Cu 16 mm2 galben-verde + clema de legatura consola" "m" (dt:nr Lmas 1))))
  (dt:text '(25000 8800) 3.5 "LISTA DE CANTITATI" "E-ETICHETE" 'stanga 0)
  (dt:tabel '(25000 8500) '(10 108 12 15) rows "E-TABEL" 2.5)
  ;; ================================================= plansa E02 (zona separata)
  (dte:schema-tablou '(60000 30000)
    (list '("nume" . "TD-CCTV (rack)") (cons "cablu" "din TE, C7: CYY-F 3x2,5") (cons "L" L7) '("In" . 16) '("rcd" . nil) '("ks" . 1.0))
    (list (list "C1" "UPS 1000 VA: switch PoE, NVR, router" "receptor" (fix (+ p-c1 0.5)) 2.0 1.5 10 "C" 30 "L1" 3 "H05VV-F")
          (list "C2" "Priza service / monitor" "priza" (fix p-c2) 3.0 2.5 10 "C" 30 "L1" 3 "H05VV-F")))
  (dt:text '(60000 31200) 2.5 "Protectia din TE (-Q0 = circuitul C7, C16) - tablou existent" "E-SCHEMA-TEXT" 'stanga 0)
  ;; ---- bilant de puteri
  (setq rows (list (list "Receptor" "Buc" "P [W]" "Alimentare")
    (list "Camere IP (5 buc), consum PoE" "5" (dt:nr poe-tot 1) "din switch")
    (list "Switch PoE 8 p: 10 W + PoE / 0,85" "1" (dt:nr p-sw 1) "UPS")
    (list "NVR 8 canale + HDD" "1" (dt:nr p-nvr 1) "UPS")
    (list "Router 4G/LTE (antena ANT1)" "1" (dt:nr p-router 1) "UPS")
    (list "TOTAL sarcina UPS (Pups)" "" (dt:nr p-ups 1) "")
    (list "Incarcare baterii (estimat)" "" (dt:nr p-incarcare 1) "C1")
    (list "C1 = Pups / 0,9 + incarcare" "" (dt:nr p-c1 1) "TD-CCTV")
    (list "C2 = monitor 22 inch" "1" (dt:nr p-c2 1) "TD-CCTV")
    (list "TOTAL circuit C7 din TE" "" (dt:nr (+ p-c1 p-c2) 1) "TE")))
  (dt:text '(72000 30300) 3.5 "BILANT DE PUTERI" "E-ETICHETE" 'stanga 0)
  (setq fp (dt:tabel '(72000 30000) '(70 12 18 26) rows "E-TABEL" 2.5))
  ;; ---- calcul UPS si verificare C7
  (dt:mtext (list 72000 (- (cadr fp) (dt:h 6))) 2.5 126
    (strcat "CALCUL UPS\\P"
      "Putere aparenta minima: S = Pups / pf x 1,25 = " (dt:nr p-ups 1) " / 0,6 x 1,25 = " (dt:nr s-min 0) " VA  ->  ales 1000 VA / 600 W.\\P"
      "Energie necesara pentru " (dt:nr t-aut 1) " h: E = Pups x t / (0,85 x 0,8) = " (dt:nr e-nec 0) " Wh  <=  baterii 2 x 12 V x 7 Ah = " (dt:nr bat-wh 0) " Wh.\\P"
      "Autonomie estimata: " (dt:nr bat-wh 0) " x 0,85 x 0,8 / " (dt:nr p-ups 1) " = " (dt:nr aut 2) " h.\\P\\P"
      "VERIFICARE CIRCUIT C7 (TE -> TD-CCTV)\\P"
      "P = " (dt:nr (+ p-c1 p-c2) 0) " W;  Ib = " (dt:nr (nth 2 rez7) 2) " A <= In = 16 A <= Iz = " (dt:nr (nth 4 rez7) 1)
      " A;  L = " (dt:nr L7 1) " m;  dU = " (dt:nr (nth 3 rez7) 3) " % <= 5 %  ->  " (nth 5 rez7) "\\P\\P"
      "ATENUARE CABLU COAXIAL ANTENA (pe fiecare cablu)\\P"
      "A = L x a = " (dt:nr Lcoax 1) " m x " (dt:nr a-coax 2) " dB/m = " (dt:nr pierd 2) " dB  <=  " (dt:nr a-max 1) " dB  ->  "
      (if (<= pierd a-max) "OK" "DEPASIT - cablu cu pierderi mai mici sau router mai aproape"))
    "E-SCHEMA-TEXT")
  ;; ---- note tehnice
  (dt:mtext '(72000 13000) 2.5 126
    (strcat "NOTE TEHNICE\\P"
      "1. Alimentarea sistemului CCTV se face din tabloul existent TE printr-un circuit dedicat C7 (C16, 1P+N), cablu CYY-F 3x2,5 mm2 pozat in tub de protectie, pana la cutia TD-CCTV din rack.\\P"
      "2. TD-CCTV: doua RCBO C10, 30 mA, tip A - C1 pentru UPS (switch PoE, NVR, router), C2 pentru priza de service / monitor.\\P"
      "3. Camerele se alimenteaza exclusiv prin PoE (IEEE 802.3af/at) din switch; nu se aduc circuite de 230 V la camere.\\P"
      "4. Impamantare: bara PE a rack-ului se leaga la bara PE din TE cu conductor MYF 6 mm2 galben-verde; carcasa rack-ului, UPS-ul si SPD-urile se leaga la bara PE.\\P"
      "5. Supratensiuni: pe fiecare cablu FTP care iese in exterior se monteaza SPD pentru date/PoE la intrarea in rack (SR EN 61643-21), legat la bara PE; in TE se verifica existenta SPD tip 2, altfel se monteaza.\\P"
      "6. Cablurile FTP Cat6 de exterior (rezistente UV) se pozeaza in tub; lungimea fiecarei legaturi <= 90 m (SR EN 50173-1).\\P"
      "7. Antena ANT1 (4G/LTE MIMO 2x2) se monteaza pe consola pe fatada, la cca. 6 m, cu vedere spre releu; consola se leaga la priza de pamant / BPE cu conductor Cu 16 mm2 (SR EN 60728-11), iar fiecare cablu coaxial primeste SPD la intrarea in cladire, legat la bara PE. Daca exista instalatie de paratrasnet, antena se amplaseaza in zona protejata (SR EN 62305-3).\\P"
      "8. Normative: I7-2011, SR HD 60364-4-41, -4-43, -5-52, SR EN 62676-1-1, SR EN 60728-11. Puterile sunt valori de catalog estimate - se reverifica dupa echipamentele alese.")
    "E-SCHEMA-TEXT")
  ;; ---- planse
  (dt:plansa "E01 PLAN ALIMENTARE CCTV" "A1" 100 '(-3000 -5000) '(41000 31500)
    '(("beneficiar" . "-") ("proiect" . "Locuinta P - instalatii electrice CCTV")
      ("titlu" . "PLAN ALIMENTARE SI CABLARE CCTV") ("faza" . "PT") ("data" . "12.2026")
      ("plansa" . "E01") ("intocmit" . "Claude") ("verificat" . "-")))
  (dt:plansa "E02 SCHEMA TD-CCTV SI CALCULE" "A2" 100 '(59000 2000) '(86500 32000)
    '(("beneficiar" . "-") ("proiect" . "Locuinta P - instalatii electrice CCTV")
      ("titlu" . "SCHEMA MONOFILARA TD-CCTV, BILANT, CALCUL UPS") ("faza" . "PT") ("data" . "12.2026")
      ("plansa" . "E02") ("intocmit" . "Claude") ("verificat" . "-")))
  (dt:log (strcat "bilant: Pups=" (dt:nr-pct p-ups 1) " W, Smin=" (dt:nr-pct s-min 0) " VA, autonomie=" (dt:nr-pct aut 2)
                  " h, C7: P=" (dt:nr-pct (+ p-c1 p-c2) 0) " W, dU=" (dt:nr-pct (nth 3 rez7) 3) "%, " (nth 5 rez7))))
