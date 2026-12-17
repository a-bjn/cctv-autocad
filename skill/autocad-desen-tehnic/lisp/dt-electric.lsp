;;; ===========================================================================
;;; dt-electric.lsp - instalatii electrice: simboluri in plan, trasee,
;;; schema monofilara de tablou cu calcul de verificare, legenda, cantitati.
;;; Necesita dt-lib.lsp. Simboluri dupa formele SR EN 60617 (IEC 60617),
;;; notare echipamente dupa SR EN 81346 (-Q intrerupatoare, -F diferentiale,
;;; -W cabluri), verificari dupa I7-2011 si SR HD 60364.
;;; ===========================================================================

(setq dte:*straturi* '(
  ("E-PRIZE"              1  "Continuous"     mediu   T)
  ("E-ILUMINAT"           30 "Continuous"     mediu   T)
  ("E-INTRERUPATOARE"     5  "Continuous"     mediu   T)
  ("E-TABLOURI"           6  "Continuous"     gros    T)
  ("E-DOZE"               8  "Continuous"     subtire T)
  ("E-TRASEE"             1  "Continuous"     subtire T)
  ("E-TRASEE-PARDOSEALA"  1  "ACAD_ISO02W100" subtire T)
  ("E-ETICHETE"           7  "Continuous"     subtire T)
  ("E-LEGENDA"            7  "Continuous"     mediu   T)
  ("E-SCHEMA"             7  "Continuous"     mediu   T)
  ("E-SCHEMA-BARE"        7  "Continuous"     gros    T)
  ("E-SCHEMA-LEGATURI"    7  "ACAD_ISO02W100" subtire T)
  ("E-SCHEMA-TEXT"        7  "Continuous"     subtire T)
  ("E-TABEL"              7  "Continuous"     subtire T)))

(setq dte:*descrieri* '(
  ("E-PRIZA"          . "Priza simpla cu contact de protectie, 16 A")
  ("E-PRIZA-DUBLA"    . "Priza dubla cu contact de protectie, 16 A")
  ("E-PRIZA-3F"       . "Priza trifazata cu contact de protectie")
  ("E-INTRERUPATOR"   . "Intrerupator simplu, 10 A")
  ("E-COMUTATOR"      . "Comutator (intrerupator dublu / serie), 10 A")
  ("E-CAP-SCARA"      . "Comutator cap scara (alternativ), 10 A")
  ("E-CORP"           . "Corp de iluminat (plafon)")
  ("E-APLICA"         . "Aplica (corp de iluminat pe perete)")
  ("E-TABLOU"         . "Tablou electric de distributie")
  ("E-DOZA"           . "Doza de derivatie")))

(setq dte:*straturi-bloc* '(
  ("E-PRIZA" . "E-PRIZE") ("E-PRIZA-DUBLA" . "E-PRIZE") ("E-PRIZA-3F" . "E-PRIZE")
  ("E-INTRERUPATOR" . "E-INTRERUPATOARE") ("E-COMUTATOR" . "E-INTRERUPATOARE")
  ("E-CAP-SCARA" . "E-INTRERUPATOARE") ("E-CORP" . "E-ILUMINAT") ("E-APLICA" . "E-ILUMINAT")
  ("E-TABLOU" . "E-TABLOURI") ("E-DOZA" . "E-DOZE")))

;;; ----------------------------------------------------- definitii simboluri
;;; origine = punctul de pe fata peretelui; axa +Y spre interiorul incaperii
(defun dte:cupa (b cx / )
  (dt:linie-in b (list cx 0) (list cx 1.5) "0")
  (dt:arc-in b (list cx 3.0) 1.5 180 360 "0"))

(defun dte:intr-brat (b c grd / e a)
  (setq a (dt:rad grd) e (dt:+ c (dt:* (dt:u a) 3.5)))
  (dt:linie-in b (dt:+ c (dt:* (dt:u a) 0.8)) e "0")
  (dt:linie-in b e (dt:+ e (dt:* (dt:u (+ a (/ pi 2))) 1.0)) "0"))

(defun dte:blocuri (/ b)
  (if (setq b (dt:bloc-nou "E-PRIZA"))
    (progn (dte:cupa b 0) (dt:linie-in b '(-1.5 3.8) '(1.5 3.8) "0")))
  (if (setq b (dt:bloc-nou "E-PRIZA-DUBLA"))
    (progn (dte:cupa b -1.7) (dte:cupa b 1.7) (dt:linie-in b '(-1.7 0) '(1.7 0) "0")
           (dt:linie-in b '(-3.2 3.8) '(3.2 3.8) "0")))
  (if (setq b (dt:bloc-nou "E-PRIZA-3F"))
    (progn (dte:cupa b 0) (dt:linie-in b '(-1.5 3.8) '(1.5 3.8) "0")
           (foreach y '(0.3 0.75 1.2) (dt:linie-in b (list -0.6 (- y 0.3)) (list 0.6 (+ y 0.3)) "0"))))
  (if (setq b (dt:bloc-nou "E-INTRERUPATOR"))
    (progn (dt:linie-in b '(0 0) '(0 1.2) "0") (dt:cerc-in b '(0 2.0) 0.8 "0")
           (dte:intr-brat b '(0 2.0) 45)))
  (if (setq b (dt:bloc-nou "E-COMUTATOR"))
    (progn (dt:linie-in b '(0 0) '(0 1.2) "0") (dt:cerc-in b '(0 2.0) 0.8 "0")
           (dte:intr-brat b '(0 2.0) 30) (dte:intr-brat b '(0 2.0) 70)))
  (if (setq b (dt:bloc-nou "E-CAP-SCARA"))
    (progn (dt:linie-in b '(0 0) '(0 1.2) "0") (dt:cerc-in b '(0 2.0) 0.8 "0")
           (dte:intr-brat b '(0 2.0) 45) (dte:intr-brat b '(0 2.0) 225)))
  (if (setq b (dt:bloc-nou "E-CORP"))
    (progn (dt:cerc-in b '(0 0) 2.0 "0")
           (dt:linie-in b '(-1.414 -1.414) '(1.414 1.414) "0")
           (dt:linie-in b '(-1.414 1.414) '(1.414 -1.414) "0")))
  (if (setq b (dt:bloc-nou "E-APLICA"))
    (progn (dt:linie-in b '(0 0) '(0 1.5) "0") (dt:cerc-in b '(0 3.5) 2.0 "0")
           (dt:linie-in b '(-1.414 2.086) '(1.414 4.914) "0")
           (dt:linie-in b '(-1.414 4.914) '(1.414 2.086) "0")))
  (if (setq b (dt:bloc-nou "E-TABLOU"))
    (progn (dt:pl-in b '((-4 0) (4 0) (4 3) (-4 3)) "0" T)
           (dt:plin-in b '(-4 0) '(4 0) '(4 3) "0")))
  (if (setq b (dt:bloc-nou "E-DOZA"))
    (dt:cerc-in b '(0 0) 0.8 "0"))
  T)

(defun dte:setup ()
  (dt:straturi dte:*straturi*)
  (dte:blocuri)
  (setq dte:*folosite* nil dte:*trasee* nil dte:*rezultate* nil)
  (dt:log "modul electric pregatit"))

;;; ------------------------------------------------------------ in plan
;; nume: E-PRIZA ... ; p: punct pe fata peretelui ; grd: directia spre incapere
;; (90 = perete jos, incaperea in sus) ; circuit: "C3" sau nil ; eticheta: "IP44" / "h=1,10" / nil
(defun dte:simbol (nume p grd circuit eticheta / o lay q tx)
  (setq lay (cdr (assoc nume dte:*straturi-bloc*)))
  (setq o (dt:insereaza nume p (- grd 90) (if lay lay "E-ETICHETE")))
  (if (not (member nume dte:*folosite*)) (setq dte:*folosite* (append dte:*folosite* (list nume))))
  (setq tx (vl-remove nil (list circuit eticheta)))
  (if tx
    (progn
      (setq q (dt:+ p (dt:* (dt:u (dt:rad grd)) (dt:h 7.5))))
      (dt:text q 1.8 (if (= (length tx) 2) (strcat (car tx) " " (cadr tx)) (car tx)) "E-ETICHETE" 'centru 0)))
  o)

(defun dte:tablou (p grd nume / o)
  (setq o (dte:simbol "E-TABLOU" p grd nil nil))
  (dt:text (dt:+ p (dt:* (dt:u (dt:rad grd)) (dt:h 6.5))) 2.5 nume "E-ETICHETE" 'centru 0)
  o)

;; traseu circuit; tip 'perete (linie plina) sau 'pardoseala (linie intrerupta)
(defun dte:traseu (pts circuit tip / L k i best m a)
  (dt:pl pts (if (= tip 'pardoseala) "E-TRASEE-PARDOSEALA" "E-TRASEE") nil)
  (setq L (dt:lungime pts))
  (if (setq k (assoc circuit dte:*trasee*))
    (setq dte:*trasee* (subst (cons circuit (+ (cdr k) L)) k dte:*trasee*))
    (setq dte:*trasee* (append dte:*trasee* (list (cons circuit L)))))
  ;; eticheta pe segmentul cel mai lung
  (setq i 0 best 0)
  (repeat (1- (length pts))
    (if (> (distance (nth i pts) (nth (1+ i) pts)) (distance (nth best pts) (nth (1+ best) pts))) (setq best i))
    (setq i (1+ i)))
  (setq m (dt:mij (nth best pts) (nth (1+ best) pts)) a (angle (nth best pts) (nth (1+ best) pts)))
  (if (and (> a (/ pi 2)) (<= a (* 1.5 pi))) (setq a (- a pi)))
  (dt:text (dt:+ m (dt:* (dt:n a) (dt:h 1.5))) 1.8 circuit "E-ETICHETE" 'jos-centru (dt:grd a))
  L)

;;; ------------------------------------------------------------ calcul
;; SR HD 60364-5-52, Cu/PVC, 30 grade C, metoda B2 (tub pe/in perete)
(setq dte:*iz-2* '((1.5 . 16.5) (2.5 . 23.0) (4.0 . 30.0) (6.0 . 38.0) (10.0 . 52.0) (16.0 . 69.0) (25.0 . 90.0)))
(setq dte:*iz-3* '((1.5 . 15.0) (2.5 . 20.0) (4.0 . 27.0) (6.0 . 34.0) (10.0 . 46.0) (16.0 . 62.0) (25.0 . 80.0)))
(setq dte:*gamma* 56.0)

(defun dte:iz (s tri / r)
  (setq r (assoc (float s) (if tri dte:*iz-3* dte:*iz-2*)))
  (if r (cdr r) 0.0))

(defun dte:cosfi (tip)
  (cond ((= tip "iluminat") 0.95) ((= tip "trifazat") 0.85) (T 0.9)))

;; circuit: (id denumire tip P[W] L[m sau nil] S[mm2] In[A] curba rcd[mA sau nil] faza nr-conductoare [tip-cablu])
;; tip-cablu optional (implicit "CYY-F"), ex. "NYM-J", "CYABY-F"
;; tip: "iluminat" "priza" "receptor" "trifazat"
(defun dte:calcul (c / id tip P L S In rcd faza tri U cf Ib dU Iz lim err rL)
  (setq id (nth 0 c) tip (nth 2 c) P (float (nth 3 c)) L (nth 4 c) S (float (nth 5 c))
        In (float (nth 6 c)) rcd (nth 8 c) faza (nth 9 c))
  (setq tri (= faza "L1L2L3") U (if tri 400.0 230.0) cf (dte:cosfi tip))
  (if (not L)
    (progn
      (setq rL (cdr (assoc id dte:*trasee*)))
      (setq L (if rL (+ (* 1.1 (/ rL 1000.0)) 2.0) 0.0))))
  (setq L (float L))
  (setq Ib (if tri (/ P (* (sqrt 3.0) U cf)) (/ P (* U cf))))
  (setq dU (if tri
             (/ (* 100.0 (sqrt 3.0) L Ib cf) (* dte:*gamma* S U))
             (/ (* 200.0 L Ib cf) (* dte:*gamma* S U))))
  (setq Iz (dte:iz S tri) lim (if (= tip "iluminat") 3.0 5.0) err nil)
  (if (> Ib In) (setq err (cons "Ib>In" err)))
  (if (> In Iz) (setq err (cons "In>Iz" err)))
  (if (> dU lim) (setq err (cons "dU" err)))
  (if (and (= tip "iluminat") (< S 1.5)) (setq err (cons "S<1,5" err)))
  (if (and (= tip "priza") (< S 2.5)) (setq err (cons "S<2,5" err)))
  (if (and (= tip "priza") (not rcd)) (setq err (cons "fara RCD" err)))
  (if (= L 0.0) (setq err (cons "L?" err)))
  (foreach e err (dt:avertizare (strcat "circuit " id ": " e)))
  (list id L Ib dU Iz (if err (apply 'strcat (mapcar '(lambda (x) (strcat x " ")) (reverse err))) "OK") U cf))

;;; ----------------------------------------------- simboluri schema (verticale)
(defun dte:sim-mcb (x y rcd / H)
  (setq H dt:h)
  (dt:linie (list x y) (list x (- y (H 4))) "E-SCHEMA")
  (dt:linie (list (- x (H 0.8)) (- y (H 3.2))) (list (+ x (H 0.8)) (- y (H 4.8))) "E-SCHEMA")
  (dt:linie (list (- x (H 0.8)) (- y (H 4.8))) (list (+ x (H 0.8)) (- y (H 3.2))) "E-SCHEMA")
  (dt:linie (list x (- y (H 10))) (list (- x (H 3)) (- y (H 4.6))) "E-SCHEMA")
  (dt:linie (list x (- y (H 10))) (list x (- y (H 14))) "E-SCHEMA")
  (if rcd
    (progn
      (setq o (vla-addellipse (dt:ms) (dt:pt (list x (- y (H 12)))) (dt:pt (list (H 2.2) 0)) 0.4))
      (vla-put-layer o "E-SCHEMA")
      (dt:linie (list (- x (H 2.2)) (- y (H 12))) (list (- x (H 1.6)) (- y (H 7.4))) "E-SCHEMA-LEGATURI")))
  (- y (H 14)))

;;; ----------------------------------------------------- schema monofilara
;; tablou: (("nume" . "TE") ("cablu" . "CYY-F 3x10") ("L" . 15) ("In" . 40)
;;          ("rcd" . nil/300) ("ks" . 0.7))
(defun dte:schema-tablou (p tablou circuite / H n LW sp yb xb0 xb1 xin y i x r rez rows yt y2 cols xs ys
                          Ptot ks Pa Ic rnd row-h lbl val txt)
  (setq H dt:h n (length circuite) LW 32.0 sp 18.0)
  (setq yb (- (cadr p) (H 42)) xb0 (+ (car p) (H LW)) xb1 (+ (car p) (H (+ LW (* sp n)))))
  ;; ---- alimentare si protectie generala
  (setq xin (/ (+ xb0 xb1) 2.0))
  (dt:text (list xin (cadr p)) 2.5
           (strcat "Alimentare: " (cdr (assoc "cablu" tablou)) ", L = " (dt:nr (cdr (assoc "L" tablou)) 0) " m")
           "E-SCHEMA-TEXT" 'jos-centru 0)
  (dt:linie (list xin (- (cadr p) (H 2))) (list xin (- (cadr p) (H 10))) "E-SCHEMA")
  (setq y (dte:sim-mcb xin (- (cadr p) (H 10)) (cdr (assoc "rcd" tablou))))
  (dt:text (list (+ xin (H 3)) (- (cadr p) (H 14))) 2.5 "-Q0" "E-SCHEMA-TEXT" 'stanga 0)
  (dt:text (list (+ xin (H 3)) (- (cadr p) (H 18))) 2.5
           (strcat (itoa (fix (cdr (assoc "In" tablou)))) " A"
                   (if (cdr (assoc "rcd" tablou)) (strcat ", " (itoa (cdr (assoc "rcd" tablou))) " mA") ""))
           "E-SCHEMA-TEXT" 'stanga 0)
  (dt:linie (list xin y) (list xin yb) "E-SCHEMA")
  ;; ---- bara
  (dt:linie (list xb0 yb) (list xb1 yb) "E-SCHEMA-BARE")
  (dt:text (list (car p) (+ yb (H 2))) 5 (cdr (assoc "nume" tablou)) "E-SCHEMA-TEXT" 'stanga 0)
  ;; ---- descarcator la supratensiuni (SPD) pe bara, daca e cerut: ("spd" . "text")
  (if (cdr (assoc "spd" tablou))
    (progn
      (setq xs (+ xb1 (H 12)))
      (dt:linie (list xb1 yb) (list (+ xs (H 3)) yb) "E-SCHEMA-BARE")
      (dt:linie (list xs yb) (list xs (- yb (H 4))) "E-SCHEMA")
      (setq ys (dte:sim-mcb xs (- yb (H 4)) nil))
      (dt:text (list (+ xs (H 1.5)) (- yb (H 6.5))) 1.8 "-Q-SPD" "E-SCHEMA-TEXT" 'stanga 0)
      (dt:text (list (+ xs (H 1.5)) (- yb (H 9))) 1.8 "C25" "E-SCHEMA-TEXT" 'stanga 0)
      (dt:linie (list xs ys) (list xs (- ys (H 1))) "E-SCHEMA")
      (dt:dreptunghi (list (- xs (H 2)) (- ys (H 1))) (list (+ xs (H 2)) (- ys (H 9))) "E-SCHEMA")
      (dt:pl (list (list (- xs (H 2.6)) (- ys (H 7.6))) (list (- xs (H 1.4)) (- ys (H 7.6)))
                   (list (+ xs (H 1.4)) (- ys (H 2.4))) (list (+ xs (H 2.6)) (- ys (H 2.4)))) "E-SCHEMA" nil)
      (dt:linie (list xs (- ys (H 9))) (list xs (- ys (H 13))) "E-SCHEMA")
      (foreach k '((2.0 0) (1.3 0.8) (0.6 1.6))
        (dt:linie (list (- xs (H (car k))) (- ys (H (+ 13 (cadr k))))) (list (+ xs (H (car k))) (- ys (H (+ 13 (cadr k))))) "E-SCHEMA"))
      (dt:text (list (+ xs (H 3)) (- ys (H 4))) 1.8 "-F-SPD" "E-SCHEMA-TEXT" 'stanga 0)
      (dt:text (list (+ xs (H 3)) (- ys (H 6.5))) 1.8 (cdr (assoc "spd" tablou)) "E-SCHEMA-TEXT" 'stanga 0)
      (dt:text (list (+ xs (H 3)) (- ys (H 15))) 1.8 "PE / BPE" "E-SCHEMA-TEXT" 'stanga 0)))
  ;; ---- plecari
  (setq rez nil i 0)
  (foreach c circuite
    (setq r (dte:calcul c) rez (append rez (list r)))
    (setq x (+ xb0 (H (* sp (+ i 0.5)))))
    (dt:linie (list x yb) (list x (- yb (H 4))) "E-SCHEMA")
    (setq y (dte:sim-mcb x (- yb (H 4)) (nth 8 c)))
    (dt:text (list (+ x (H 1.5)) (- yb (H 6.5))) 1.8 (strcat "-Q" (itoa (1+ i))) "E-SCHEMA-TEXT" 'stanga 0)
    (dt:text (list (+ x (H 1.5)) (- yb (H 9))) 1.8 (strcat (nth 7 c) (itoa (fix (nth 6 c)))) "E-SCHEMA-TEXT" 'stanga 0)
    (dt:linie (list x y) (list x (- yb (H 30))) "E-SCHEMA")
    (setq i (1+ i)))
  ;; ---- tabel sub plecari
  (setq yt (- yb (H 30)))
  (setq rows (list
    ;; eticheta        inaltime rotit functie-valoare
    (list "Circuit"      7  nil '(lambda (c r) (car c)))
    (list "Destinatie"   40 T   '(lambda (c r) (nth 1 c)))
    (list "Faza"         7  nil '(lambda (c r) (nth 9 c)))
    (list "Pi [kW]"      7  nil '(lambda (c r) (dt:nr (/ (nth 3 c) 1000.0) 2)))
    (list "Ib [A]"       7  nil '(lambda (c r) (dt:nr (nth 2 r) 1)))
    (list "Protectie"    7  nil '(lambda (c r) (strcat (nth 7 c) (itoa (fix (nth 6 c))))))
    (list "Diferential"  7  nil '(lambda (c r) (if (nth 8 c) (strcat (itoa (nth 8 c)) "mA") "-")))
    (list "Cablu"        26 T   '(lambda (c r) (strcat "-W" (car c) " " (if (nth 11 c) (nth 11 c) "CYY-F") " " (itoa (nth 10 c)) "x" (dt:nr (nth 5 c) (if (= (nth 5 c) (fix (nth 5 c))) 0 1)))))
    (list "L [m]"        7  nil '(lambda (c r) (dt:nr (nth 1 r) 0)))
    (list "Iz [A]"       7  nil '(lambda (c r) (dt:nr (nth 4 r) 1)))
    (list "dU [%]"       7  nil '(lambda (c r) (dt:nr (nth 3 r) 2)))
    (list "Verificare"   12 T   '(lambda (c r) (nth 5 r)))))
  (setq y2 yt)
  (dt:linie (list (car p) yt) (list xb1 yt) "E-TABEL")
  (foreach rw rows
    (setq row-h (H (nth 1 rw)))
    (dt:text (list (+ (car p) (H 1.5)) (- y2 (/ row-h 2.0))) 2.5 (nth 0 rw) "E-TABEL" 'stanga-mijloc 0)
    (setq i 0)
    (foreach c circuite
      (setq x (+ xb0 (H (* sp (+ i 0.5)))))
      (setq txt (apply (nth 3 rw) (list c (nth i rez))))
      (if (nth 2 rw)
        (dt:text (list x (- y2 (/ row-h 2.0))) 1.8 txt "E-TABEL" 'centru 90)
        (dt:text (list x (- y2 (/ row-h 2.0))) 1.8 txt "E-TABEL" 'centru 0))
      (setq i (1+ i)))
    (setq y2 (- y2 row-h))
    (dt:linie (list (car p) y2) (list xb1 y2) "E-TABEL"))
  (dt:linie (list (car p) yt) (list (car p) y2) "E-TABEL")
  (dt:linie (list xb0 yt) (list xb0 y2) "E-TABEL")
  (setq i 1)
  (repeat n
    (dt:linie (list (+ xb0 (H (* sp i))) yt) (list (+ xb0 (H (* sp i))) y2) "E-TABEL")
    (setq i (1+ i)))
  ;; ---- bilant puteri
  (setq Ptot (/ (apply '+ (mapcar '(lambda (c) (nth 3 c)) circuite)) 1000.0)
        ks (cdr (assoc "ks" tablou)) Pa (* Ptot ks) Ic (/ (* Pa 1000.0) (* 230.0 0.92)))
  (if (> Ic (cdr (assoc "In" tablou)))
    (dt:avertizare (strcat "Ic = " (dt:nr Ic 1) " A > In general " (itoa (fix (cdr (assoc "In" tablou)))) " A")))
  (dt:mtext (list (car p) (- y2 (H 4))) 2.5 (+ LW (* sp n))
    (strcat "Pi = " (dt:nr Ptot 2) " kW;  ks = " (dt:nr ks 2) ";  Pa = " (dt:nr Pa 2)
            " kW;  Ic = Pa / (U cos fi) = " (dt:nr Ic 1) " A  (U = 230 V, cos fi = 0,92)\\P"
            "Ib = P/(U cos fi);  dU = 2 L Ib cos fi / (gamma S U) x 100 [%], gamma = 56 m/(ohm mm2);  trifazat: radical(3) in loc de 2, U = 400 V\\P"
            "Iz: SR HD 60364-5-52, Cu/PVC, metoda B2, 30 grade C.  Conditii: Ib <= In <= Iz;  dU <= 3% iluminat, 5% alte receptoare (I7-2011).\\P"
            "Circuitele de prize: protectie suplimentara prin dispozitiv diferential 30 mA.  L fara valoare = lungime trasee x 1,1 + 2 m.")
    "E-SCHEMA-TEXT")
  (setq dte:*rezultate* rez)
  (dt:log (strcat "schema " (cdr (assoc "nume" tablou)) ": " (itoa n) " circuite, Pi=" (dt:nr-pct Ptot 2) " kW, Ic=" (dt:nr-pct Ic 1) " A"))
  rez)

;;; ------------------------------------------------------------ legenda
(defun dte:legenda (p / y o)
  (dt:text p 3.5 "LEGENDA" "E-ETICHETE" 'stanga 0)
  (setq y (- (cadr p) (dt:h 9)))
  (foreach nume dte:*folosite*
    (setq o (dt:insereaza nume (list (+ (car p) (dt:h 4)) (- y (dt:h 2.5))) 0 "E-LEGENDA"))
    (dt:text (list (+ (car p) (dt:h 12)) y) 2.5 (cdr (assoc nume dte:*descrieri*)) "E-ETICHETE" 'stanga-mijloc 0)
    (setq y (- y (dt:h 9))))
  (dt:linie (list (+ (car p) (dt:h 0)) (- y (dt:h -2))) (list (+ (car p) (dt:h 8)) (- y (dt:h -2))) "E-TRASEE")
  (dt:text (list (+ (car p) (dt:h 12)) (- y (dt:h -2))) 2.5 "Traseu circuit in perete / plafon" "E-ETICHETE" 'stanga-mijloc 0)
  (setq y (- y (dt:h 7)))
  (dt:linie (list (car p) (- y (dt:h -2))) (list (+ (car p) (dt:h 8)) (- y (dt:h -2))) "E-TRASEE-PARDOSEALA")
  (dt:text (list (+ (car p) (dt:h 12)) (- y (dt:h -2))) 2.5 "Traseu circuit in pardoseala" "E-ETICHETE" 'stanga-mijloc 0)
  y)

;;; -------------------------------------------- lista de cantitati (aparataj)
(defun dte:cantitati (p / rows)
  (setq rows (list (list "Nr." "Denumire" "UM" "Cant.")))
  (foreach nume dte:*folosite*
    (setq rows (append rows (list (list (itoa (length rows)) (cdr (assoc nume dte:*descrieri*)) "buc"
                                        (itoa (dt:numara-bloc nume)))))))
  (foreach t2 dte:*trasee*
    (setq rows (append rows (list (list (itoa (length rows)) (strcat "Traseu circuit " (car t2) " (+10% rezerva)") "m"
                                        (dt:nr (* 1.1 (/ (cdr t2) 1000.0)) 1))))))
  (dt:text (dt:xy p 0 (dt:h 3)) 3.5 "LISTA DE CANTITATI" "E-ETICHETE" 'stanga 0)
  (dt:tabel p '(10 80 12 18) rows "E-TABEL" 2.5))

(princ "\n[DT] dt-electric incarcat.")
(princ)
