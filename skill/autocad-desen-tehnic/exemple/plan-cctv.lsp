;;; Exemplu: sistem CCTV IP pentru locuinta, A1, 1:100
(defun arh-fundal ()
  (dt:perete-contur '((0 0) (10000 0) (10000 8000) (0 8000)) 300)
  (dt:perete '(6000 0) '(6000 8000) 150)
  (dt:perete '(6000 4500) '(10000 4500) 150)
  (dt:usa '(2500 0) 0 1000 300 1 1)
  (dt:usa '(6000 6200) 90 900 150 -1 1)
  (dt:usa '(6000 2000) 90 800 150 -1 -1)
  (dt:fereastra '(4500 0) 0 1500 300)
  (dt:fereastra '(3000 8000) 0 2000 300)
  (dt:fereastra '(8000 8000) 0 1500 300)
  (dt:fereastra '(10000 2200) 90 600 300)
  (dt:pereti-final))

(defun desen ()
  (dt:setup 100)
  (dtc:setup)
  (arh-fundal)
  ;; ---- camere: (nume punct directie tip spec)
  (dtc:camera "CAM01" '(2500 -250) 270 "bullet"
    '(("rez" . 2560) ("hfov" . 103) ("dist" . 12) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 2,8mm") ("h" . 2.6)))
  (dtc:camera "CAM02" '(10250 4000) 0 "bullet"
    '(("rez" . 2560) ("hfov" . 103) ("dist" . 12) ("poe" . 6.5) ("mbps" . 4.0) ("model" . "4MP 2,8mm") ("h" . 2.6)))
  (dtc:camera "CAM03" '(-250 6000) 180 "dome"
    '(("rez" . 2560) ("hfov" . 87) ("dist" . 12) ("poe" . 5.5) ("mbps" . 4.0) ("model" . "4MP 4mm") ("h" . 2.6)))
  (dtc:camera "CAM04" '(5000 8250) 90 "bullet"
    '(("rez" . 3840) ("hfov" . 80) ("dist" . 15) ("poe" . 9.0) ("mbps" . 8.0) ("model" . "8MP 6mm") ("h" . 2.8)))
  ;; ---- echipamente (camera tehnica / living, langa TE)
  (dtc:echipament "SW1 8xPoE 65W" '(1300 2600) "SWITCH PoE")
  (dtc:echipament "NVR 8 canale" '(1300 3500) "NVR")
  ;; ---- cabluri switch -> camere
  (dtc:cablu '((1300 2300) (1300 400) (2500 400) (2500 -250)) "CAM01")
  (dtc:cablu '((2000 2600) (5800 2600) (5800 3500) (9700 3500) (9700 4000) (10250 4000)) "CAM02")
  (dtc:cablu '((600 2600) (450 2600) (450 6000) (-250 6000)) "CAM03")
  (dtc:cablu '((1300 3800) (1300 7700) (5000 7700) (5000 8250)) "CAM04")
  ;; ---- legenda, tabel, schema bloc
  (dtc:legenda '(26000 23000))
  (dtc:tabel '(26000 9000) 65 30 24)
  (dtc:schema-bloc '(26000 -2000) "SW1 8xPoE 65W" "NVR 8 canale, 1 HDD")
  (dt:plansa "C01 PLAN CCTV" "A1" 100 '(-14000 -13000) '(50000 25000)
    '(("beneficiar" . "-") ("proiect" . "Locuinta P - sistem supraveghere video")
      ("titlu" . "PLAN AMPLASARE CAMERE SI SCHEMA BLOC") ("faza" . "PT") ("data" . "12.2026")
      ("plansa" . "C01") ("intocmit" . "Claude") ("verificat" . "-"))))
