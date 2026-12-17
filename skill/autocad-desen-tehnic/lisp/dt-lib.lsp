;;; ===========================================================================
;;; dt-lib.lsp  -  Biblioteca "desen tehnic" pentru AutoCAD (conventii SR EN ISO)
;;; ---------------------------------------------------------------------------
;;; Unitati in Model: MILIMETRI (INSUNITS 4). Se deseneaza la 1:1.
;;; Cote arhitectura afisate in cm, cote plan situatie in m, cote tehnice in mm.
;;; Niveluri in m fata de +-0,00. Unghiurile din API sunt in GRADE.
;;; Toate dimensiunile "pe hartie" (text, simboluri) sunt in mm de hartie si se
;;; inmultesc automat cu scara (dt:h).
;;; ===========================================================================
(vl-load-com)

(setq dt:*scara*  100
      dt:*pereti* nil
      dt:*goluri* nil
      dt:*incaperi* nil
      dt:*hasura-pereti* "ANSI31"
      dt:*strat-cote* "A-COTE"
      dt:*mod* 'arhitectura
      dt:*avertizari* nil)
(if (not (boundp 'dt:*log*)) (setq dt:*log* nil))

;;; ---------------------------------------------------------------- utilitare
(defun dt:doc () (vla-get-activedocument (vlax-get-acad-object)))
(defun dt:ms () (vla-get-modelspace (dt:doc)))
(defun dt:rad (g) (* pi (/ (float g) 180.0)))
(defun dt:grd (r) (* 180.0 (/ r pi)))
(defun dt:pt (p) (vlax-3d-point (float (car p)) (float (cadr p)) 0.0))
;; mm pe unitatea de desen: 1 pentru desene in mm (implicit), 1000 pentru desene existente in metri
(if (not dt:*mm-unitate*) (setq dt:*mm-unitate* 1.0))
(defun dt:h (hp) (* (float hp) dt:*scara*))
(defun dt:+ (a b) (list (+ (car a) (car b)) (+ (cadr a) (cadr b))))
(defun dt:- (a b) (list (- (car a) (car b)) (- (cadr a) (cadr b))))
(defun dt:* (a k) (list (* (car a) k) (* (cadr a) k)))
(defun dt:u (ang) (list (cos ang) (sin ang)))
(defun dt:n (ang) (list (- (sin ang)) (cos ang)))
(defun dt:mij (a b) (dt:* (dt:+ a b) 0.5))
(defun dt:xy (p dx dy) (list (+ (car p) dx) (+ (cadr p) dy)))

(defun dt:log (msg / f)
  (princ (strcat "\n[DT] " msg))
  (if dt:*log*
    (progn (setq f (open dt:*log* "a"))
           (if f (progn (write-line msg f) (close f)))))
  msg)

(defun dt:avertizare (msg)
  (setq dt:*avertizari* (append dt:*avertizari* (list msg)))
  (dt:log (strcat "ATENTIE: " msg)))

;; numar formatat cu virgula zecimala (conventie romaneasca)
(defun dt:nr (x dec / dz s)
  (setq dz (getvar "DIMZIN"))
  (setvar "DIMZIN" 0)
  (setq s (rtos (float x) 2 dec))
  (setvar "DIMZIN" dz)
  (vl-string-subst "," "." s))

(defun dt:nr-pct (x dec / dz s)
  (setq dz (getvar "DIMZIN"))
  (setvar "DIMZIN" 0)
  (setq s (rtos (float x) 2 dec))
  (setvar "DIMZIN" dz)
  s)

;;; ------------------------------------------------- straturi (SR EN ISO 128-2)
;;; clase de grosime: gros / mediu / subtire -> serie 1:2:4 la constructii
;;; (0,13-0,25-0,50 la scari >= 1:100 ; 0,18-0,35-0,70 la 1:50 si mai mari)
(setq dt:*straturi* '(
  ;; nume                  culoare tip-linie            clasa     plot
  ("A-PERETI"              7  "Continuous"           gros     T)
  ("A-PERETI-HASURA"       8  "Continuous"           subtire  T)
  ("A-USI"                 4  "Continuous"           mediu    T)
  ("A-USI-DESCHIDERE"      4  "Continuous"           subtire  T)
  ("A-FERESTRE"            4  "Continuous"           mediu    T)
  ("A-MOBILIER"            8  "Continuous"           subtire  T)
  ("A-AXE"                 1  "ACAD_ISO04W100"       subtire  T)
  ("A-AXE-NOTARE"          1  "Continuous"           subtire  T)
  ("A-ASCUNS"              6  "ACAD_ISO02W100"       subtire  T)
  ("A-COTE"                3  "Continuous"           subtire  T)
  ("A-TEXT"                7  "Continuous"           mediu    T)
  ("A-INCAPERI"            7  "Continuous"           mediu    T)
  ("A-NIVELURI"            7  "Continuous"           subtire  T)
  ("A-SECTIUNE"            1  "ACAD_ISO04W100"       subtire  T)
  ("A-SECTIUNE-CAPETE"     1  "Continuous"           gros     T)
  ("A-VEDERE"              7  "Continuous"           mediu    T)
  ("A-TEREN"               7  "Continuous"           gros     T)
  ("A-HASURA"              8  "Continuous"           subtire  T)
  ("S-LOT"                 1  "ACAD_ISO05W100"       gros     T)
  ("S-CONSTRUCTIE"         7  "Continuous"           gros     T)
  ("S-CONSTRUCTIE-HASURA"  8  "Continuous"           subtire  T)
  ("S-AMENAJARI"           3  "Continuous"           mediu    T)
  ("S-COTE"                3  "Continuous"           subtire  T)
  ("S-TEXT"                7  "Continuous"           mediu    T)
  ("S-NORD"                7  "Continuous"           mediu    T)
  ("G-VIZIBIL"             7  "Continuous"           gros     T)
  ("G-ASCUNS"              6  "ACAD_ISO02W100"       mediu    T)
  ("G-AXE"                 1  "ACAD_ISO04W100"       mediu    T)
  ("G-HASURA"              8  "Continuous"           mediu    T)
  ("G-COTE"                3  "Continuous"           mediu    T)
  ("G-TEXT"                7  "Continuous"           mediu    T)
  ("Z-CHENAR"              7  "Continuous"           chenar   T)
  ("Z-CARTUS"              7  "Continuous"           cartus   T)
  ("Z-CARTUS-TEXT"         7  "Continuous"           text     T)
  ("Z-VIEWPORT"            8  "Continuous"           subtire  nil)
))

(defun dt:grosime (cls)
  (cond ((= cls 'chenar) 70)
        ((= cls 'cartus) 35)
        ((= cls 'text) 25)
        ((<= dt:*scara* 50)
         (cdr (assoc cls '((gros . 70) (mediu . 35) (subtire . 18)))))
        (T (cdr (assoc cls '((gros . 50) (mediu . 25) (subtire . 13)))))))

(defun dt:tip-linie (nume)
  (if (not (tblsearch "LTYPE" nume))
    (vl-catch-all-apply 'vla-load (list (vla-get-linetypes (dt:doc)) nume "acadiso.lin"))))

(defun dt:strat (nume cul tip cls plot / l c)
  (dt:tip-linie tip)
  (setq l (vla-add (vla-get-layers (dt:doc)) nume))
  (setq c (vla-get-truecolor l))
  (vla-put-colorindex c cul)
  (vla-put-truecolor l c)
  (vla-put-linetype l tip)
  (vla-put-lineweight l (dt:grosime cls))
  (vla-put-plottable l (if plot :vlax-true :vlax-false))
  l)

(defun dt:straturi (lista)
  (foreach s lista (dt:strat (nth 0 s) (nth 1 s) (nth 2 s) (nth 3 s) (nth 4 s))))

;;; ------------------------------------------- stil text (SR EN ISO 3098, tip B)
(defun dt:stil-text (/ st r)
  (setq st (vla-add (vla-get-textstyles (dt:doc)) "DT-ISO"))
  (setq r (vl-catch-all-apply 'vla-put-fontfile (list st "isocpeur.ttf")))
  (if (vl-catch-all-error-p r) (vla-put-fontfile st "isocp.shx"))
  (vla-put-height st 0.0)
  (vla-put-width st 1.0)
  (vla-put-obliqueangle st 0.0)
  st)

;;; ------------------------------------------------ stiluri cote (SR EN ISO 129-1)
(defun dt:stil-cote (nume lfac dec bloc dle zin / )
  (setvar "DIMTXSTY" "DT-ISO")
  (setvar "DIMSCALE" (float dt:*scara*))
  (setvar "DIMTXT" 2.5)
  (if bloc (setvar "DIMBLK" bloc) (setvar "DIMBLK" "."))
  (setvar "DIMASZ" (if bloc 1.5 2.5))
  (setvar "DIMEXE" 2.0)
  (setvar "DIMEXO" 1.0)
  (setvar "DIMGAP" 0.8)
  (setvar "DIMTAD" 1)
  (setvar "DIMJUST" 0)
  (setvar "DIMTIH" 0)
  (setvar "DIMTOH" 0)
  (setvar "DIMTIX" 0)
  (setvar "DIMATFIT" 3)
  (setvar "DIMTMOVE" 0)
  (setvar "DIMDLE" (float dle))
  (setvar "DIMCLRD" 256)
  (setvar "DIMCLRE" 256)
  (setvar "DIMCLRT" 256)
  (setvar "DIMLWD" -1)
  (setvar "DIMLWE" -1)
  (setvar "DIMLUNIT" 2)
  (setvar "DIMDSEP" ",")
  (setvar "DIMDEC" dec)
  (setvar "DIMZIN" zin)
  (setvar "DIMLFAC" (float lfac))
  (setvar "DIMRND" 0.0)
  (if (tblsearch "DIMSTYLE" nume)
    (command "_.-DIMSTYLE" "_S" nume "_Y")
    (command "_.-DIMSTYLE" "_S" nume)))

;; arhitectura: cm, bare oblice ; situatie: m cu 2 zecimale ; tehnic: mm, sageti pline
(defun dt:stiluri-cote ()
  (dt:stil-cote "DT-TEH" 1.0   1 nil 0.0 8)
  (dt:stil-cote "DT-SIT" 0.001 2 "_ARCHTICK" 1.5 0)
  (dt:stil-cote "DT-ARH" 0.1   1 "_ARCHTICK" 1.5 8))

(defun dt:mod (m)
  (setq dt:*mod* m)
  (cond ((= m 'arhitectura) (setq dt:*strat-cote* "A-COTE") (command "_.-DIMSTYLE" "_R" "DT-ARH"))
        ((= m 'situatie)    (setq dt:*strat-cote* "S-COTE") (command "_.-DIMSTYLE" "_R" "DT-SIT"))
        ((= m 'tehnic)      (setq dt:*strat-cote* "G-COTE") (command "_.-DIMSTYLE" "_R" "DT-TEH"))
        ((= m 'electric)    (setq dt:*strat-cote* "A-COTE") (command "_.-DIMSTYLE" "_R" "DT-ARH")))
  m)

;;; ------------------------------------------- layouturi goale (Layout1/2)
;; sterge layouturile fara niciun obiect, daca ramane cel putin o plansa reala
(defun dt:sterge-layouturi-goale (/ lays goale reale)
  (setq lays (vla-get-layouts (dt:doc)))
  (vlax-for l lays
    (if (/= (strcase (vla-get-name l)) "MODEL")
      (if (= (vla-get-count (vla-get-block l)) 0)
        (setq goale (cons (vla-get-name l) goale))
        (setq reale (cons (vla-get-name l) reale)))))
  (if (and goale reale)
    (progn
      (setvar "CTAB" (car reale))
      (foreach n goale
        (vla-delete (vla-item lays n))
        (dt:log (strcat "sters layout gol: " n)))))
  (length goale))

;;; ----------------------------------------------- mai multe scari in Model
;; (setq m (dt:scara-locala 50)) ... desen la 1:50 ... (dt:scara-gata m 100)
;; textele, blocurile, cotele si hasurile urmeaza dt:*scara*; dt:scara-gata
;; corecteaza scara tipurilor de linie la obiectele desenate intre cele doua apeluri
(defun dt:scara-locala (s / e)
  (setq e (entlast) dt:*scara* s)
  (if e e 'inceput))

(defun dt:scara-gata (marker baza / e o f)
  (setq f (/ (float dt:*scara*) baza))
  (setq e (if (= marker 'inceput) (entnext) (entnext marker)))
  (while e
    (setq o (vlax-ename->vla-object e))
    (vl-catch-all-apply 'vla-put-linetypescale (list o f))
    (setq e (entnext e)))
  (setq dt:*scara* baza))

;;; ------------------------------------------------------------------- setup
(setq dt:*scari-iso* '(1 2 5 10 20 50 100 200 500 1000 2000 5000 10000))

(defun dt:setup (scara)
  (setq dt:*scara* scara dt:*pereti* nil dt:*goluri* nil dt:*incaperi* nil)
  (if (not (member scara dt:*scari-iso*))
    (dt:avertizare (strcat "scara 1:" (itoa scara) " nu face parte din seria SR EN ISO 5455")))
  (setvar "INSUNITS" 4)
  (setvar "MEASUREMENT" 1)
  (setvar "LUNITS" 2)
  (setvar "LWDISPLAY" 1)
  (setvar "PSLTSCALE" 0)
  (setvar "MSLTSCALE" 0)
  (setvar "LTSCALE" (* 0.35 scara))
  (setvar "CELTSCALE" 1.0)
  (setvar "HPASSOC" 1)
  (dt:straturi dt:*straturi*)
  (dt:stil-text)
  (dt:stiluri-cote)
  (dt:mod 'arhitectura)
  (setvar "CLAYER" "0")
  (dt:log (strcat "setup: scara 1:" (itoa scara) ", unitati mm"))
  scara)

;;; ------------------------------------------------------- primitive desen
(defun dt:pl-in (blk pts lay closed / arr o)
  (setq arr (vlax-make-safearray vlax-vbDouble (cons 0 (1- (* 2 (length pts))))))
  (vlax-safearray-fill arr
    (apply 'append (mapcar '(lambda (p) (list (float (car p)) (float (cadr p)))) pts)))
  (setq o (vla-addlightweightpolyline blk arr))
  (if closed (vla-put-closed o :vlax-true))
  (vla-put-layer o lay)
  o)
(defun dt:pl (pts lay closed) (dt:pl-in (dt:ms) pts lay closed))

(defun dt:linie-in (blk p1 p2 lay / o)
  (setq o (vla-addline blk (dt:pt p1) (dt:pt p2)))
  (vla-put-layer o lay) o)
(defun dt:linie (p1 p2 lay) (dt:linie-in (dt:ms) p1 p2 lay))

(defun dt:cerc-in (blk c r lay / o)
  (setq o (vla-addcircle blk (dt:pt c) (float r)))
  (vla-put-layer o lay) o)
(defun dt:cerc (c r lay) (dt:cerc-in (dt:ms) c r lay))

;; arc in sens trigonometric de la g1 la g2 (grade)
(defun dt:arc (c r g1 g2 lay / o)
  (setq o (vla-addarc (dt:ms) (dt:pt c) (float r) (dt:rad g1) (dt:rad g2)))
  (vla-put-layer o lay) o)

(defun dt:dreptunghi (p1 p2 lay)
  (dt:pl (list p1 (list (car p2) (cadr p1)) p2 (list (car p1) (cadr p2))) lay T))

;; triunghi/patrulater plin (sageti, marcaje)
(defun dt:plin-in (blk a b c lay / o)
  (setq o (vla-addsolid blk (dt:pt a) (dt:pt b) (dt:pt c) (dt:pt c)))
  (vla-put-layer o lay) o)
(defun dt:plin (a b c lay) (dt:plin-in (dt:ms) a b c lay))

;; just: 'stanga (baza stanga) 'centru 'stanga-mijloc 'dreapta-mijloc 'jos-centru 'sus-stanga
(defun dt:text-in (blk p h txt lay just grd / o al)
  (setq o (vla-addtext blk txt (dt:pt p) (float h)))
  (vla-put-stylename o "DT-ISO")
  (vla-put-layer o lay)
  (setq al (cdr (assoc just '((centru . 10) (stanga-mijloc . 9) (dreapta-mijloc . 11)
                              (jos-centru . 13) (sus-stanga . 6) (dreapta . 14)))))
  (if al (progn (vla-put-alignment o al) (vla-put-textalignmentpoint o (dt:pt p))))
  (if (and grd (/= grd 0)) (vla-put-rotation o (dt:rad grd)))
  o)
;; h = inaltimea pe hartie in mm (seria ISO 3098: 1.8 2.5 3.5 5 7 10 14 20)
(defun dt:text (p h txt lay just grd) (dt:text-in (dt:ms) p (dt:h h) txt lay just grd))

(defun dt:mtext (p h latime txt lay / o)
  (setq o (vla-addmtext (dt:ms) (dt:pt p) (dt:h latime) txt))
  (vla-put-stylename o "DT-ISO")
  (vla-put-height o (dt:h h))
  (vla-put-layer o lay)
  o)

;;; ------------------------------------------------------------- blocuri
;; blocurile de simboluri se definesc in "mm hartie" pe stratul 0 si se insereaza
;; cu factorul de scara al desenului -> au aceeasi marime pe plansa la orice scara
(defun dt:bloc-nou (nume)
  (if (tblsearch "BLOCK" nume) nil
    (vla-add (vla-get-blocks (dt:doc)) (vlax-3d-point 0 0 0) nume)))

(defun dt:insereaza (nume p grd lay / o k)
  (setq k (float dt:*scara*))
  (setq o (vla-insertblock (dt:ms) (dt:pt p) nume k k k (dt:rad grd)))
  (vla-put-layer o lay)
  o)

(defun dt:arc-in (blk c r g1 g2 lay / o)
  (setq o (vla-addarc blk (dt:pt c) (float r) (dt:rad g1) (dt:rad g2)))
  (vla-put-layer o lay) o)

;; numara inserarile unui bloc in Model
(defun dt:numara-bloc (nume / n)
  (setq n 0)
  (vlax-for o (dt:ms)
    (if (and (= (vla-get-objectname o) "AcDbBlockReference")
             (= (strcase (vla-get-effectivename o)) (strcase nume))
             (not (wcmatch (strcase (vla-get-layer o)) "*-LEGENDA")))
      (setq n (1+ n))))
  n)

;; lungimea unei polilinii (mm)
(defun dt:lungime (pts / s i)
  (setq s 0.0 i 0)
  (repeat (1- (length pts))
    (setq s (+ s (distance (nth i pts) (nth (1+ i) pts))) i (1+ i)))
  s)

;; tabel generic: p = colt stanga-sus, latimi in mm hartie, randuri = liste de texte
(defun dt:tabel (p latimi randuri lay h / rh x y i)
  (setq rh (dt:h 7) y (cadr p))
  (foreach r randuri
    (setq x (car p) i 0)
    (foreach w latimi
      (if (nth i r)
        (dt:text (list (+ x (dt:h 1.2)) (- y (/ rh 2.0))) h (nth i r) lay 'stanga-mijloc 0))
      (setq x (+ x (dt:h w)) i (1+ i)))
    (dt:linie (list (car p) (- y rh)) (list x (- y rh)) lay)
    (setq y (- y rh)))
  (dt:linie p (list x (cadr p)) lay)
  (setq x (car p))
  (dt:linie (list x (cadr p)) (list x y) lay)
  (foreach w latimi
    (setq x (+ x (dt:h w)))
    (dt:linie (list x (cadr p)) (list x y) lay))
  (list x y))

;;; --------------------------------------------------------------- hasuri
;;; SR EN ISO 128-3 / ISO 4069: hasura cu linii subtiri la 45 grade
(setq dt:*materiale* '(("zidarie" . "ANSI31") ("beton" . "AR-CONC") ("beton-armat" . "ANSI37")
                       ("teren" . "EARTH") ("umplutura" . "AR-SAND") ("izolatie" . "INSUL")
                       ("metal" . "ANSI32") ("lemn" . "ANSI33") ("plin" . "SOLID")))
(setq dt:*scari-hasuri* '(("ANSI31" . 0.6) ("ANSI32" . 0.6) ("ANSI33" . 0.6) ("ANSI37" . 0.6)
                          ("AR-CONC" . 0.03) ("AR-SAND" . 0.03) ("EARTH" . 0.4) ("INSUL" . 0.15)))

(defun dt:scara-hasura (pat / f)
  (setq f (cdr (assoc (strcase pat) dt:*scari-hasuri*)))
  (* dt:*scara* (if f f 0.5)))

(defun dt:hasureaza (objs pat lay grd / ss old)
  (setq ss (ssadd))
  (foreach o objs (ssadd (vlax-vla-object->ename o) ss))
  (setq old (getvar "CLAYER"))
  (setvar "CLAYER" lay)
  (if (= (strcase pat) "SOLID")
    (command "_.-HATCH" "_P" "SOLID" "_S" ss "" "")
    (command "_.-HATCH" "_P" pat (dt:scara-hasura pat) (float grd) "_S" ss "" ""))
  (setvar "CLAYER" old)
  (vlax-ename->vla-object (entlast)))

;; hasura de material pe un contur dat; conturul ramane pe stratul 'lay-contur'
(defun dt:hasura (pts material lay-contur / pat pl)
  (setq pat (cdr (assoc material dt:*materiale*)))
  (if (not pat) (setq pat material))
  (setq pl (dt:pl pts lay-contur T))
  (dt:hasureaza (list pl) pat (if (= (substr lay-contur 1 2) "G-") "G-HASURA" "A-HASURA") 0)
  pl)

;;; ============================================================ ARHITECTURA
(defun dt:reg-pl (pl / r)
  (setq r (vlax-invoke (dt:ms) 'AddRegion (list pl)))
  (vla-delete pl)
  (car r))

(defun dt:dreptunghi-ax (p ang lung gros lay / u n a b)
  (setq u (dt:u ang) n (dt:n ang) a (/ lung 2.0) b (/ gros 2.0))
  (dt:pl (list (dt:+ (dt:+ p (dt:* u (- a))) (dt:* n (- b)))
               (dt:+ (dt:+ p (dt:* u a)) (dt:* n (- b)))
               (dt:+ (dt:+ p (dt:* u a)) (dt:* n b))
               (dt:+ (dt:+ p (dt:* u (- a))) (dt:* n b)))
         lay T))

;; perete exterior inchis, dat prin punctele AXEI peretelui
(defun dt:perete-contur (pts gros / ax o1 o2 r1 r2 tmp)
  (setq ax (dt:pl pts "0" T))
  (setq o1 (car (vlax-invoke ax 'Offset (/ gros 2.0)))
        o2 (car (vlax-invoke ax 'Offset (/ gros -2.0))))
  (vla-delete ax)
  (setq r1 (dt:reg-pl o1) r2 (dt:reg-pl o2))
  (if (< (vla-get-area r1) (vla-get-area r2)) (setq tmp r1 r1 r2 r2 tmp))
  (vla-boolean r1 2 r2)
  (setq dt:*pereti* (cons r1 dt:*pereti*))
  r1)

;; perete drept intre doua puncte de AXA (se prelungeste cu gros/2 la capete
;; ca imbinarile in L / T sa fie pline)
(defun dt:perete (p1 p2 gros / r)
  (setq r (dt:reg-pl (dt:dreptunghi-ax (dt:mij p1 p2) (angle p1 p2) (+ (distance p1 p2) gros) gros "0")))
  (setq dt:*pereti* (cons r dt:*pereti*))
  r)

;; gol in perete: p = centrul golului pe axa peretelui, grd = directia peretelui
(defun dt:gol (p grd lat gros / r)
  (setq r (dt:reg-pl (dt:dreptunghi-ax p (dt:rad grd) lat (+ gros 40.0) "0")))
  (setq dt:*goluri* (cons r dt:*goluri*))
  r)

;; usa: parte = +1/-1 (spre ce fata a peretelui se deschide, +1 = stanga directiei)
;;      balama = +1/-1 (capatul golului unde e balamaua, +1 = spre directia peretelui)
(defun dt:usa (p grd lat gros parte balama / a u n s hh H J E a1 a2 tmp o)
  (dt:gol p grd lat gros)
  (setq a (dt:rad grd) u (dt:u a) n (dt:n a)
        s (if (minusp parte) -1.0 1.0) hh (if (minusp balama) -1.0 1.0))
  (setq H (dt:+ (dt:+ p (dt:* u (* hh (/ lat 2.0)))) (dt:* n (* s (/ gros 2.0))))
        J (dt:+ (dt:+ p (dt:* u (* hh (/ lat -2.0)))) (dt:* n (* s (/ gros 2.0))))
        E (dt:+ H (dt:* n (* s lat))))
  (dt:linie H E "A-USI")
  (setq a1 (angle H E) a2 (angle H J))
  (if (> (rem (+ (- a2 a1) (* 4 pi)) (* 2 pi)) pi) (setq tmp a1 a1 a2 a2 tmp))
  (setq o (vla-addarc (dt:ms) (dt:pt H) (float lat) a1 a2))
  (vla-put-layer o "A-USI-DESCHIDERE")
  p)

;; fereastra: liniile fetelor peretelui + geamul (2 linii apropiate)
(defun dt:fereastra (p grd lat gros / a u n f)
  (dt:gol p grd lat gros)
  (setq a (dt:rad grd) u (dt:u a) n (dt:n a))
  (foreach off (list (/ gros 2.0) (/ gros -2.0) (dt:h 0.35) (- (dt:h 0.35)))
    (dt:linie (dt:+ (dt:+ p (dt:* u (/ lat -2.0))) (dt:* n off))
              (dt:+ (dt:+ p (dt:* u (/ lat 2.0))) (dt:* n off)) "A-FERESTRE"))
  (foreach sgn '(-1.0 1.0)
    (dt:linie (dt:+ (dt:+ p (dt:* u (* sgn (/ lat 2.0)))) (dt:* n (/ gros 2.0)))
              (dt:+ (dt:+ p (dt:* u (* sgn (/ lat 2.0)))) (dt:* n (/ gros -2.0))) "A-FERESTRE"))
  p)

;; reuneste peretii, scade golurile, hasureaza sectiunea prin pereti
(defun dt:pereti-final (/ base)
  (if dt:*pereti*
    (progn
      (setq base (car dt:*pereti*))
      (foreach r (cdr dt:*pereti*) (vla-boolean base 0 r))
      (foreach g dt:*goluri* (vla-boolean base 2 g))
      (vla-put-layer base "A-PERETI")
      (dt:hasureaza (list base) dt:*hasura-pereti* "A-PERETI-HASURA" 0)
      (setq dt:*pereti* nil dt:*goluri* nil)
      base)))

;;; suprafete
(defun dt:fpts (pts) (mapcar '(lambda (p) (list (float (car p)) (float (cadr p)))) pts))

(defun dt:arie (pts / s i p q)
  (setq pts (dt:fpts pts) s 0.0 i 0)
  (repeat (length pts)
    (setq p (nth i pts) q (nth (rem (1+ i) (length pts)) pts))
    (setq s (+ s (- (* (car p) (cadr q)) (* (car q) (cadr p)))))
    (setq i (1+ i)))
  (abs (/ s 2.0)))

(defun dt:centru (pts / a cx cy i p q f s)
  (setq pts (dt:fpts pts) s 0.0 cx 0.0 cy 0.0 i 0)
  (repeat (length pts)
    (setq p (nth i pts) q (nth (rem (1+ i) (length pts)) pts)
          f (- (* (car p) (cadr q)) (* (car q) (cadr p))))
    (setq s (+ s f) cx (+ cx (* (+ (car p) (car q)) f)) cy (+ cy (* (+ (cadr p) (cadr q)) f)))
    (setq i (1+ i)))
  (if (equal s 0.0 1e-9)
    (car pts)
    (list (/ cx (* 3.0 s)) (/ cy (* 3.0 s)))))

;; eticheta incapere: pts = conturul interior (fete finite), in mm
(defun dt:incapere (nr nume pts / a c)
  (setq a (/ (dt:arie pts) 1.0e6) c (dt:centru pts))
  (dt:text (dt:xy c 0 (dt:h 2.2)) 3.5 (strcat nr ". " nume) "A-INCAPERI" 'centru 0)
  (dt:text (dt:xy c 0 (dt:h -2.2)) 2.5 (strcat "S = " (dt:nr a 2) " mp") "A-INCAPERI" 'centru 0)
  (setq dt:*incaperi* (append dt:*incaperi* (list (list nr nume a))))
  a)

;; tabel suprafete (coltul stanga-sus in p)
(defun dt:tabel-incaperi (p / cols rh x y tot row lay)
  (setq cols (list (dt:h 12) (dt:h 50) (dt:h 25)) rh (dt:h 7) lay "A-TEXT" tot 0.0)
  (defun row (y vals hh / x i)
    (setq x (car p) i 0)
    (foreach w cols
      (dt:text (list (+ x (dt:h 1.5)) (- y (/ rh 2.0))) hh (nth i vals) lay 'stanga-mijloc 0)
      (setq x (+ x w) i (1+ i))))
  (setq y (cadr p))
  (row y (list "Nr." "Denumire" "S [mp]") 2.5)
  (foreach r dt:*incaperi*
    (setq y (- y rh) tot (+ tot (caddr r)))
    (row y (list (car r) (cadr r) (dt:nr (caddr r) 2)) 2.5))
  (setq y (- y rh))
  (row y (list "" "TOTAL suprafata utila" (dt:nr tot 2)) 2.5)
  ;; grila
  (setq x (car p))
  (dt:pl (list p (dt:xy p (apply '+ cols) 0) (list (+ (car p) (apply '+ cols)) (- y rh))
               (list (car p) (- y rh))) lay T)
  (foreach w (reverse (cdr (reverse cols)))
    (setq x (+ x w))
    (dt:linie (list x (cadr p)) (list x (- y rh)) lay))
  (setq y (cadr p))
  (repeat (+ 1 (length dt:*incaperi*))
    (setq y (- y rh))
    (dt:linie (list (car p) y) (list (+ (car p) (apply '+ cols)) y) lay))
  tot)

;;; cote de nivel (valori in m)
(defun dt:nivel-text (v)
  (cond ((equal v 0.0 1e-6) (strcat "%%p" (dt:nr 0.0 2)))
        ((> v 0) (strcat "+" (dt:nr v 2)))
        (T (dt:nr v 2))))

;; cota de nivel in sectiune/fatada: triunghi cu varful pe linia de nivel
(defun dt:cota-nivel (p v / s b1 b2)
  (setq s (dt:h 1.0))
  (setq b1 (dt:xy p (* -1.5 s) (* 2.6 s)) b2 (dt:xy p (* 1.5 s) (* 2.6 s)))
  (dt:pl (list p b1 b2) "A-NIVELURI" T)
  (dt:plin p b2 (dt:xy p 0 (* 2.6 s)) "A-NIVELURI")
  (dt:linie b1 (dt:xy p (* 14 s) (* 2.6 s)) "A-NIVELURI")
  (dt:text (dt:xy p (* 2.0 s) (* 3.4 s)) 2.5 (dt:nivel-text v) "A-NIVELURI" 'stanga 0))

;; cota de nivel in plan: valoare incadrata
(defun dt:cota-nivel-plan (p v / tx w h)
  (setq tx (dt:nivel-text v) w (dt:h (+ 4.0 (* 1.9 (strlen (vl-string-subst "" "%%p" tx))))) h (dt:h 4.5))
  (dt:text p 2.5 tx "A-NIVELURI" 'centru 0)
  (dt:dreptunghi (dt:xy p (/ w -2) (/ h -2)) (dt:xy p (/ w 2) (/ h 2)) "A-NIVELURI"))

;;; axe cu bulina de notare (SR EN ISO 4157 / practica)
(defun dt:axa (p1 p2 et / r c)
  (setq r (dt:h 4.0))
  (dt:linie p1 p2 "A-AXE")
  (setq c (dt:+ p1 (dt:* (dt:u (angle p2 p1)) r)))
  (dt:cerc c r "A-AXE-NOTARE")
  (dt:text c 3.5 et "A-AXE-NOTARE" 'centru 0))

;;; marcaj sectiune: linie-punct subtire, capete groase, sageti spre directia privirii
(defun dt:marcaj-sectiune (p1 p2 lit parte / a u n L s q tip)
  (setq a (angle p1 p2) u (dt:u a) n (dt:* (dt:n a) (if (minusp parte) -1.0 1.0))
        L (dt:h 8) s (dt:h 1.0))
  (dt:linie p1 p2 "A-SECTIUNE")
  (dt:linie p1 (dt:+ p1 (dt:* u L)) "A-SECTIUNE-CAPETE")
  (dt:linie (dt:- p2 (dt:* u L)) p2 "A-SECTIUNE-CAPETE")
  (foreach q (list p1 p2)
    (setq tip (dt:+ q (dt:* n (* 6 s))))
    (dt:linie q tip "A-SECTIUNE-CAPETE")
    (dt:plin tip (dt:+ (dt:- tip (dt:* n (* 2.5 s))) (dt:* u (* 0.9 s)))
             (dt:- (dt:- tip (dt:* n (* 2.5 s))) (dt:* u (* 0.9 s))) "A-SECTIUNE-CAPETE")
    (dt:text (dt:+ tip (dt:* n (* 3.5 s))) 5 lit "A-TEXT" 'centru 0)))

;;; ------------------------------------------------------------------ cote
;; cota aliniata; dist = distanta liniei de cota (mm model), + spre stanga lui p1->p2
(defun dt:cota (p1 p2 dist / loc d)
  (setq loc (dt:+ (dt:mij p1 p2) (dt:* (dt:n (angle p1 p2)) dist)))
  (setq d (vla-adddimaligned (dt:ms) (dt:pt p1) (dt:pt p2) (dt:pt loc)))
  (vla-put-layer d dt:*strat-cote*)
  (vla-put-scalefactor d (float dt:*scara*))
  d)

(defun dt:cote-lant (pts dist / i)
  (setq i 0)
  (repeat (1- (length pts))
    (dt:cota (nth i pts) (nth (1+ i) pts) dist)
    (setq i (1+ i))))

;; lant + cota totala (la 8 mm hartie mai departe)
(defun dt:cote-ext (pts dist)
  (dt:cote-lant pts dist)
  (if (> (length pts) 2)
    (dt:cota (car pts) (last pts) (+ dist (* (if (minusp dist) -1 1) (dt:h 8))))))

;;; ======================================================== PLAN DE SITUATIE
(defun dt:lot (pts) (dt:pl pts "S-LOT" T))

(defun dt:constructie (pts nume / pl c obs)
  (setq pl (dt:pl pts "S-CONSTRUCTIE" T) obs (list pl))
  (setq c (dt:centru pts))
  (if nume
    (setq obs (append obs
      (list (dt:text (dt:xy c 0 (dt:h 2.5)) 3.5 nume "S-TEXT" 'centru 0)
            (dt:text (dt:xy c 0 (dt:h -2.5)) 2.5 (strcat "Sc = " (dt:nr (/ (dt:arie pts) 1.0e6) 2) " mp") "S-TEXT" 'centru 0)))))
  ;; textele intra in selectie -> devin insule, hasura nu trece prin ele
  (dt:hasureaza obs "ANSI31" "S-CONSTRUCTIE-HASURA" 0)
  pl)

(defun dt:zona (pts nume / a c)
  (dt:pl pts "S-AMENAJARI" T)
  (setq a (/ (dt:arie pts) 1.0e6) c (dt:centru pts))
  (if nume
    (progn
      (dt:text (dt:xy c 0 (dt:h 2.0)) 2.5 nume "S-TEXT" 'centru 0)
      (dt:text (dt:xy c 0 (dt:h -2.0)) 2.5 (strcat "S = " (dt:nr a 2) " mp") "S-TEXT" 'centru 0)))
  a)

(defun dt:nord (p / r s)
  (setq r (dt:h 8.0) s (dt:h 1.0))
  (dt:cerc p r "S-NORD")
  (dt:pl (list (dt:xy p 0 r) (dt:xy p (* -0.35 r) (* -0.7 r)) (dt:xy p 0 (* -0.35 r))
               (dt:xy p (* 0.35 r) (* -0.7 r))) "S-NORD" T)
  (dt:plin (dt:xy p 0 r) (dt:xy p 0 (* -0.35 r)) (dt:xy p (* -0.35 r) (* -0.7 r)) "S-NORD")
  (dt:text (dt:xy p 0 (+ r (* 4 s))) 5 "N" "S-NORD" 'centru 0))

;;; ======================================================= FATADE / SECTIUNI
(defun dt:teren (x1 x2 y / pl)
  (dt:linie (list x1 y) (list x2 y) "A-TEREN")
  (setq pl (dt:pl (list (list x1 y) (list x2 y) (list x2 (- y (dt:h 3))) (list x1 (- y (dt:h 3)))) "A-HASURA" T))
  (dt:hasureaza (list pl) "EARTH" "A-HASURA" 0)
  (vla-delete pl))

;;; ======================================================= DESEN TEHNIC GENERAL
;; tip: 'vizibil 'ascuns 'axa
(defun dt:g-strat (tip) (cdr (assoc tip '((vizibil . "G-VIZIBIL") (ascuns . "G-ASCUNS") (axa . "G-AXE")))))
(defun dt:g-linie (p1 p2 tip) (dt:linie p1 p2 (dt:g-strat tip)))
(defun dt:g-pl (pts tip closed) (dt:pl pts (dt:g-strat tip) closed))
(defun dt:g-cerc (c r tip) (dt:cerc c r (dt:g-strat tip)))
;; axe de simetrie pentru gaura/cerc: depasesc conturul cu 3 mm hartie
(defun dt:g-axe-cerc (c r / e)
  (setq e (+ r (dt:h 3.0)))
  (dt:linie (dt:xy c (- e) 0) (dt:xy c e 0) "G-AXE")
  (dt:linie (dt:xy c 0 (- e)) (dt:xy c 0 e) "G-AXE"))
(defun dt:g-cota-diametru (c r grd / a d)
  (setq a (dt:rad grd))
  (setq d (vla-adddimdiametric (dt:ms) (dt:pt (dt:+ c (dt:* (dt:u a) r)))
                               (dt:pt (dt:- c (dt:* (dt:u a) r))) (dt:h 8)))
  (vla-put-layer d dt:*strat-cote*) d)
(defun dt:g-cota-raza (c r grd / a d)
  (setq a (dt:rad grd))
  (setq d (vla-adddimradial (dt:ms) (dt:pt c) (dt:pt (dt:+ c (dt:* (dt:u a) r))) (dt:h 8)))
  (vla-put-layer d dt:*strat-cote*) d)

;;; ====================================== PLANSA: format, chenar, cartus, viewport
;;; SR EN ISO 5457: formate A, chenar 20 mm stanga / 10 mm in rest, linie 0,7 mm
;;; SR EN ISO 7200: cartus in coltul dreapta-jos, latime max. 180 mm
(setq dt:*formate* '(("A4" 210 297) ("A3" 420 297) ("A2" 594 420) ("A1" 841 594) ("A0" 1189 841)))

(defun dt:media (lay fmt W H / nume gasit)
  (setq nume (vlax-invoke lay 'GetCanonicalMediaNames))
  (foreach m nume
    (if (and (not gasit)
             (wcmatch m (strcat "ISO_full_bleed_" fmt "_(" (dt:nr-pct W 2) "_x_" (dt:nr-pct H 2) "_MM)")))
      (setq gasit m)))
  (if (not gasit)
    (foreach m nume
      (if (and (not gasit) (wcmatch m (strcat "ISO_full_bleed_" fmt "_(*"))) (setq gasit m))))
  gasit)

;; campuri: lista de perechi ("cheie" . "valoare"); chei: beneficiar proiect titlu faza
;;          data plansa intocmit verificat revizie
(defun dt:camp (campuri k / v) (setq v (cdr (assoc k campuri))) (if v v ""))

(defun dt:plansa (nume fmt scara pmin pmax campuri / doc lays lay blk dim W H med r val hv
                  x0 y0 cel ax0 ax1 ay0 ay1 pw ph vw vh cx cy vp acad)
  (setq doc (dt:doc) acad (vlax-get-acad-object))
  (setq dim (cdr (assoc fmt dt:*formate*)) W (float (car dim)) H (float (cadr dim)))
  (setvar "LAYOUTCREATEVIEWPORT" 0)
  (setq lays (vla-get-layouts doc))
  (setq r (vl-catch-all-apply 'vla-item (list lays nume)))
  (if (vl-catch-all-error-p r)
    (setq lay (vla-add lays nume))
    (progn
      (setq lay r)
      (vlax-for o (vla-get-block lay) (vl-catch-all-apply 'vla-delete (list o)))))
  (setvar "CTAB" nume)
  ;; PSLTSCALE e memorat pe fiecare layout; 0 = tipurile de linie din viewport
  ;; folosesc LTSCALE din Model (altfel liniile intrerupte apar continue)
  (setvar "PSLTSCALE" 0)
  ;; configurare tiparire: PDF, format ISO, 1:1, grosimi de linie
  (vla-put-configname lay "DWG To PDF.pc3")
  (vla-refreshplotdeviceinfo lay)
  (setq med (dt:media lay fmt W H))
  (if med (vla-put-canonicalmedianame lay med) (dt:avertizare (strcat "nu am gasit formatul " fmt " in DWG To PDF")))
  (vla-put-paperunits lay 1)
  (vla-put-plotrotation lay 0)
  (vla-put-plottype lay 5)
  (vla-put-usestandardscale lay :vlax-true)
  (vla-put-standardscale lay 16)
  (vla-put-plotwithlineweights lay :vlax-true)
  (vl-catch-all-apply 'vla-put-stylesheet (list lay "monochrome.ctb"))
  (setq blk (vla-get-block lay))
  ;; chenar si repere de centrare
  (dt:pl-in blk (list (list 20 10) (list (- W 10) 10) (list (- W 10) (- H 10)) (list 20 (- H 10))) "Z-CHENAR" T)
  (dt:linie-in blk (list (/ W 2) 0) (list (/ W 2) 15) "Z-CHENAR")
  (dt:linie-in blk (list (/ W 2) H) (list (/ W 2) (- H 15)) "Z-CHENAR")
  (dt:linie-in blk (list 0 (/ H 2)) (list 25 (/ H 2)) "Z-CHENAR")
  (dt:linie-in blk (list W (/ H 2)) (list (- W 15) (/ H 2)) "Z-CHENAR")
  ;; cartus 180 x 40
  (setq x0 (- W 10 180) y0 10)
  (dt:pl-in blk (list (list x0 y0) (list (+ x0 180) y0) (list (+ x0 180) (+ y0 40)) (list x0 (+ y0 40))) "Z-CHENAR" T)
  (foreach c (list
     ;; x  y   w   h   eticheta                 cheie        h-valoare
     (list 0   30 100 10 "Beneficiar"            "beneficiar" 2.5)
     (list 0   10 100 20 "Titlu plansa"          "titlu"      5.0)
     (list 0   0  50  10 "Intocmit"              "intocmit"   2.5)
     (list 50  0  50  10 "Verificat"             "verificat"  2.5)
     (list 100 30 80  10 "Proiect nr. / Denumire proiect" "proiect" 2.5)
     (list 100 20 40  10 "Faza"                  "faza"       3.5)
     (list 140 20 40  10 "Scara"                 "%scara"     3.5)
     (list 100 10 40  10 "Data"                  "data"       2.5)
     (list 140 10 40  10 "Plansa nr."            "plansa"     5.0)
     (list 100 0  80  10 "Format / Revizie"      "%format"    2.5))
    (setq cel (list (+ x0 (nth 0 c)) (+ y0 (nth 1 c))))
    (dt:pl-in blk (list cel (dt:xy cel (nth 2 c) 0) (dt:xy cel (nth 2 c) (nth 3 c)) (dt:xy cel 0 (nth 3 c))) "Z-CARTUS" T)
    (dt:text-in blk (dt:xy cel 1.2 (- (nth 3 c) 1.2)) 1.8 (nth 4 c) "Z-CARTUS-TEXT" 'sus-stanga 0)
    (setq val (cond ((= (nth 5 c) "%scara") (strcat "1:" (itoa scara)))
                    ((= (nth 5 c) "%format") (strcat fmt " / " (if (= (dt:camp campuri "revizie") "") "rev. 0" (dt:camp campuri "revizie"))))
                    (T (dt:camp campuri (nth 5 c)))))
    ;; textul se micsoreaza (treptele ISO 3098) pana incape in casuta
    (setq hv (nth 6 c))
    (while (and (> hv 1.8) (> (* 0.75 hv (strlen val)) (- (nth 2 c) 4.0)))
      (setq hv (cond ((> hv 3.5) 3.5) ((> hv 2.5) 2.5) (T 1.8))))
    (dt:text-in blk (dt:xy cel 2.0 (- (/ (nth 3 c) 2.0) 1.0)) hv val "Z-CARTUS-TEXT" 'stanga-mijloc 0))
  ;; zona de desen: deasupra cartusului
  (setq ax0 25.0 ax1 (- W 15.0) ay0 (+ y0 40 5.0) ay1 (- H 15.0))
  (setq pw (/ (* dt:*mm-unitate* (- (car pmax) (car pmin))) scara) ph (/ (* dt:*mm-unitate* (- (cadr pmax) (cadr pmin))) scara))
  (if (or (> pw (- ax1 ax0)) (> ph (- ay1 ay0)))
    (dt:avertizare (strcat "desenul (" (dt:nr pw 0) "x" (dt:nr ph 0) " mm) nu incape pe " fmt
                           " la 1:" (itoa scara) " - alege format mai mare sau scara mai mica")))
  (setq vw (min (+ pw 10) (- ax1 ax0)) vh (min (+ ph 10) (- ay1 ay0))
        cx (/ (+ ax0 ax1) 2.0) cy (/ (+ ay0 ay1) 2.0))
  (setq vp (vla-addpviewport blk (vlax-3d-point cx cy 0.0) vw vh))
  (vla-put-layer vp "Z-VIEWPORT")
  (vla-display vp :vlax-true)
  (vla-put-mspace doc :vlax-true)
  (vla-put-activepviewport doc vp)
  (vla-zoomcenter acad (dt:pt (dt:mij pmin pmax)) (/ (* vh scara) dt:*mm-unitate*))
  (vla-put-mspace doc :vlax-false)
  (vla-put-customscale vp (/ dt:*mm-unitate* scara))
  (vla-put-displaylocked vp :vlax-true)
  (vla-zoomextents acad)
  (dt:log (strcat "plansa " nume ": " fmt " la 1:" (itoa scara)))
  lay)

;;; ------------------------------------------------------- salvare / export
(defun dt:salveaza (cale / r)
  (setq r (vl-catch-all-apply 'vla-saveas (list (dt:doc) cale)))
  (if (vl-catch-all-error-p r)
    (dt:log (strcat "EROARE salvare (fisier deschis in alt desen?): " (vl-catch-all-error-message r)))
    (dt:log (strcat "salvat: " cale))))

(defun dt:pdf (cale / bg r)
  (setq bg (getvar "BACKGROUNDPLOT"))
  (setvar "BACKGROUNDPLOT" 0)
  (setq r (vl-catch-all-apply 'vla-plottofile (list (vla-get-plot (dt:doc)) cale "DWG To PDF.pc3")))
  (setvar "BACKGROUNDPLOT" bg)
  (if (vl-catch-all-error-p r)
    (dt:log (strcat "EROARE PDF: " (vl-catch-all-error-message r)))
    (dt:log (strcat "pdf: " cale))))

;; ploteaza fiecare layout in <baza>_<nume layout>.pdf
(defun dt:pdf-toate (baza / nume)
  (setq nume nil)
  (vlax-for l (vla-get-layouts (dt:doc))
    (if (and (/= (strcase (vla-get-name l)) "MODEL")
             (> (vla-get-count (vla-get-block l)) 1))
      (setq nume (cons (list (vla-get-taborder l) (vla-get-name l)) nume))))
  (foreach n (vl-sort nume '(lambda (a b) (< (car a) (car b))))
    (setvar "CTAB" (cadr n))
    (dt:pdf (strcat baza "_" (vl-string-translate " " "_" (cadr n)) ".pdf"))))

;;; ------------------------------------------------------------- verificare
(defun dt:verifica (/ n0 ncul nlw nst ndim tip res)
  (setq n0 0 ncul 0 nlw 0 nst 0 ndim 0)
  (vlax-for o (dt:ms)
    (setq tip (vla-get-objectname o))
    (if (= (strcase (vla-get-layer o)) "0") (setq n0 (1+ n0)))
    (if (/= (vla-get-color o) 256) (setq ncul (1+ ncul)))
    (if (/= (vla-get-lineweight o) -1) (setq nlw (1+ nlw)))
    (if (and (member tip '("AcDbText" "AcDbMText")) (/= (strcase (vla-get-stylename o)) "DT-ISO"))
      (setq nst (1+ nst)))
    (if (and (wcmatch tip "AcDb*Dimension") (not (wcmatch (strcase (vla-get-stylename o)) "DT-*")))
      (setq ndim (1+ ndim))))
  (setq res (list "VERIFICARE:"))
  (setq res (append res (list (strcat "  obiecte pe stratul 0: " (itoa n0) (if (> n0 0) "  <-- de mutat pe straturi DT" "")))))
  (setq res (append res (list (strcat "  culoare diferita de ByLayer: " (itoa ncul)))))
  (setq res (append res (list (strcat "  grosime diferita de ByLayer: " (itoa nlw)))))
  (setq res (append res (list (strcat "  texte fara stil DT-ISO: " (itoa nst)))))
  (setq res (append res (list (strcat "  cote fara stil DT-*: " (itoa ndim)))))
  (setq res (append res (list (strcat "  avertizari: " (itoa (length dt:*avertizari*))))))
  res)

;;; ruleaza functia de desen cu protectie la erori si raport
(defun dt:executa (fn / old r)
  (setq old (mapcar 'getvar '("OSMODE" "CMDECHO" "CLAYER")))
  (setvar "OSMODE" 0)
  (setvar "CMDECHO" 0)
  (setq dt:*avertizari* nil dt:*terminat* nil dt:*err-vechi* *error*)
  ;; *error* prinde si erorile aparute dupa (command ...), pe care
  ;; vl-catch-all-apply nu le raporteaza; dt:*terminat* confirma ca desenul a ajuns la final
  (setq *error* (lambda (m) (dt:log (strcat "EROARE: " m)) (setq *error* dt:*err-vechi*)))
  (setq r (vl-catch-all-apply '(lambda () (apply fn nil) (setq dt:*terminat* T)) nil))
  (setq *error* dt:*err-vechi*)
  (setvar "OSMODE" (nth 0 old))
  (setvar "CMDECHO" (nth 1 old))
  (cond ((vl-catch-all-error-p r) (dt:log (strcat "EROARE: " (vl-catch-all-error-message r))))
        ((not dt:*terminat*) (dt:log "EROARE: desenul s-a oprit inainte de final (vezi mesajul de mai sus / linia de comanda)"))
        (T (dt:log "OK: desen executat")))
  (foreach m (dt:verifica) (dt:log m))
  (vla-regen (dt:doc) 1)
  (princ))

(princ "\n[DT] dt-lib incarcat.")
(princ)
