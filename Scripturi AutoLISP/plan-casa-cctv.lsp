;;; Plan de situatie casa + curti cu sistem CCTV, A2, 1:100
;;; Dimensiunile casei si curtilor sunt ESTIMATE din schita (de inlocuit cu cele reale).
(defun desen ()
  (dt:setup 100)
  (dt:mod 'situatie)
  (dtc:setup)
  ;; ---- curti, terasa, casa
  (dt:zona '((0 10700) (4300 10700) (4300 19400) (0 19400)) "Curte lat. st.")
  (dt:zona '((4300 17100) (18700 17100) (18700 19400) (4300 19400)) "Curte spate")
  (dt:zona '((18700 10700) (20800 10700) (20800 19400) (18700 19400)) nil)
  (dt:text '(19750 15050) 2.5 "Curte lat. dr." "S-TEXT" 'centru 90)
  (dt:zona '((0 7000) (11900 7000) (11900 10700) (0 10700)) "Terasa")
  (dt:zona '((11900 0) (18700 0) (18700 10700) (11900 10700)) "Curte fata")
  (dt:pl '((4300 10700) (18700 10700) (18700 17100) (4300 17100)) "S-CONSTRUCTIE" T)
  (dt:text '(12500 14600) 3.5 "C1 - LOCUINTA P" "S-TEXT" 'centru 0)
  (dt:lot '((0 0) (20800 0) (20800 19400) (0 19400)))
  (dt:cote-ext '((0 19400) (4300 19400) (18700 19400) (20800 19400)) (dt:h 10))
  (dt:cote-ext '((0 0) (0 7000) (0 10700) (0 19400)) (dt:h 10))
  (dt:cote-lant '((11900 0) (18700 0)) (dt:h -10))
  ;; ---- camere (pe peretii exteriori ai casei, h = inaltimea de montaj)
  (dtc:camera "CAM01" '(15300 10550) 270 "bullet"
    '(("rez" . 2560) ("hfov" . 103) ("dist" . 10.5) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 2,8mm") ("h" . 2.7)))
  (dtc:camera "CAM02" '(8000 10550) 270 "dome"
    '(("rez" . 2560) ("hfov" . 103) ("dist" . 3.7) ("poe" . 5.5) ("mbps" . 4.0) ("model" . "4MP 2,8mm") ("h" . 2.5)))
  (dtc:camera "CAM03" '(4150 10850) 116 "bullet"
    '(("rez" . 2560) ("hfov" . 54) ("dist" . 9.6) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 6mm") ("h" . 2.7)))
  (dtc:camera "CAM04" '(18550 17250) 180 "bullet"
    '(("rez" . 3840) ("hfov" . 40) ("dist" . 14.4) ("poe" . 9.0) ("mbps" . 8.0) ("model" . "8MP 8mm") ("h" . 2.7)))
  (dtc:camera "CAM05" '(18850 10850) 90 "bullet"
    '(("rez" . 2560) ("hfov" . 54) ("dist" . 8.5) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 6mm") ("h" . 2.7)))
  ;; ---- echipamente in casa
  (dtc:echipament "SW1 8xPoE 65W" '(6400 12100) "SWITCH PoE")
  (dtc:echipament "NVR 8 canale" '(6400 13000) "NVR")
  ;; ---- cabluri
  (dtc:cablu '((7100 12100) (15300 12100) (15300 10550)) "CAM01")
  (dtc:cablu '((6400 11800) (8000 11800) (8000 10550)) "CAM02")
  (dtc:cablu '((5700 12100) (4700 12100) (4700 11000) (4150 10850)) "CAM03")
  (dtc:cablu '((5700 12000) (5000 12000) (5000 16700) (18550 16700) (18550 17250)) "CAM04")
  (dtc:cablu '((7100 12250) (18400 12250) (18400 10850) (18850 10850)) "CAM05")
  ;; ---- legenda, tabel, schema
  (dtc:legenda '(25000 29500))
  (dtc:tabel '(25000 20500) 65 30 24)
  (dtc:schema-bloc '(25000 10500) "SW1 8xPoE 65W" "NVR 8 canale, 1 HDD")
  (dt:nord '(23000 17500))
  (dt:plansa "C01 PLAN SITUATIE CCTV" "A2" 100 '(-5000 -3500) '(45000 31000)
    '(("beneficiar" . "-") ("proiect" . "Locuinta P - supraveghere video")
      ("titlu" . "PLAN SITUATIE - CCTV") ("faza" . "PT") ("data" . "12.2026")
      ("plansa" . "C01") ("intocmit" . "Claude") ("verificat" . "-"))))
