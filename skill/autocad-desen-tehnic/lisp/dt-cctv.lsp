;;; ===========================================================================
;;; dt-cctv.lsp - sisteme de supraveghere video (CCTV / IP)
;;; Camere cu camp vizual si zone DORI (SR EN 62676-4), trasee de cablu cu
;;; verificarea legaturii permanente <= 90 m (SR EN 50173 / ISO/IEC 11801),
;;; buget PoE, calcul stocare, schema bloc, legenda, tabel echipamente.
;;; Necesita dt-lib.lsp.
;;; ===========================================================================

(setq dtc:*straturi* '(
  ("C-CAMERE"        1  "Continuous"     mediu   T)
  ("C-FOV"           1  "ACAD_ISO02W100" subtire T)
  ("C-DORI-D"        3  "Continuous"     subtire T)
  ("C-DORI-O"        2  "Continuous"     subtire T)
  ("C-DORI-R"        30 "Continuous"     subtire T)
  ("C-DORI-I"        1  "Continuous"     subtire T)
  ("C-ECHIPAMENTE"   6  "Continuous"     mediu   T)
  ("C-CABLURI"       4  "Continuous"     subtire T)
  ("C-COAX"          5  "Continuous"     subtire T)
  ("C-ANTENE"        5  "Continuous"     mediu   T)
  ("C-IMPAMANTARE"   3  "ACAD_ISO05W100" mediu   T)
  ("C-MASCARE"       1  "Continuous"     subtire T)
  ("C-PANOURI"       1  "Continuous"     mediu   T)
  ("C-SECTIUNI"      7  "Continuous"     mediu   T)
  ("C-RACK"          7  "Continuous"     gros    T)
  ("C-RACK-ECHIP"    7  "Continuous"     mediu   T)
  ("C-ETICHETE"      7  "Continuous"     subtire T)
  ("C-LEGENDA"       7  "Continuous"     mediu   T)
  ("C-SCHEMA"        7  "Continuous"     mediu   T)
  ("C-TABEL"         7  "Continuous"     subtire T)))

;; SR EN 62676-4: densitate de pixeli pe orizontala [px/m]
(setq dtc:*dori* '(("D" 25.0  "C-DORI-D" "Detectie")
                   ("O" 62.5  "C-DORI-O" "Observare")
                   ("R" 125.0 "C-DORI-R" "Recunoastere")
                   ("I" 250.0 "C-DORI-I" "Identificare")))

(setq dtc:*descrieri* '(("C-CAM-BULLET" . "Camera IP tip bullet (sageata = directia de vizare)")
                        ("C-CAM-DOME"   . "Camera IP tip dome")
                        ("C-CAM-PTZ"    . "Camera IP PTZ (rotire / zoom)")
                        ("C-ANTENA"     . "Antena exterioara (simbol SR EN 60617)")
                        ("C-PANOU"      . "Panou de avertizare zona supravegheata video (GDPR)")))

(defun dtc:blocuri (/ b)
  (if (setq b (dt:bloc-nou "C-CAM-BULLET"))
    (progn (dt:pl-in b '((-3 -1.2) (2 -1.2) (2 1.2) (-3 1.2)) "0" T)
           (dt:pl-in b '((2 -0.8) (3.2 -1.4) (3.2 1.4) (2 0.8)) "0" T)
           (dt:linie-in b '(-3 0) '(-4 0) "0")))
  (if (setq b (dt:bloc-nou "C-CAM-DOME"))
    (progn (dt:cerc-in b '(0 0) 2.0 "0") (dt:cerc-in b '(0 0) 1.0 "0")
           (dt:linie-in b '(1.0 0) '(3.0 0) "0")))
  ;; antena, simbol general SR EN 60617: catarg cu "Y" in varf (origine = baza)
  (if (setq b (dt:bloc-nou "C-ANTENA"))
    (progn (dt:linie-in b '(0 0) '(0 5) "0")
           (dt:linie-in b '(0 3) '(-1.8 5.5) "0")
           (dt:linie-in b '(0 3) '(1.8 5.5) "0")
           (dt:linie-in b '(-1.2 0) '(1.2 0) "0")))
  (if (setq b (dt:bloc-nou "C-PANOU"))
    (progn (dt:pl-in b '((-2.2 -1.6) (2.2 -1.6) (2.2 1.6) (-2.2 1.6)) "0" T)
           (dt:pl-in b '((-1.4 -0.5) (0.4 -0.5) (0.4 0.5) (-1.4 0.5)) "0" T)
           (dt:pl-in b '((0.4 -0.3) (1.3 -0.7) (1.3 0.7) (0.4 0.3)) "0" T)))
  (if (setq b (dt:bloc-nou "C-CAM-PTZ"))
    (progn (dt:cerc-in b '(0 0) 2.0 "0") (dt:plin-in b '(-1 -1) '(1 0) '(-1 1) "0")
           (dt:arc-in b '(0 0) 2.8 30 150 "0") (dt:arc-in b '(0 0) 2.8 210 330 "0")))
  T)

(defun dtc:setup ()
  (dt:straturi dtc:*straturi*)
  (dtc:blocuri)
  (setq dtc:*camere* nil dtc:*cabluri* nil dtc:*folosite* nil dtc:*echip* nil)
  (dt:log "modul CCTV pregatit"))

;; distanta [m] la care camera atinge densitatea ppm (px/m)
(defun dtc:dist-dori (rez hfov ppm)
  (/ (float rez) (* 2.0 ppm (/ (sin (/ (dt:rad hfov) 2.0)) (cos (/ (dt:rad hfov) 2.0))))))

(defun dtc:spec (spec k / v) (setq v (cdr (assoc k spec))) v)

;;; camera: nume "CAM01"; p in mm; dir = directia de vizare in grade;
;;; tip "bullet" | "dome" | "ptz"; spec = (("rez" . 2560) ("hfov" . 103) ("dist" . 15)
;;;   ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4 MP, 2,8 mm") ("h" . 2.8))
(defun dtc:camera (nume p dir tip spec / blk rez hfov dist a1 a2 R ds res lbl q)
  (setq blk (cdr (assoc tip '(("bullet" . "C-CAM-BULLET") ("dome" . "C-CAM-DOME") ("ptz" . "C-CAM-PTZ")))))
  (dt:insereaza blk p dir "C-CAMERE")
  (if (not (member blk dtc:*folosite*)) (setq dtc:*folosite* (append dtc:*folosite* (list blk))))
  (setq rez (dtc:spec spec "rez") hfov (dtc:spec spec "hfov") dist (dtc:spec spec "dist"))
  (setq a1 (- dir (/ hfov 2.0)) a2 (+ dir (/ hfov 2.0)) R (* 1000.0 dist))
  ;; camp vizual pana la distanta utila
  (dt:linie p (dt:+ p (dt:* (dt:u (dt:rad a1)) R)) "C-FOV")
  (dt:linie p (dt:+ p (dt:* (dt:u (dt:rad a2)) R)) "C-FOV")
  (dt:arc p R a1 a2 "C-FOV")
  ;; zone DORI
  (setq res nil)
  (foreach d dtc:*dori*
    (setq ds (dtc:dist-dori rez hfov (cadr d)) res (append res (list (cons (car d) ds))))
    (if (< (* ds 1000.0) R)
      (progn
        (dt:arc p (* ds 1000.0) a1 a2 (caddr d))
        (setq q (dt:+ p (dt:* (dt:u (dt:rad a2)) (* ds 1000.0))))
        (dt:text (dt:+ q (dt:* (dt:u (dt:rad (+ a2 90))) (dt:h 1.2))) 1.8
                 (strcat (car d) " " (dt:nr ds 1) " m") "C-ETICHETE" 'centru 0))))
  ;; eticheta camerei (in spate)
  (setq q (dt:+ p (dt:* (dt:u (dt:rad (+ dir 180))) (dt:h 7))))
  (dt:text q 2.5 nume "C-ETICHETE" 'centru 0)
  (if (dtc:spec spec "h")
    (dt:text (dt:xy q 0 (dt:h -3.5)) 1.8 (strcat "h=" (dt:nr (dtc:spec spec "h") 2) " m") "C-ETICHETE" 'centru 0))
  (setq dtc:*camere* (append dtc:*camere* (list (list nume tip spec res p dir))))
  res)

;;; antena: simbol + eticheta; tip ex. "4G/LTE MIMO 2x2"; h = inaltimea de montaj [m]
(defun dtc:antena (nume p tip h-montaj / q)
  (dt:insereaza "C-ANTENA" p 0 "C-ANTENE")
  (if (not (member "C-ANTENA" dtc:*folosite*)) (setq dtc:*folosite* (append dtc:*folosite* (list "C-ANTENA"))))
  (setq q (dt:xy p 0 (dt:h 8)))
  (dt:text q 2.5 nume "C-ETICHETE" 'jos-centru 0)
  (dt:text (dt:xy q 0 (dt:h -3)) 1.8 (strcat tip (if h-montaj (strcat ", h=" (dt:nr h-montaj 1) " m") "")) "C-ETICHETE" 'jos-centru 0)
  p)

;; cablu coaxial: lungime [m] = traseu x 1,1 + 3 m; atenuare = L x a [dB/m]
(defun dtc:coax (pts eticheta / L)
  (dt:pl pts "C-COAX" nil)
  (setq L (+ (* 1.1 (/ (dt:lungime pts) 1000.0)) 3.0))
  (dt:text (dt:+ (dt:mij (nth 0 pts) (nth 1 pts)) (list 0 (dt:h 1.2))) 1.8 eticheta "C-ETICHETE" 'jos-centru 0)
  L)

;;; echipament in plan (NVR, switch PoE, UPS, rack): dreptunghi etichetat
(defun dtc:echipament (nume p tip / w h)
  (setq w (dt:h 14) h (dt:h 6))
  (dt:dreptunghi (dt:xy p (/ w -2) (/ h -2)) (dt:xy p (/ w 2) (/ h 2)) "C-ECHIPAMENTE")
  (dt:text (dt:xy p 0 (dt:h 0.9)) 1.8 tip "C-ECHIPAMENTE" 'centru 0)
  (dt:text (dt:xy p 0 (dt:h -1.6)) 1.8 nume "C-ECHIPAMENTE" 'centru 0)
  (setq dtc:*echip* (append dtc:*echip* (list (list nume tip p)))))

;;; cablu camera -> switch (UTP Cat6 / FTP Cat6); se cumuleaza pe camera
(defun dtc:cablu (pts cam / L k m a i best)
  (dt:pl pts "C-CABLURI" nil)
  (setq L (dt:lungime pts))
  (if (setq k (assoc cam dtc:*cabluri*))
    (setq dtc:*cabluri* (subst (cons cam (+ (cdr k) L)) k dtc:*cabluri*))
    (setq dtc:*cabluri* (append dtc:*cabluri* (list (cons cam L)))))
  ;; eticheta pe segmentul cel mai lung (nu langa echipament, unde se aglomereaza)
  (setq i 0 best 0)
  (repeat (1- (length pts))
    (if (> (distance (nth i pts) (nth (1+ i) pts)) (distance (nth best pts) (nth (1+ best) pts))) (setq best i))
    (setq i (1+ i)))
  (setq m (dt:mij (nth best pts) (nth (1+ best) pts)) a (angle (nth best pts) (nth (1+ best) pts)))
  (if (and (> a (/ pi 2)) (<= a (* 1.5 pi))) (setq a (- a pi)))
  (dt:text (dt:+ m (dt:* (dt:n a) (dt:h 1.2))) 1.8 cam "C-ETICHETE" 'jos-centru (dt:grd a))
  L)

;; lungime cablu [m] = traseu x 1,1 + 3 m (coborari, rack, bucle)
(defun dtc:lung-cablu (cam / k)
  (setq k (cdr (assoc cam dtc:*cabluri*)))
  (if k (+ (* 1.1 (/ k 1000.0)) 3.0) nil))

;;; ------------------------------------------------------ tabel + bilant
;; buget-poe [W] al switch-ului; zile = retentie; ore = ore inregistrare / zi
(defun dtc:tabel (p buget-poe zile ore / rows poe mbps L verif tot-poe tot-mbps tb y d)
  (setq rows (list (list "Camera" "Tip" "Model" "Rez. [px]" "HFOV" "D [m]" "O [m]" "R [m]" "I [m]"
                         "PoE [W]" "Mbps" "Cablu [m]" "Verificare"))
        tot-poe 0.0 tot-mbps 0.0)
  (foreach c dtc:*camere*
    (setq d (nth 3 c) poe (dtc:spec (nth 2 c) "poe") mbps (dtc:spec (nth 2 c) "mbps") L (dtc:lung-cablu (car c)))
    (setq tot-poe (+ tot-poe poe) tot-mbps (+ tot-mbps mbps) verif "OK")
    (if (not L) (setq verif "fara cablu"))
    (if (and L (> L 90.0)) (progn (setq verif "L>90m") (dt:avertizare (strcat (car c) ": cablu " (dt:nr L 0) " m > 90 m (legatura permanenta)"))))
    (setq rows (append rows (list (list (car c) (nth 1 c) (dtc:spec (nth 2 c) "model")
                                        (itoa (dtc:spec (nth 2 c) "rez")) (strcat (dt:nr (dtc:spec (nth 2 c) "hfov") 0) " grd")
                                        (dt:nr (cdr (assoc "D" d)) 1) (dt:nr (cdr (assoc "O" d)) 1)
                                        (dt:nr (cdr (assoc "R" d)) 1) (dt:nr (cdr (assoc "I" d)) 1)
                                        (dt:nr poe 1) (dt:nr mbps 1) (if L (dt:nr L 0) "-") verif)))))
  (setq tb (/ (* tot-mbps 3600.0 ore zile) 8.0 1.0e6))
  (if (> tot-poe buget-poe)
    (dt:avertizare (strcat "consum PoE " (dt:nr tot-poe 1) " W > buget switch " (dt:nr buget-poe 0) " W")))
  (setq rows (append rows (list (list "TOTAL" "" "" "" "" "" "" "" "" (dt:nr tot-poe 1) (dt:nr tot-mbps 1) "" ""))))
  (dt:text (dt:xy p 0 (dt:h 3)) 3.5 "TABEL CAMERE SI BILANT" "C-ETICHETE" 'stanga 0)
  (setq y (cadr (dt:tabel p '(16 12 26 16 14 12 12 12 12 14 12 16 20) rows "C-TABEL" 1.8)))
  (dt:mtext (list (car p) (- y (dt:h 4))) 2.5 194
    (strcat "DORI conform SR EN 62676-4: D = 25 px/m, O = 62,5 px/m, R = 125 px/m, I = 250 px/m;  "
            "d = Rez / (2 x px/m x tg(HFOV/2)).\\P"
            "PoE: consum total " (dt:nr tot-poe 1) " W / buget switch " (dt:nr buget-poe 0) " W"
            (if (> tot-poe buget-poe) "  -> DEPASIT" (strcat "  -> rezerva " (dt:nr (* 100.0 (- 1.0 (/ tot-poe buget-poe))) 0) "%")) ".\\P"
            "Stocare: " (dt:nr tot-mbps 1) " Mbps x " (itoa ore) " h/zi x " (itoa zile) " zile = " (dt:nr tb 2)
            " TB (fara redundanta; se recomanda HDD de supraveghere >= " (dt:nr (* tb 1.2) 1) " TB).\\P"
            "Cabluri: lungime = traseu x 1,1 + 3 m; legatura permanenta max. 90 m (canal max. 100 m), SR EN 50173-1.")
    "C-ETICHETE")
  (dt:log (strcat "CCTV: " (itoa (length dtc:*camere*)) " camere, PoE " (dt:nr-pct tot-poe 1) " W, stocare " (dt:nr-pct tb 2) " TB"))
  (list tot-poe tot-mbps tb))

;;; ------------------------------------------------------------ schema bloc
;; p = colt stanga-sus; nume-switch, nume-nvr: denumiri; buget-poe [W]
(defun dtc:schema-bloc (p nume-switch nume-nvr / H y cams sx sy nx ny i L cy box)
  (setq H dt:h cams dtc:*camere*)
  ;; atentie: AutoLISP nu face diferenta intre h si H -> parametri bw / bh
  (defun box (c bw bh t1 t2)
    (dt:dreptunghi (dt:xy c (/ (H bw) -2) (/ (H bh) -2)) (dt:xy c (/ (H bw) 2) (/ (H bh) 2)) "C-SCHEMA")
    (dt:text (dt:xy c 0 (H 1.0)) 2.5 t1 "C-SCHEMA" 'centru 0)
    (if t2 (dt:text (dt:xy c 0 (H -2.0)) 1.8 t2 "C-SCHEMA" 'centru 0)))
  (dt:text p 3.5 "SCHEMA BLOC SISTEM CCTV" "C-ETICHETE" 'stanga 0)
  (setq sx (+ (car p) (H 95)) sy (- (cadr p) (H (+ 12 (* 6.0 (length cams))))))
  (setq i 0)
  (foreach c cams
    (setq cy (- (cadr p) (H (+ 12 (* 12.0 i)))))
    (box (list (+ (car p) (H 15)) cy) 30 9 (car c) (dtc:spec (nth 2 c) "model"))
    (setq L (dtc:lung-cablu (car c)))
    (dt:pl (list (list (+ (car p) (H 30)) cy) (list (+ (car p) (H 60)) cy)
                 (list (+ (car p) (H 60)) sy) (list (- sx (H 15)) sy)) "C-SCHEMA" nil)
    (dt:text (list (+ (car p) (H 31)) (+ cy (H 0.8))) 1.8
             (strcat "UTP Cat6 PoE" (if L (strcat ", " (dt:nr L 0) " m") "")) "C-SCHEMA" 'stanga 0)
    (setq i (1+ i)))
  (box (list sx sy) 30 12 "SWITCH PoE" nume-switch)
  (setq nx (+ sx (H 50)))
  (dt:linie (list (+ sx (H 15)) sy) (list (- nx (H 15)) sy) "C-SCHEMA")
  (dt:text (list (+ sx (H 17)) (+ sy (H 0.8))) 1.8 "UTP Cat6 uplink" "C-SCHEMA" 'stanga 0)
  (box (list nx sy) 30 12 "NVR" nume-nvr)
  (dt:linie (list nx (- sy (H 6))) (list nx (- sy (H 18))) "C-SCHEMA")
  (dt:text (list (+ nx (H 1)) (- sy (H 12))) 1.8 "HDMI" "C-SCHEMA" 'stanga 0)
  (box (list nx (- sy (H 23))) 30 10 "MONITOR" nil)
  (dt:linie (list (+ nx (H 15)) sy) (list (+ nx (H 35)) sy) "C-SCHEMA")
  (dt:text (list (+ nx (H 16)) (+ sy (H 0.8))) 1.8 "LAN / router" "C-SCHEMA" 'stanga 0)
  (box (list (+ nx (H 50)) sy) 30 10 "ROUTER" "acces la distanta")
  (box (list (/ (+ sx nx) 2.0) (- sy (H 23))) 24 10 "UPS" "alimentare rezervata")
  (dt:pl (list (list (/ (+ sx nx) 2.0) (- sy (H 18))) (list (/ (+ sx nx) 2.0) (- sy (H 12)))) "C-SCHEMA" nil)
  (dt:pl (list (list sx (- sy (H 6))) (list sx (- sy (H 12))) (list nx (- sy (H 12)))) "C-SCHEMA" nil)
  T)

;;; ------------------------------------------------------------ legenda
(defun dtc:legenda (p / y)
  (dt:text p 3.5 "LEGENDA CCTV" "C-ETICHETE" 'stanga 0)
  (setq y (- (cadr p) (dt:h 9)))
  (foreach b dtc:*folosite*
    (dt:insereaza b (list (+ (car p) (dt:h 4)) y) 0 "C-LEGENDA")
    (dt:text (list (+ (car p) (dt:h 12)) y) 2.5 (cdr (assoc b dtc:*descrieri*)) "C-ETICHETE" 'stanga-mijloc 0)
    (setq y (- y (dt:h 8))))
  (foreach d (cons (list "FOV" 0 "C-FOV" "Camp vizual pana la distanta utila") dtc:*dori*)
    (dt:linie (list (car p) y) (list (+ (car p) (dt:h 8)) y) (caddr d))
    (dt:text (list (+ (car p) (dt:h 12)) y) 2.5
             (if (= (car d) "FOV") (cadddr d)
               (strcat (car d) " - " (cadddr d) " (" (dt:nr (cadr d) 1) " px/m)"))
             "C-ETICHETE" 'stanga-mijloc 0)
    (setq y (- y (dt:h 7))))
  (dt:linie (list (car p) y) (list (+ (car p) (dt:h 8)) y) "C-CABLURI")
  (dt:text (list (+ (car p) (dt:h 12)) y) 2.5 "Cablu UTP Cat6 (date + PoE)" "C-ETICHETE" 'stanga-mijloc 0)
  y)

;;; ------------------------------------------------ GDPR: zone de mascat
;; partea din campul vizual al fiecarei camere care iese din incinta (lot-pts)
;; se hasureaza ca "zona de mascare a confidentialitatii"; intoarce aria [mp]
(defun dtc:sector-pts (p dir hfov R / n i a l)
  (setq n 24 i 0 l (list p))
  (repeat (1+ n)
    (setq a (dt:rad (+ (- dir (/ hfov 2.0)) (* i (/ (float hfov) n)))))
    (setq l (append l (list (dt:+ p (dt:* (dt:u a) R)))) i (1+ i)))
  l)

(defun dtc:mascare (lot-pts / tot rf rl r ar sp)
  (setq tot 0.0)
  (foreach c dtc:*camere*
    (setq sp (nth 2 c))
    (setq rf (dt:reg-pl (dt:pl (dtc:sector-pts (nth 4 c) (nth 5 c) (dtc:spec sp "hfov") (* 1000.0 (dtc:spec sp "dist"))) "C-MASCARE" T)))
    (setq rl (dt:reg-pl (dt:pl lot-pts "C-MASCARE" T)))
    (setq r (vl-catch-all-apply 'vla-boolean (list rf 2 rl)))
    (setq ar (if (vl-catch-all-error-p r) 0.0 (vl-catch-all-apply 'vla-get-area (list rf))))
    (if (or (vl-catch-all-error-p ar) (< ar 1.0e4))
      (vl-catch-all-apply 'vla-delete (list rf))
      (progn
        (vla-put-layer rf "C-MASCARE")
        (dt:hasureaza (list rf) "ANSI37" "C-MASCARE" 0)
        (setq tot (+ tot (/ ar 1.0e6)))
        (dt:log (strcat (car c) ": zona de mascat " (dt:nr-pct (/ ar 1.0e6) 1) " mp")))))
  tot)

;;; panou de avertizare GDPR
(defun dtc:panou (p grd / )
  (dt:insereaza "C-PANOU" p grd "C-PANOURI")
  (if (not (member "C-PANOU" dtc:*folosite*)) (setq dtc:*folosite* (append dtc:*folosite* (list "C-PANOU"))))
  p)

;;; ------------------------------------------ sectiune verticala prin camp
;; p = punctul de la sol de sub camera (model, mm), sens +1/-1 = spre dreapta/stanga
;; inclinarea se alege automat: marginea superioara a campului atinge capul
;; tintei (ht, m) la distanta utila; intoarce (inclinare vfov zona-moarta)
(defun dtc:vfov (hfov) (dt:grd (* 2.0 (atan (* (/ (sin (/ (dt:rad hfov) 2.0)) (cos (/ (dt:rad hfov) 2.0))) (/ 9.0 16.0))))))

(defun dtc:sectiune (c p sens ht / sp hm dist hfov vf a-up tilt a-lo C1 dl dm idist x2 tgl)
  (setq sp (nth 2 c) hm (dtc:spec sp "h") dist (dtc:spec sp "dist") hfov (dtc:spec sp "hfov")
        vf (dtc:vfov hfov))
  (setq a-up (dt:grd (atan (/ (- hm ht) dist)))
        tilt (+ a-up (/ vf 2.0))
        a-lo (+ tilt (/ vf 2.0)))
  (setq C1 (dt:xy p 0 (* 1000.0 hm)))
  ;; teren si perete
  (setq x2 (* sens 1000.0 (+ dist 1.5)))
  (dt:linie (dt:xy p (* sens -1200) 0) (dt:xy p x2 0) "A-TEREN")
  (dt:linie p (dt:xy p 0 (* 1000.0 (+ hm 0.6))) "A-VEDERE")
  (dt:linie (dt:xy p (* sens -300) 0) (dt:xy p (* sens -300) (* 1000.0 (+ hm 0.6))) "A-VEDERE")
  ;; raze: superioara (pana la distanta utila), axa optica, inferioara (pana la sol)
  (dt:linie C1 (dt:xy p (* sens 1000.0 dist) (* 1000.0 ht)) "C-FOV")
  (setq tgl (/ (sin (dt:rad a-lo)) (cos (dt:rad a-lo))))
  (setq dl (if (>= a-lo 89.9) 0.0 (/ hm tgl)))
  (dt:linie C1 (dt:xy p (* sens 1000.0 dl) 0) "C-FOV")
  (setq dm (if (>= a-lo 89.9) 0.0 (/ (- hm ht) tgl)))
  (dt:linie C1 (dt:+ C1 (dt:* (list (* sens (cos (dt:rad tilt))) (- (sin (dt:rad tilt)))) (* 1000.0 (min dist (/ hm (sin (dt:rad tilt))))))) "A-AXE")
  ;; tinta (persoana) la limita zonei moarte si la distanta utila
  (foreach d (list dm dist)
    (dt:linie (dt:xy p (* sens 1000.0 d) 0) (dt:xy p (* sens 1000.0 d) (* 1000.0 ht)) "C-SECTIUNI")
    (dt:cerc (dt:xy p (* sens 1000.0 d) (* 1000.0 (- ht 0.12))) 120 "C-SECTIUNI"))
  ;; distanta de identificare
  (setq idist (cdr (assoc "I" (nth 3 c))))
  (if (< idist dist)
    (progn (dt:linie (dt:xy p (* sens 1000.0 idist) -150) (dt:xy p (* sens 1000.0 idist) 150) "C-DORI-I")
           (dt:text (dt:xy p (* sens 1000.0 idist) -450) 1.8 (strcat "I " (dt:nr idist 1) " m") "C-ETICHETE" 'centru 0)))
  (dt:insereaza (cdr (assoc (nth 1 c) '(("bullet" . "C-CAM-BULLET") ("dome" . "C-CAM-DOME") ("ptz" . "C-CAM-PTZ"))))
                C1 (if (> sens 0) (- tilt) (+ 180 tilt)) "C-CAMERE")
  ;; cote (m)
  (dt:cota (dt:xy p (* sens -600) 0) (dt:xy p (* sens -600) (* 1000.0 hm)) (* sens (dt:h 4)))
  (if (> dm 0.05) (dt:cota p (dt:xy p (* sens 1000.0 dm) 0) (dt:h -6)))
  (dt:cota p (dt:xy p (* sens 1000.0 dist) 0) (dt:h -12))
  (dt:text (dt:xy p (* sens 1000.0 (/ dist 2.0)) (* 1000.0 (+ hm 1.3))) 2.5 (car c) "C-ETICHETE" 'centru 0)
  (dt:text (dt:xy p (* sens 1000.0 (/ dist 2.0)) (* 1000.0 (+ hm 0.8))) 1.8
           (strcat "h = " (dt:nr hm 2) " m, inclinare " (dt:nr tilt 0) " grd, VFOV " (dt:nr vf 0) " grd, zona moarta (cap " (dt:nr ht 1) " m) = " (dt:nr dm 2) " m")
           "C-ETICHETE" 'centru 0)
  (list tilt vf dm))

;;; ---------------------------------------- vedere frontala rack 19"
;; p = coltul stanga-jos al dulapului; nU = inaltime utila; elemente = ((U-jos nrU "text") ...)
;; dulap de perete 600 mm latime; 1U = 44,45 mm; sina 19" = 482,6 mm
(defun dtc:rack (p nU elemente / W Hu H0 x0 x1 y0 i u yy)
  (setq W 600.0 Hu 44.45 H0 (+ (* nU Hu) 120.0)
        x0 (+ (car p) (/ (- W 482.6) 2.0)) x1 (+ x0 482.6) y0 (+ (cadr p) 60.0))
  (dt:dreptunghi p (dt:xy p W H0) "C-RACK")
  (dt:dreptunghi (list x0 y0) (list x1 (+ y0 (* nU Hu))) "C-RACK-ECHIP")
  ;; sloturi U numerotate
  (setq i 0)
  (repeat nU
    (setq yy (+ y0 (* i Hu)))
    (dt:linie (list (- x0 25) yy) (list x0 yy) "G-COTE")
    (dt:text (list (- x0 30) (+ yy (/ Hu 2.0))) 1.8 (itoa (1+ i)) "G-TEXT" 'dreapta-mijloc 0)
    (setq i (1+ i)))
  (foreach e elemente
    (setq u (car e))
    (dt:dreptunghi (list (+ x0 6) (+ y0 (* (1- u) Hu) 2)) (list (- x1 6) (- (+ y0 (* (+ (1- u) (cadr e)) Hu)) 2)) "C-RACK-ECHIP")
    (dt:text (list (/ (+ x0 x1) 2.0) (+ y0 (* (+ (1- u) (/ (cadr e) 2.0)) Hu))) 1.8 (caddr e) "G-TEXT" 'centru 0))
  (dt:cota p (dt:xy p W 0) (dt:h -8))
  (dt:cota (list x0 (+ (cadr p) H0)) (list x1 (+ (cadr p) H0)) (dt:h 6))
  (dt:cota (dt:xy p W 0) (dt:xy p W H0) (dt:h -8))
  (list W H0))

(princ "\n[DT] dt-cctv incarcat.")
(princ)
