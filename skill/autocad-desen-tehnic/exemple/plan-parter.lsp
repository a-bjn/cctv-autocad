;;; Exemplu: plan parter, A2, 1:50
;;; Axe exterioare 10,00 x 8,00 m, pereti exteriori 30 cm, interiori 15 cm.
(defun desen ()
  (dt:setup 50)
  (dt:mod 'arhitectura)
  ;; ---- pereti (coordonatele AXELOR)
  (dt:perete-contur '((0 0) (10000 0) (10000 8000) (0 8000)) 300)
  (dt:perete '(6000 0) '(6000 8000) 150)
  (dt:perete '(6000 4500) '(10000 4500) 150)
  ;; ---- tamplarie: (centru-pe-axa directie-perete latime grosime ...)
  (dt:usa '(2500 0) 0 1000 300 1 1)          ; intrare
  (dt:usa '(6000 6200) 90 900 150 -1 1)      ; living -> dormitor
  (dt:usa '(6000 2000) 90 800 150 -1 -1)     ; living -> baie
  (dt:fereastra '(4500 0) 0 1500 300)
  (dt:fereastra '(3000 8000) 0 2000 300)
  (dt:fereastra '(8000 8000) 0 1500 300)
  (dt:fereastra '(10000 2200) 90 600 300)
  (dt:pereti-final)
  ;; ---- incaperi (contur interior, fete finite)
  (dt:incapere "1" "Living + bucatarie" '((150 150) (5925 150) (5925 7850) (150 7850)))
  (dt:incapere "2" "Dormitor" '((6075 4575) (9850 4575) (9850 7850) (6075 7850)))
  (dt:incapere "3" "Baie" '((6075 150) (9850 150) (9850 4425) (6075 4425)))
  (dt:cota-nivel-plan '(1600 6600) 0.0)
  ;; ---- axe
  (dt:axa '(0 -1900) '(0 8700) "1")
  (dt:axa '(6000 -1900) '(6000 8700) "2")
  (dt:axa '(10000 -1900) '(10000 8700) "3")
  (dt:axa '(-1900 0) '(10700 0) "A")
  (dt:axa '(-1900 4500) '(10700 4500) "B")
  (dt:axa '(-1900 8000) '(10700 8000) "C")
  ;; ---- cote exterioare (goluri + total)
  (dt:cote-ext '((-150 -150) (2000 -150) (3000 -150) (3750 -150) (5250 -150) (10150 -150)) (dt:h -10))
  (dt:cote-ext '((-150 8150) (2000 8150) (4000 8150) (7250 8150) (8750 8150) (10150 8150)) (dt:h 10))
  (dt:cote-ext '((10150 -150) (10150 1900) (10150 2500) (10150 8150)) (dt:h -10))
  (dt:cote-ext '((-150 -150) (-150 4500) (-150 8150)) (dt:h 10))
  ;; ---- cote interioare
  (dt:cota '(150 3500) '(5925 3500) 0)
  (dt:cota '(6075 5300) '(9850 5300) 0)
  ;; ---- sectiune
  (dt:marcaj-sectiune '(3500 -1500) '(3500 9500) "A" -1)
  ;; ---- tabel suprafete
  (dt:tabel-incaperi '(12500 7800))
  (dt:plansa "PLAN PARTER" "A2" 50 '(-2600 -2200) '(17600 10000)
    '(("beneficiar" . "-") ("proiect" . "Locuinta P")
      ("titlu" . "PLAN PARTER") ("faza" . "DTAC") ("data" . "12.2026")
      ("plansa" . "A02") ("intocmit" . "Claude") ("verificat" . "-"))))
