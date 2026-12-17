;;; PROIECT COMPLET - SISTEM DE SUPRAVEGHERE VIDEO SI INSTALATIA ELECTRICA AFERENTA
;;; Locuinta P. Toate dimensiunile, pozitiile si puterile sunt ESTIMATE (schita fara cote,
;;; echipamente de catalog uzuale) - se reverifica la executie.
;;;   G01  borderou, ipoteze, lista de cantitati, recomandari, program de control   A1 1:100
;;;   E01  plan alimentare si cablare                                               A1 1:100
;;;   E02  schema monofilara TD-CCTV, bilant, calcul UPS                            A2 1:100
;;;   E03  schema monofilara TE existent completat (C7 + SPD T2)                    A2 1:100
;;;   C01  plan CCTV: campuri vizuale, DORI, zone de mascare GDPR, panouri          A1 1:100
;;;   C02  sectiuni verticale prin campul camerelor (inclinare, zona moarta)        A1 1:50
;;;   C03  rack 12U, schema bloc, tabel porturi si adrese IP                         A1 1:10
;;;   C04  detalii de montaj: camera, antena, impamantare, panou GDPR                A1 1:10

;; ------------------------------------------------------------ date de proiect
;; (nume pozitie directie bloc PoE[W] spec)
(setq cam-lista
  '(("CAM01" (15300 10550) 270 "C-CAM-BULLET" 6.5 "bullet"
     (("rez" . 2560) ("hfov" . 103) ("dist" . 10.5) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 2,8mm") ("h" . 2.7)))
    ("CAM02" (8000 10550) 270 "C-CAM-DOME" 5.5 "dome"
     (("rez" . 2560) ("hfov" . 103) ("dist" . 3.7) ("poe" . 5.5) ("mbps" . 4.0) ("model" . "4MP 2,8mm") ("h" . 2.5)))
    ("CAM03" (4150 10850) 116 "C-CAM-BULLET" 6.5 "bullet"
     (("rez" . 2560) ("hfov" . 54) ("dist" . 9.6) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 6mm") ("h" . 2.7)))
    ("CAM04" (18550 17250) 180 "C-CAM-BULLET" 9.0 "bullet"
     (("rez" . 3840) ("hfov" . 40) ("dist" . 14.4) ("poe" . 9.0) ("mbps" . 8.0) ("model" . "8MP 8mm") ("h" . 2.7)))
    ("CAM05" (18850 10850) 90 "C-CAM-BULLET" 6.5 "bullet"
     (("rez" . 2560) ("hfov" . 54) ("dist" . 8.5) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 6mm") ("h" . 2.7)))
    ("CAM06" (13000 10550) 285 "C-CAM-BULLET" 9.0 "bullet"
     (("rez" . 3840) ("hfov" . 45) ("dist" . 12.0) ("poe" . 9.0) ("mbps" . 8.0) ("model" . "8MP var. 2,8-12") ("h" . 2.7)))))
(setq sw-propriu 10.0 ef-poe 0.85 buget-poe 65.0
      p-nvr 28.0 p-router 12.0 p-monitor 25.0 p-incarcare 60.0
      ups-ef 0.9 ups-pf 0.6 ups-rez 1.25 bat-ef 0.85 bat-dod 0.8 t-aut 1.0 bat-wh 168.0
      a-coax 0.3 a-max 3.0
      hdd-tb 12.0 zile 30 ore 24
      ht 1.8)                                         ; inaltimea capului tintei [m]
(setq lot-pts '((0 0) (20800 0) (20800 19400) (0 19400)))
(setq cartus-std '(("beneficiar" . "-") ("proiect" . "Locuinta P - supraveghere video si alimentare")
                   ("faza" . "PT") ("data" . "12.2026") ("intocmit" . "Claude") ("verificat" . "-")))
(defun cartus (titlu nr) (append cartus-std (list (cons "titlu" titlu) (cons "plansa" nr))))

;; ------------------------------------------------------------ fundal: situatie
(defun fundal (ox / tr trl)
  (defun tr (q) (list (+ (car q) ox) (cadr q)))
  (defun trl (l) (mapcar 'tr l))
  (dt:zona (trl '((0 10700) (4300 10700) (4300 19400) (0 19400))) "Curte lat. st.")
  (dt:zona (trl '((4300 17100) (18700 17100) (18700 19400) (4300 19400))) "Curte spate")
  (dt:zona (trl '((18700 10700) (20800 10700) (20800 19400) (18700 19400))) nil)
  (dt:text (tr '(19750 14000)) 2.5 "Curte lat. dr." "S-TEXT" 'centru 90)
  (dt:zona (trl '((0 7000) (11900 7000) (11900 10700) (0 10700))) "Terasa")
  (dt:zona (trl '((11900 0) (18700 0) (18700 10700) (11900 10700))) "Curte fata")
  (dt:pl (trl '((4300 10700) (18700 10700) (18700 17100) (4300 17100))) "S-CONSTRUCTIE" T)
  (dt:text (tr '(12500 15300)) 3.5 "C1 - LOCUINTA P" "S-TEXT" 'centru 0)
  (dt:lot (trl lot-pts))
  ;; poarta auto culisanta si portita (estimate)
  (dt:dreptunghi (tr '(14500 -80)) (tr '(17500 80)) "S-AMENAJARI")
  (dt:text (tr '(16000 -700)) 1.8 "Poarta auto" "S-TEXT" 'centru 0)
  (dt:linie (tr '(12400 0)) (tr '(12400 1000)) "S-AMENAJARI")
  (dt:arc (tr '(12400 0)) 1000 0 90 "S-AMENAJARI")
  (dt:text (tr '(12900 -700)) 1.8 "Portita" "S-TEXT" 'centru 0)
   (dt:text (tr '(6000 -1500)) 2.5 "STRADA" "S-TEXT" 'centru 0)
  (dt:cote-ext (trl '((0 19400) (4300 19400) (18700 19400) (20800 19400))) (dt:h 10))
  (dt:cote-ext (trl '((0 0) (0 7000) (0 10700) (0 19400))) (dt:h 10))
  (dt:nord (tr '(23000 17500))))

;; eticheta cu linie de indicatie (detalii)
(defun et (pa pb txt / s)
  (setq s (if (< (car pb) (car pa)) -1 1))
  (dt:cerc pa (dt:h 0.5) "G-TEXT")
  (dt:pl (list pa pb (dt:xy pb (* s (dt:h 3)) 0)) "G-TEXT" nil)
  (dt:text (dt:xy pb (* s (dt:h 4)) 0) 1.8 txt "G-TEXT" (if (> s 0) 'stanga-mijloc 'dreapta-mijloc) 0))

;; linie de rupere orizontala intre x1 si x2
(defun rupere (x1 x2 y / xm d)
  (setq xm (/ (+ x1 x2) 2.0) d (dt:h 1.5))
  (dt:pl (list (list (- x1 d) y) (list (- xm d) y) (list (- xm (/ d 2)) (+ y d)) (list (+ xm (/ d 2)) (- y d))
               (list (+ xm d) y) (list (+ x2 d) y)) "G-VIZIBIL" nil))

;; perete in sectiune: zidarie + termoizolatie (x0 = fata interioara)
(defun perete-sect (x0 y1 y2 gz gi)
  (dt:hasura (list (list x0 y1) (list (+ x0 gz) y1) (list (+ x0 gz) y2) (list x0 y2)) "zidarie" "G-VIZIBIL")
  (dt:hasura (list (list (+ x0 gz) y1) (list (+ x0 gz gi) y1) (list (+ x0 gz gi) y2) (list (+ x0 gz) y2)) "izolatie" "G-VIZIBIL")
  (rupere x0 (+ x0 gz gi) y1)
  (rupere x0 (+ x0 gz gi) y2))

(defun legenda-e01 (p / y rand)
  (defun rand (desen-fn txt)
    (apply desen-fn (list (list (car p) y)))
    (dt:text (list (+ (car p) (dt:h 12)) y) 2.5 txt "E-ETICHETE" 'stanga-mijloc 0)
    (setq y (- y (dt:h 7.5))))
  (dt:text p 3.5 "LEGENDA" "E-ETICHETE" 'stanga 0)
  (setq y (- (cadr p) (dt:h 9)))
  (rand '(lambda (q) (dt:insereaza "E-TABLOU" (dt:xy q (dt:h 4) (dt:h -1.5)) 0 "E-LEGENDA")) "Tablou electric general existent (TE), completat cu C7 si SPD T2")
  (rand '(lambda (q) (dt:dreptunghi (dt:xy q 0 (dt:h -2)) (dt:xy q (dt:h 8) (dt:h 2)) "C-LEGENDA")) "Rack CCTV 12U: TD-CCTV, UPS, switch PoE, NVR, router (vezi C03)")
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

;; ================================================================ DESEN
(defun desen (/ Lcoax Lmas pierd poe-tot mbps-tot tb p-sw p-ups s-min e-nec aut p-c1 p-c2 L7 Lpe rows fp rez7
                tot-ftp lungi ox m i c x0 y0 sec masc nr-cam col)
  (dt:setup 100)
  (dte:setup)
  (dtc:setup)
  (dt:mod 'situatie)
  (setq nr-cam (length cam-lista))
  ;; ---------------------------------------------------- bilant
  (setq poe-tot (apply '+ (mapcar '(lambda (c) (nth 4 c)) cam-lista))
        mbps-tot (apply '+ (mapcar '(lambda (c) (cdr (assoc "mbps" (nth 6 c)))) cam-lista)))
  (setq tb (/ (* mbps-tot 3600.0 ore zile) 8.0 1.0e6))
  (setq p-sw (+ sw-propriu (/ poe-tot ef-poe))
        p-ups (+ p-sw p-nvr p-router)
        s-min (* (/ p-ups ups-pf) ups-rez)
        e-nec (/ (* p-ups t-aut) (* bat-ef bat-dod))
        aut (/ (* bat-wh bat-ef bat-dod) p-ups)
        p-c1 (+ (/ p-ups ups-ef) p-incarcare)
        p-c2 p-monitor)
  (if (> e-nec bat-wh) (dt:avertizare "bateriile UPS nu asigura autonomia ceruta"))
  (if (> poe-tot buget-poe) (dt:avertizare "bugetul PoE al switch-ului este depasit"))
  (if (> tb hdd-tb) (dt:avertizare "capacitatea HDD nu acopera retentia ceruta"))

  ;; ====================================================== E01 (origine 0,0)
  (fundal 0)
  (dte:tablou '(4450 14000) 0 "TE")
  (dtc:echipament "12U" '(6400 12550) "RACK CCTV")
  (dt:pl '((7100 12850) (8300 14000) (11300 14000)) "E-ETICHETE" nil)
  (dt:text '(8400 14150) 1.8 "Rack: TD-CCTV, UPS, switch PoE, NVR," "E-ETICHETE" 'stanga 0)
  (dt:text '(8400 13650) 1.8 "router, SPD PoE x6, SPD coax x2, bara PE" "E-ETICHETE" 'stanga 0)
  (foreach c cam-lista
    (dt:insereaza (nth 3 c) (nth 1 c) (nth 2 c) "C-CAMERE")
    (dt:text (dt:+ (nth 1 c) (dt:* (dt:u (dt:rad (+ (nth 2 c) 180))) (dt:h 6))) 2.5 (car c) "C-ETICHETE" 'centru 0))
  (dte:traseu '((4750 14000) (5250 14000) (5250 12550) (5700 12550)) "C7" 'perete)
  (dte:traseu '((4750 13800) (5050 13800) (5050 12350) (5700 12350)) "PE" 'pardoseala)
  (dtc:cablu '((7100 12400) (15300 12400) (15300 10550)) "CAM01")
  (dtc:cablu '((6400 12250) (6400 11800) (8000 11800) (8000 10550)) "CAM02")
  (dtc:cablu '((5700 12250) (4850 12250) (4850 11000) (4150 10850)) "CAM03")
  (dtc:cablu '((6400 12850) (6400 16700) (18550 16700) (18550 17250)) "CAM04")
  (dtc:cablu '((7100 12700) (18400 12700) (18400 10850) (18850 10850)) "CAM05")
  (dtc:cablu '((6800 12250) (6800 12000) (13000 12000) (13000 10550)) "CAM06")
  (dtc:antena "ANT1" '(4000 16200) "4G/LTE MIMO 2x2" 6.0)
  (setq Lcoax (dtc:coax '((4000 16200) (4000 15200) (5600 15200) (5600 12850) (5700 12850)) "2 x coax"))
  (dt:pl '((3900 16200) (3700 16200) (3700 14000) (4300 14000)) "C-IMPAMANTARE" nil)
  (dt:text '(3550 15100) 1.8 "Cu 16 mm2 -> BPE" "E-ETICHETE" 'centru 90)
  (setq Lmas (+ (* 1.1 (/ (dt:lungime '((3900 16200) (3700 16200) (3700 14000) (4300 14000))) 1000.0)) 2.0)
        pierd (* Lcoax a-coax))
  (if (> pierd a-max) (dt:avertizare "atenuare coax depasita"))
  (setq L7 (+ (* 1.1 (/ (cdr (assoc "C7" dte:*trasee*)) 1000.0)) 2.0)
        Lpe (+ (* 1.1 (/ (cdr (assoc "PE" dte:*trasee*)) 1000.0)) 2.0))
  (setq lungi (mapcar '(lambda (c) (cons (car c) (dtc:lung-cablu (car c)))) cam-lista)
        tot-ftp (apply '+ (mapcar 'cdr lungi)))
  (foreach l lungi (if (> (cdr l) 90.0) (dt:avertizare (strcat (car l) ": FTP > 90 m"))))
  (setq rez7 (dte:calcul (list "C7" "TE -> TD-CCTV" "receptor" (+ p-c1 p-c2) L7 2.5 16 "C" nil "L1" 3)))
  (legenda-e01 '(25000 30000))
  (setq rows (list (list "Cod" "Traseu" "Tip cablu" "L [m]")
                   (list "-W7" "TE -> TD-CCTV (rack)" "CYY-F 3x2,5 mm2" (dt:nr L7 1))
                   (list "-WPE" "Bara PE TE -> bara PE rack" "MYF 6 mm2 G/V" (dt:nr Lpe 1))
                   (list "-WANT1" "ANT1 -> router (rack)" "Coax 50 ohm low-loss" (dt:nr Lcoax 1))
                   (list "-WANT2" "ANT1 -> router (rack)" "Coax 50 ohm low-loss" (dt:nr Lcoax 1))
                   (list "-WMAS" "Consola ANT1 -> BPE" "Cu 16 mm2 G/V" (dt:nr Lmas 1))))
  (foreach l lungi
    (setq rows (append rows (list (list (strcat "-W" (car l)) (strcat "Rack -> " (car l)) "FTP Cat6 exterior" (dt:nr (cdr l) 1))))))
  (dt:text '(25000 20300) 3.5 "LISTA DE CABLURI" "E-ETICHETE" 'stanga 0)
  (dt:tabel '(25000 20000) '(22 50 40 14) rows "E-TABEL" 2.5)
  (dt:mtext '(25000 9000) 2.5 140
    (strcat "NOTE\\P1. Pozitiile TE, rack, camere si antena sunt estimate; traseele prin casa sunt schematice si se stabilesc la executie, pe drumul cel mai scurt, in tub.\\P"
            "2. Toate cablurile FTP intra in rack prin SPD PoE (C03). Detalii de montaj: plansa C04. Schemele: E02, E03.")
    "E-ETICHETE")

  ;; ====================================================== E02 (origine 60000)
  (dte:schema-tablou '(60000 30000)
    (list '("nume" . "TD-CCTV (rack)") (cons "cablu" "din TE, C7: CYY-F 3x2,5") (cons "L" L7) '("In" . 16) '("rcd" . nil) '("ks" . 1.0))
    (list (list "C1" "UPS 1000 VA: switch PoE, NVR, router" "receptor" (fix (+ p-c1 0.5)) 2.0 1.5 10 "C" 30 "L1" 3 "H05VV-F")
          (list "C2" "Priza service / monitor" "priza" (fix p-c2) 3.0 2.5 10 "C" 30 "L1" 3 "H05VV-F")))
  (dt:text '(60000 31200) 2.5 "Protectia din TE (-Q0 = circuitul C7, C16) - vezi E03" "E-SCHEMA-TEXT" 'stanga 0)
  (setq rows (list (list "Receptor" "Buc" "P [W]" "Alimentare")
    (list (strcat "Camere IP (" (itoa nr-cam) " buc), consum PoE") (itoa nr-cam) (dt:nr poe-tot 1) "din switch")
    (list "Switch PoE 8 p: 10 W + PoE / 0,85" "1" (dt:nr p-sw 1) "UPS")
    (list "NVR 8 canale + 2 HDD" "1" (dt:nr p-nvr 1) "UPS")
    (list "Router 4G/LTE (antena ANT1)" "1" (dt:nr p-router 1) "UPS")
    (list "TOTAL sarcina UPS (Pups)" "" (dt:nr p-ups 1) "")
    (list "Incarcare baterii (estimat)" "" (dt:nr p-incarcare 1) "C1")
    (list "C1 = Pups / 0,9 + incarcare" "" (dt:nr p-c1 1) "TD-CCTV")
    (list "C2 = monitor 22 inch" "1" (dt:nr p-c2 1) "TD-CCTV")
    (list "TOTAL circuit C7 din TE" "" (dt:nr (+ p-c1 p-c2) 1) "TE")))
  (dt:text '(72000 30300) 3.5 "BILANT DE PUTERI" "E-ETICHETE" 'stanga 0)
  (setq fp (dt:tabel '(72000 30000) '(70 12 18 26) rows "E-TABEL" 2.5))
  (dt:mtext (list 72000 (- (cadr fp) (dt:h 6))) 2.5 126
    (strcat "CALCUL UPS\\P"
      "Putere aparenta minima: S = Pups / pf x 1,25 = " (dt:nr p-ups 1) " / 0,6 x 1,25 = " (dt:nr s-min 0) " VA  ->  ales 1000 VA / 600 W (rackabil 2U, port USB/retea pentru oprire controlata).\\P"
      "Energie necesara pentru " (dt:nr t-aut 1) " h: E = Pups x t / (0,85 x 0,8) = " (dt:nr e-nec 0) " Wh  <=  baterii 2 x 12 V x 7 Ah = " (dt:nr bat-wh 0) " Wh.\\P"
      "Autonomie estimata: " (dt:nr bat-wh 0) " x 0,85 x 0,8 / " (dt:nr p-ups 1) " = " (dt:nr aut 2) " h.\\P\\P"
      "VERIFICARE CIRCUIT C7 (TE -> TD-CCTV)\\P"
      "P = " (dt:nr (+ p-c1 p-c2) 0) " W;  Ib = " (dt:nr (nth 2 rez7) 2) " A <= In = 16 A <= Iz = " (dt:nr (nth 4 rez7) 1)
      " A;  L = " (dt:nr L7 1) " m;  dU = " (dt:nr (nth 3 rez7) 3) " % <= 5 %  ->  " (nth 5 rez7) "\\P\\P"
      "BUGET PoE\\P"
      "Consum camere " (dt:nr poe-tot 1) " W <= buget switch " (dt:nr buget-poe 0) " W  (rezerva " (dt:nr (* 100.0 (- 1.0 (/ poe-tot buget-poe))) 0) " %)\\P\\P"
      "STOCARE\\P"
      (dt:nr mbps-tot 0) " Mbps x 3600 x " (itoa ore) " h x " (itoa zile) " zile / 8 = " (dt:nr tb 2) " TB  <=  2 x 6 TB = " (dt:nr hdd-tb 0) " TB  ->  "
      (if (<= tb hdd-tb) "OK" "INSUFICIENT") ". Cu H.265+ necesarul scade cu cca. 40 %.\\P\\P"
      "ATENUARE CABLU COAXIAL ANTENA (pe fiecare cablu)\\P"
      "A = L x a = " (dt:nr Lcoax 1) " m x " (dt:nr a-coax 2) " dB/m = " (dt:nr pierd 2) " dB  <=  " (dt:nr a-max 1) " dB  ->  "
      (if (<= pierd a-max) "OK" "DEPASIT"))
    "E-SCHEMA-TEXT")
  (dt:mtext '(72000 9000) 2.5 126
    (strcat "NOTE TEHNICE\\P"
      "1. TD-CCTV (in rack): doua RCBO C10, 30 mA, tip A - C1 pentru UPS (switch PoE, NVR, router), C2 pentru priza de service / monitor.\\P"
      "2. Camerele se alimenteaza exclusiv prin PoE (IEEE 802.3af/at); nu se aduc circuite de 230 V la camere.\\P"
      "3. Bara PE a rack-ului se leaga la bara PE din TE (MYF 6 mm2); carcasa rack, UPS, SPD-urile si consola antenei se leaga la bara PE / BPE (detaliul 3, C04).\\P"
      "4. Normative: I7-2011, SR HD 60364-4-41, -4-43, -5-52, SR EN 62676-1-1, SR EN 61643-11/-21, SR EN 60728-11.")
    "E-SCHEMA-TEXT")

  ;; ====================================================== E03 (origine 150000)
  (dte:schema-tablou '(150000 30000)
    (list '("nume" . "TE (existent, completat)") '("cablu" . "bransament existent CYY-F 3x10") '("L" . 15) '("In" . 40)
          '("rcd" . nil) '("ks" . 0.7) '("spd" . "SPD T2, 1P+N, Up<=1,5 kV, In 20 kA"))
    (list '("C1" "Iluminat interior (existent)" "iluminat" 800 20 1.5 10 "C" nil "L1" 3)
          '("C2" "Prize camere (existent)" "priza" 2000 25 2.5 16 "C" 30 "L1" 3)
          '("C3" "Prize bucatarie (existent)" "priza" 2500 15 2.5 16 "C" 30 "L1" 3)
          '("C4" "Masina de spalat (existent)" "priza" 2200 12 2.5 16 "C" 30 "L1" 3)
          '("C5" "Centrala / boiler (existent)" "receptor" 2000 10 2.5 16 "C" 30 "L1" 3)
          '("C6" "Iluminat exterior (existent)" "iluminat" 300 30 1.5 10 "C" 30 "L1" 3)
          (list "C7" "CCTV - TD-CCTV rack (NOU)" "receptor" (fix (+ p-c1 p-c2 0.5)) L7 2.5 16 "C" nil "L1" 3)))
  (dt:mtext '(150000 1500) 2.5 200
    (strcat "NOTE: Circuitele C1-C6 sunt PRESUPUSE si se inlocuiesc cu cele reale dupa releveul tabloului existent. "
            "Lucrari noi in TE: circuitul C7 (MCB C16, 1P+N, 6 kA) pentru rack-ul CCTV si descarcatorul SPD tip 2 (numai daca nu exista), "
            "protejat cu MCB C25, legat la bara PE cu conductor de min. 6 mm2, lungime totala a legaturilor <= 0,5 m (SR HD 60364-5-534). "
            "C7 nu are diferential propriu: circuitele din TD-CCTV sunt protejate cu RCBO 30 mA.")
    "E-SCHEMA-TEXT")

  ;; ====================================================== C01 (origine 100000)
  (setq ox 100000)
  (fundal ox)
  (foreach c cam-lista
    (dtc:camera (car c) (dt:xy (nth 1 c) ox 0) (nth 2 c) (nth 5 c) (nth 6 c)))
  (setq masc (dtc:mascare (mapcar '(lambda (q) (dt:xy q ox 0)) lot-pts)))
  (dtc:panou (list (+ ox 12900) -450) 0)
  (dtc:panou (list (+ ox 17900) -450) 0)
  (dtc:echipament "12U" (list (+ ox 6400) 12550) "RACK CCTV")
  (dtc:legenda (list (+ ox 25000) 31000))
  (dtc:tabel (list (+ ox 25000) 21000) buget-poe zile ore)
  (dt:mtext (list (+ ox 25000) 9500) 2.5 150
    (strcat "PROTECTIA DATELOR (GDPR, Legea 190/2018)\\P"
      "1. Zonele hasurate rosu (total cca. " (dt:nr masc 0) " mp) sunt in afara proprietatii: se configureaza ca zone de mascare (privacy mask) in camera / NVR; "
      "nu se filmeaza strada, trotuarul sau proprietatile vecine.\\P"
      "2. Panourile de avertizare (detaliul 4, C04) se monteaza inainte de intrarea in zona supravegheata, la poarta si la portita.\\P"
      "3. Retentie " (itoa zile) " zile, suprascriere automata; acces la inregistrari doar pentru proprietar, cu parola individuala.\\P"
      "4. CAM06 (poarta): obiectiv varifocal 2,8-12 mm reglat la cca. 45 grd -> identificare (250 px/m) pana la cca. 18 m.\\P"
      "5. Unghiurile camerelor se reverifica pe teren, cu imaginea live, inainte de fixarea definitiva.")
    "C-ETICHETE")

  ;; ====================================================== C02 sectiuni 1:50 (origine 0,-100000)
  (setq m (dt:scara-locala 50))
  (dt:text '(0 -73600) 3.5 "SECTIUNI VERTICALE PRIN CAMPUL VIZUAL AL CAMERELOR" "C-ETICHETE" 'stanga 0)
  (dt:text '(0 -74300) 2.5
    (strcat "Inclinarea se alege astfel incat marginea superioara a campului sa atinga capul unei persoane (h = " (dt:nr ht 2)
            " m) la distanta utila; zona moarta = distanta de la perete pana unde capul intra in cadru. Cote in metri.")
    "C-ETICHETE" 'stanga 0)
  (setq i 0)
  (foreach c dtc:*camere*
    (setq col (rem i 2)
          x0 (+ 1500 (* col 20500))
          y0 (- -80500 (* (/ i 2) 8500)))
    (setq sec (dtc:sectiune c (list x0 y0) 1 ht))
    (dt:log (strcat (car c) ": inclinare " (dt:nr-pct (car sec) 0) " grd, zona moarta " (dt:nr-pct (caddr sec) 2) " m"))
    (setq i (1+ i)))
  (dt:scara-gata m 100)

  ;; ====================================================== C03 rack 1:10 (origine 0,-200000)
  (setq m (dt:scara-locala 10))
  (dt:mod 'tehnic)
  (dt:text '(200 -195350) 3.5 "C03 - RACK CCTV 12U, SCHEMA BLOC, PORTURI SI ADRESE IP" "C-ETICHETE" 'stanga 0)
  (dtc:schema-bloc '(200 -195700) "SW1 8xPoE 65W" "NVR 8 can., 2x6 TB")
  (dt:text '(200 -196750) 3.5 "VEDERE FRONTALA RACK 12U (perete, 600 x 450 mm)" "C-ETICHETE" 'stanga 0)
  (dtc:rack '(500 -197700) 12
    '((1 2 "UPS 1000 VA / 600 W")
      (3 1 "PDU 8 x Schuko")
      (4 1 "TD-CCTV (sina DIN)")
      (5 2 "NVR 8 can., 2 x 6 TB")
      (7 1 "Organizator cabluri")
      (8 1 "Switch 8 PoE + 2 uplink")
      (9 1 "Patch panel 12 x Cat6")
      (10 1 "SPD PoE x6, SPD coax x2")
      (11 1 "Raft: router 4G/LTE")
      (12 1 "Ventilator 2 x 120 mm")))
  (setq rows (list (list "U" "Echipament" "Caracteristici (estimate)" "P [W]")
    (list "1-2" "UPS line-interactive" "1000 VA / 600 W, 2 x 12 V 7 Ah, USB/SNMP" "-")
    (list "3" "PDU" "8 prize Schuko, intrerupator, alimentat din UPS" "-")
    (list "4" "TD-CCTV" "2 x RCBO C10 30 mA tip A, bara PE, sina DIN" "-")
    (list "5-6" "NVR" "8 canale, H.265+, 2 x HDD 6 TB supraveghere" (dt:nr p-nvr 0))
    (list "7" "Organizator" "panou cu inele pentru patch-corduri" "-")
    (list "8" "Switch PoE" "8 x GbE PoE+ (65 W), 2 x uplink, VLAN, administrabil" (dt:nr p-sw 0))
    (list "9" "Patch panel" "12 x RJ45 Cat6 STP, ecranat, legat la PE" "-")
    (list "10" "SPD date" "6 x SPD PoE Cat6 + 2 x SPD coax N, pe bara PE" "-")
    (list "11" "Router 4G/LTE" "2 x SMA antena externa, VPN, firewall" (dt:nr p-router 0))
    (list "12" "Ventilatie" "2 x 120 mm cu termostat, filtru" "-")))
  (dt:tabel '(1500 -196950) '(10 38 88 12) rows "C-ETICHETE" 2.5)
  (setq rows (list (list "Echipament" "Port switch" "Patch" "SPD" "Adresa IP" "VLAN" "Cablu")))
  (setq i 1)
  (foreach c cam-lista
    (setq rows (append rows (list (list (car c) (strcat "P" (itoa i) " PoE") (strcat "PP" (itoa i)) (strcat "SPD" (itoa i))
                                        (strcat "192.168.10." (itoa (+ 10 i))) "10 CCTV" (strcat "-W" (car c))))))
    (setq i (1+ i)))
  (setq rows (append rows (list (list "NVR" "P9 uplink" "-" "-" "192.168.10.2" "10 CCTV" "patch 0,5 m")
                                (list "Router 4G" "P10 uplink" "-" "SPD coax" "192.168.10.1" "10 / WAN" "-WANT1/2")
                                (list "UPS (mgmt)" "-" "-" "-" "192.168.10.3" "10 CCTV" "USB la NVR"))))
  (dt:text '(3300 -195350) 3.5 "TABEL PORTURI SI ADRESE IP (propunere)" "C-ETICHETE" 'stanga 0)
  (setq fp (dt:tabel '(3300 -195700) '(22 22 14 18 30 18 24) rows "C-ETICHETE" 2.5))
  (dt:mtext (list 3300 (- (cadr fp) (dt:h 6))) 2.5 148
    (strcat "NOTE RACK SI RETEA\\P"
      "1. Camerele intr-o retea separata (VLAN 10) fara acces la internet; acces la distanta numai prin VPN pe router (operatorul 4G foloseste CGNAT, nu se deschid porturi).\\P"
      "2. Se dezactiveaza P2P / UPnP, se schimba toate parolele implicite, se actualizeaza firmware-ul; sincronizare ora NTP de pe NVR.\\P"
      "3. UPS-ul comanda oprirea controlata a NVR-ului la baterie descarcata (USB / SNMP).\\P"
      "4. Bara PE a rack-ului: legaturi in stea la carcasa, UPS, patch panel ecranat, SPD-uri (scurte, <= 0,5 m).\\P"
      "5. Rezerva: 2 porturi PoE libere, 1U libera, buget PoE " (dt:nr (- buget-poe poe-tot) 0) " W disponibil.")
    "C-ETICHETE")
  (dt:scara-gata m 100)

  ;; ====================================================== C04 detalii 1:10 (origine 20000,-200000)
  (setq m (dt:scara-locala 10))
  ;; ---- DETALIUL 1: camera pe fatada
  (dt:text '(20200 -195350) 3.5 "DETALIUL 1 - MONTAJ CAMERA PE FATADA" "G-TEXT" 'stanga 0)
  (perete-sect 20600 -197700 -195900 300 100)
  (dt:dreptunghi '(21000 -196865) '(21060 -196735) "G-VIZIBIL")
  (dt:pl '((21060 -196780) (21140 -196780) (21140 -196830)) "G-VIZIBIL" nil)
  (dt:dreptunghi-ax '(21230 -196880) (dt:rad -20) 240 80 "G-VIZIBIL")
  (dt:pl '((20200 -196750) (20550 -196750) (21000 -196780)) "C-CABLURI" nil)
  (dt:pl '((20600 -196730) (21000 -196755)) "G-ASCUNS" nil)
  (dt:pl '((20600 -196775) (21000 -196800)) "G-ASCUNS" nil)
  (dt:cota-nivel '(21500 -196800) 2.70)
  (et '(21030 -196735) '(21300 -196300) "Doza jonctiune IP66 130x130x60 mm")
  (et '(21240 -196900) '(21600 -197100) "Camera bullet pe suport, inclinare cf. C02")
  (et '(20800 -196790) '(21300 -196050) "Trecere: tub PVC D25, panta 5 % spre exterior,")
  (dt:text '(21610 -196095) 1.8 "etansat cu mastic (fara apa spre interior)" "G-TEXT" 'stanga-mijloc 0)
  (et '(20300 -196750) '(20300 -196400) "FTP Cat6 -> SPD")
  (et '(20750 -197400) '(20300 -197550) "Zidarie 30 cm (estimat)")
  (et '(20950 -197300) '(21300 -197450) "Termoizolatie 10 cm")
  (dt:text '(20200 -197950) 1.8 "Fixare cu dibluri chimice / suruburi inox M6; bucla de picurare la iesirea cablului." "G-TEXT" 'stanga 0)
  ;; ---- DETALIUL 2: antena pe consola
  (dt:text '(23300 -195350) 3.5 "DETALIUL 2 - ANTENA 4G/LTE PE CONSOLA" "G-TEXT" 'stanga 0)
  (perete-sect 23400 -197900 -195700 300 100)
  (dt:pl '((23800 -196300) (24300 -196300) (23800 -196600)) "G-VIZIBIL" nil)
  (dt:linie '(24250 -196700) '(24250 -195650) "G-VIZIBIL")
  (dt:dreptunghi '(24290 -195950) '(24370 -195650) "G-VIZIBIL")
  (dt:linie '(24250 -195900) '(24290 -195900) "G-VIZIBIL")
  (dt:linie '(24250 -195700) '(24290 -195700) "G-VIZIBIL")
  (dt:pl '((24330 -195950) (24330 -196150) (24200 -196250) (24200 -196750) (23900 -196850) (23400 -196850) (23100 -196850)) "C-COAX" nil)
  (dt:pl '((24250 -196650) (23850 -196650) (23850 -197850)) "C-IMPAMANTARE" nil)
  (dt:dreptunghi '(23020 -196900) '(23120 -196800) "G-VIZIBIL")
  (dt:cota-nivel '(24600 -196300) 6.00)
  (et '(24330 -195800) '(24700 -195600) "Antena 4G/LTE MIMO 2x2 (panou), spre releu")
  (et '(24250 -196000) '(24700 -195950) "Catarg tub otel zincat D40")
  (et '(24050 -196300) '(24700 -196450) "Consola otel zincat 500 mm, 4 ancore M8")
  (et '(24200 -196500) '(24700 -196800) "2 x coax low-loss, bucla de picurare")
  (et '(23850 -197300) '(24300 -197400) "Cu 16 mm2 G/V -> BPE / priza de pamant")
  (et '(23070 -196850) '(22700 -196550) "SPD coax (N) pe bara PE, la intrare")
  ;; ---- DETALIUL 3: schema de impamantare / egalizare
  (dt:text '(25600 -195350) 3.5 "DETALIUL 3 - LEGATURI DE PROTECTIE SI EGALIZARE" "G-TEXT" 'stanga 0)
  (defun cutie (c txt)
    (dt:dreptunghi (dt:xy c -400 -110) (dt:xy c 400 110) "G-VIZIBIL")
    (dt:text c 1.8 txt "G-TEXT" 'centru 0))
  (cutie '(26600 -196400) "BPE - bara principala de egalizare")
  (cutie '(26600 -197150) "Priza de pamant, R <= 4 ohm")
  (dt:linie '(26600 -196510) '(26600 -197040) "C-IMPAMANTARE")
  (dt:text '(26650 -196780) 1.8 "OL-Zn 25x4 / Cu 25" "G-TEXT" 'stanga-mijloc 0)
  (cutie '(25750 -195800) "Bara PE tablou TE")
  (cutie '(26600 -195800) "Bara PE rack CCTV")
  (cutie '(27450 -195800) "Consola antena ANT1")
  (dt:pl '((25750 -195910) (25750 -196400) (26200 -196400)) "C-IMPAMANTARE" nil)
  (dt:linie '(26600 -195910) '(26600 -196290) "C-IMPAMANTARE")
  (dt:pl '((27450 -195910) (27450 -196400) (27000 -196400)) "C-IMPAMANTARE" nil)
  (dt:text '(25800 -196150) 1.8 "PE existent" "G-TEXT" 'stanga-mijloc 0)
  (dt:text '(26650 -196100) 1.8 "MYF 6 mm2" "G-TEXT" 'stanga-mijloc 0)
  (dt:text '(27500 -196150) 1.8 "Cu 16 mm2" "G-TEXT" 'stanga-mijloc 0)
  (dt:text '(26600 -195550) 1.8 "la bara PE rack: carcasa, UPS, patch panel, SPD PoE x6, SPD coax x2" "G-TEXT" 'centru 0)
  ;; ---- DETALIUL 4: panou de avertizare GDPR
  (dt:text '(25600 -197600) 3.5 "DETALIUL 4 - PANOU AVERTIZARE (60 x 40 cm)" "G-TEXT" 'stanga 0)
  (dt:dreptunghi '(25700 -198450) '(26300 -198050) "G-VIZIBIL")
  (dt:dreptunghi '(25740 -198410) '(26260 -198090) "G-VIZIBIL")
  (dt:pl '((25950 -198145) (26040 -198145) (26040 -198105) (25950 -198105)) "G-VIZIBIL" T)
  (dt:pl '((26040 -198135) (26080 -198150) (26080 -198100) (26040 -198115)) "G-VIZIBIL" T)
  (dt:text '(26000 -198195) 1.8 "ZONA SUPRAVEGHEATA VIDEO" "G-TEXT" 'centru 0)
  (dt:text '(25760 -198245) 1.8 "Operator: [proprietar]" "G-TEXT" 'stanga-mijloc 0)
  (dt:text '(25760 -198285) 1.8 "Scop: protectie persoane, bunuri" "G-TEXT" 'stanga-mijloc 0)
  (dt:text '(25760 -198325) 1.8 "Stocare: 30 zile" "G-TEXT" 'stanga-mijloc 0)
  (dt:text '(25760 -198365) 1.8 "Contact GDPR: [tel., e-mail]" "G-TEXT" 'stanga-mijloc 0)
  (dt:text '(26400 -198250) 1.8 "Montaj la h = 1,6-2,0 m, la poarta si la portita, vizibil din strada." "G-TEXT" 'stanga-mijloc 0)
  (dt:scara-gata m 100)
  (dt:mod 'situatie)

  ;; ====================================================== G01 (origine 190000)
  (dt:text '(190000 32000) 5 "PROIECT SISTEM CCTV SI ALIMENTARE - LOCUINTA P" "G-TEXT" 'stanga 0)
  (dt:text '(190000 30000) 3.5 "BORDEROU DE PLANSE" "G-TEXT" 'stanga 0)
  (setq fp (dt:tabel '(190000 29700) '(14 96 12 12)
    (list (list "Nr." "Titlu plansa" "Format" "Scara")
          (list "G01" "Borderou, ipoteze, cantitati, recomandari, control" "A1" "1:100")
          (list "E01" "Plan alimentare si cablare CCTV" "A1" "1:100")
          (list "E02" "Schema monofilara TD-CCTV, bilant, calcul UPS" "A2" "1:100")
          (list "E03" "Schema monofilara TE existent completat" "A2" "1:100")
          (list "C01" "Plan CCTV: campuri vizuale, DORI, mascare GDPR" "A1" "1:100")
          (list "C02" "Sectiuni prin campul vizual al camerelor" "A1" "1:50")
          (list "C03" "Rack 12U, schema bloc, porturi si adrese IP" "A2" "1:10")
          (list "C04" "Detalii de montaj" "A1" "1:10"))
    "G-TEXT" 2.5))
  (dt:mtext (list 190000 (- (cadr fp) (dt:h 8))) 2.5 134
    (strcat "IPOTEZE DE PROIECTARE (ESTIMATE - DE CONFIRMAT)\\P"
      "1. Dimensiunile casei si ale curtilor sunt estimate din schita (lot cca. 20,8 x 19,4 m, casa 14,4 x 6,4 m); nu s-au primit cote.\\P"
      "2. Tabloul existent TE se considera pe peretele din stanga; rack-ul langa el, intr-o camera tehnica / debara.\\P"
      "3. Pereti exteriori: zidarie 30 cm + termoizolatie 10 cm; inaltime streasina cca. 3 m; camere la 2,5-2,7 m; antena la cca. 6 m.\\P"
      "4. Puterile echipamentelor si caracteristicile camerelor sunt valori uzuale de catalog; dupa alegerea modelelor se refac calculele (E02, C01, C02).\\P"
      "5. Circuitele existente C1-C6 din TE sunt presupuse; se inlocuiesc dupa releveu.\\P"
      "6. Retentie inregistrari " (itoa zile) " zile, inregistrare continua 24 h; necesar " (dt:nr tb 1) " TB din " (dt:nr hdd-tb 0) " TB.")
    "G-TEXT")
  (setq rows (list (list "Nr." "Denumire" "UM" "Cant.")
    (list "1" "Camera IP bullet 4 MP, 2,8 mm, IR 30 m, IP67, PoE" "buc" "1")
    (list "2" "Camera IP dome 4 MP, 2,8 mm, IK10, PoE" "buc" "1")
    (list "3" "Camera IP bullet 4 MP, 6 mm, IR 40 m, IP67, PoE" "buc" "2")
    (list "4" "Camera IP bullet 8 MP, 8 mm, IR 50 m, IP67, PoE" "buc" "1")
    (list "5" "Camera IP bullet 8 MP varifocala 2,8-12 mm motorizata, PoE" "buc" "1")
    (list "6" "Doza de jonctiune IP66 pentru camera" "buc" (itoa nr-cam))
    (list "7" "NVR 8 canale H.265+, 2 sloturi HDD" "buc" "1")
    (list "8" "HDD supraveghere 6 TB" "buc" "2")
    (list "9" "Switch PoE+ 8 porturi, 65 W, 2 uplink, administrabil" "buc" "1")
    (list "10" "Router 4G/LTE cu VPN, 2 x SMA" "buc" "1")
    (list "11" "Antena 4G/LTE MIMO 2x2 + consola + catarg D40" "set" "1")
    (list "12" "Rack de perete 12U 600x450 cu ventilator si bara PE" "buc" "1")
    (list "13" "UPS 1000 VA / 600 W rackabil 2U, USB/SNMP" "buc" "1")
    (list "14" "PDU 8 prize Schuko 1U" "buc" "1")
    (list "15" "Patch panel 12 x RJ45 Cat6 STP + patch-corduri" "set" "1")
    (list "16" "SPD date / PoE Cat6 (SR EN 61643-21)" "buc" (itoa nr-cam))
    (list "17" "SPD coaxial conector N" "buc" "2")
    (list "18" "Cutie TD-CCTV + 2 x RCBO C10 30 mA tip A" "set" "1")
    (list "19" "MCB C16 1P+N 6 kA (TE, circuit C7)" "buc" "1")
    (list "20" "SPD tip 2 1P+N + MCB C25 (TE, daca lipseste)" "set" "1")
    (list "21" "Priza dubla 16 A cu contact de protectie" "buc" "1")
    (list "22" "Cablu CYY-F 3x2,5 mm2" "m" (dt:nr L7 1))
    (list "23" "Conductor MYF 6 mm2 G/V" "m" (dt:nr Lpe 1))
    (list "24" "Conductor Cu 16 mm2 G/V + cleme" "m" (dt:nr Lmas 1))
    (list "25" "Cablu FTP Cat6 exterior (UV)" "m" (dt:nr tot-ftp 1))
    (list "26" "Cablu coaxial 50 ohm low-loss + 4 conectori" "m" (dt:nr (* 2 Lcoax) 1))
    (list "27" "Tub de protectie PVC D20-25 + accesorii" "m" (dt:nr (+ L7 Lpe tot-ftp Lcoax) 1))
    (list "28" "Panou avertizare GDPR 60 x 40 cm" "buc" "2")
    (list "29" "Monitor 22 inch HDMI" "buc" "1")))
  (dt:text '(206000 30000) 3.5 "LISTA DE CANTITATI (ESTIMATIVA)" "G-TEXT" 'stanga 0)
  (dt:tabel '(206000 29700) '(10 100 12 14) rows "G-TEXT" 2.5)
  (dt:mtext '(221500 30000) 2.5 126
    (strcat "RECOMANDARI\\P"
      "1. Masurati casa si curtea si refaceti planul cu cotele reale; pozitiile camerelor se stabilesc pe teren cu imagine live.\\P"
      "2. CAM06 (poarta) cu obiectiv varifocal: singura camera care identifica persoanele la intrare (>= 250 px/m).\\P"
      "3. Inregistrare H.265+ si, eventual, la miscare pe camerele din spate - reduce stocarea cu 40-60 %.\\P"
      "4. Mascare de confidentialitate pe toate zonele din afara proprietatii (C01) si panouri de avertizare la intrari.\\P"
      "5. Retea CCTV separata (VLAN), fara P2P / UPnP, parole unice, firmware actualizat, acces de la distanta numai prin VPN.\\P"
      "6. Verificati semnalul 4G in punctul antenei (RSRP > -100 dBm, SINR > 5 dB) inainte de montaj; orientati antena spre releu.\\P"
      "7. UPS cu oprire controlata a NVR-ului; testati autonomia anual si inlocuiti bateriile la 3-4 ani.\\P"
      "8. Iluminat exterior cu senzor la poarta si la intrari - imbunatateste identificarea pe timp de noapte.\\P"
      "9. Daca exista paratrasnet, antena se monteaza in zona protejata; altfel se analizeaza riscul (SR EN 62305-2).\\P"
      "10. Proiectul se verifica si se semneaza de un proiectant atestat ANRE; executia de un electrician autorizat.")
    "G-TEXT")
  (dt:mtext '(236000 30000) 2.5 126
    (strcat "PROGRAM DE CONTROL AL CALITATII (faze determinante)\\P"
      "1. Trasarea pozitiilor camerelor, antenei si rack-ului - beneficiar + executant.\\P"
      "2. Pozarea tuburilor si trecerile prin pereti, inainte de inchidere - verificare vizuala.\\P"
      "3. Priza de pamant / BPE: masurarea rezistentei de dispersie (R <= 4 ohm), buletin PRAM.\\P"
      "4. Continuitatea conductoarelor PE si de egalizare (consola antena, rack, TE).\\P\\P"
      "PROBE LA PUNEREA IN FUNCTIUNE\\P"
      "- rezistenta de izolatie circuit C7 >= 1 MOhm (500 V c.c.);\\P"
      "- testarea RCBO: declansare la <= 30 mA, timp <= 300 ms;\\P"
      "- certificarea legaturilor Cat6 (permanent link, SR EN 50173-1), raport tiparit;\\P"
      "- consumul PoE pe porturi fata de bugetul switch-ului;\\P"
      "- imaginea fiecarei camere zi / noapte, distantele DORI cu tinta reala, zonele de mascare;\\P"
      "- autonomia UPS (minimum " (dt:nr t-aut 1) " h) si oprirea controlata a NVR-ului;\\P"
      "- semnal 4G, conexiunea VPN si accesul de la distanta;\\P"
      "- predarea parolelor si a documentatiei catre beneficiar (proces-verbal).")
    "G-TEXT")

  ;; ====================================================== PLANSE
  (dt:plansa "G01 BORDEROU SI NOTE" "A1" 100 '(188000 -18000) '(250000 33500) (cartus "BORDEROU, IPOTEZE, CANTITATI, RECOMANDARI" "G01"))
  (dt:plansa "E01 PLAN ALIMENTARE CCTV" "A1" 100 '(-3000 -5000) '(41000 31500) (cartus "PLAN ALIMENTARE SI CABLARE CCTV" "E01"))
  (dt:plansa "E02 SCHEMA TD-CCTV SI CALCULE" "A2" 100 '(59000 0) '(86500 32000) (cartus "SCHEMA TD-CCTV, BILANT, CALCUL UPS" "E02"))
  (dt:plansa "E03 SCHEMA TE COMPLETAT" "A2" 100 '(149000 -1000) '(176000 32000) (cartus "SCHEMA MONOFILARA TE EXISTENT COMPLETAT" "E03"))
  (dt:plansa "C01 PLAN CCTV SI GDPR" "A1" 100 (list (- ox 3000) -5000) (list (+ ox 46000) 32000) (cartus "PLAN CCTV: CAMPURI VIZUALE, DORI, MASCARE GDPR" "C01"))
  (dt:plansa "C02 SECTIUNI CAMERE" "A1" 50 '(-500 -98900) '(39500 -73200) (cartus "SECTIUNI PRIN CAMPUL VIZUAL AL CAMERELOR" "C02"))
  (dt:plansa "C03 RACK SI RETEA" "A2" 10 '(0 -197950) '(5000 -195200) (cartus "RACK 12U, SCHEMA BLOC, PORTURI SI ADRESE IP" "C03"))
  (dt:plansa "C04 DETALII MONTAJ" "A1" 10 '(19920 -198800) '(27920 -195200) (cartus "DETALII DE MONTAJ" "C04"))
  (dt:log (strcat "bilant: PoE=" (dt:nr-pct poe-tot 1) " W, Pups=" (dt:nr-pct p-ups 1) " W, Smin=" (dt:nr-pct s-min 0)
                  " VA, autonomie=" (dt:nr-pct aut 2) " h, stocare=" (dt:nr-pct tb 2) " TB, C7: P=" (dt:nr-pct (+ p-c1 p-c2) 0)
                  " W, dU=" (dt:nr-pct (nth 3 rez7) 3) "%, " (nth 5 rez7) ", coax " (dt:nr-pct pierd 2) " dB, mascare " (dt:nr-pct masc 0) " mp")))
