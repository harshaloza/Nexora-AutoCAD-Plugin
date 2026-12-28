; Find outline problems before leads, preview or export. Never edits geometry.
(vl-load-com)
; Limits in drawing units. N and G join ends within nck:join.
(setq nck:join 1e-5 nck:gap 0.5 nck:tiny 0.01 nck:copy 0.001)

(defun nck:colour (d / rgb)
 (if (and (not (assoc 420 d)) (= 256 (cond ((cdr (assoc 62 d))) (256))))
  (setq d (entget (tblobjname "LAYER" (cdr (assoc 8 d))))))
 (if (setq rgb (cdr (assoc 420 d)))
  (cdr (assoc rgb '((16776960 . 2) (16711935 . 6))))
  (abs (cond ((cdr (assoc 62 d))) (0)))))
(defun nck:visible (d / layer)
 (setq layer (tblsearch "LAYER" (cdr (assoc 8 d))))
 (and (> (cdr (assoc 62 layer)) 0) (zerop (logand 1 (cdr (assoc 70 layer))))
      (/= 1 (cdr (assoc 60 d)))
      ; Skip polygon and polyface meshes.
      (not (and (= "POLYLINE" (cdr (assoc 0 d))) (/= 0 (logand 80 (cdr (assoc 70 d))))))))

; N, G and K leave their path open on purpose. The path returns to its second
; vertex, or extends the last segment by 0.5 along the line or arc.
(defun nck:lead (e a b ep len / entry)
 (and (> ep 2.5)
      (> (distance a b) nck:gap)
      (setq entry (vlax-curve-getPointAtParam e 1.0))
      (or (<= (distance b entry) nck:join)
          (and (> (- len (vlax-curve-getDistAtParam e (1- ep))) 0.5)
               (<= (distance entry (vlax-curve-getPointAtDist e (- len 0.5))) nck:join)))))

; Record: x y z of the box center, id, entity, length, closed, start, end,
; colour, joined lead, tiny segment count, first tiny point, smallest length.
(defun nck:measure (e id / d ep len a b lo hi k s prev step count spot small)
 (setq d (entget e) ep (vlax-curve-getEndParam e)
       len (vlax-curve-getDistAtParam e ep)
       a (vlax-curve-getStartPoint e) b (vlax-curve-getEndPoint e) count 0)
 (vla-GetBoundingBox (vlax-ename->vla-object e) 'lo 'hi)
 (setq lo (vlax-safearray->list lo) hi (vlax-safearray->list hi))
 (if (member (cdr (assoc 0 d)) '("LWPOLYLINE" "POLYLINE"))
  (progn
   (setq k 0 prev 0.0)
   (while (< k (fix (+ ep 0.5)))
    (setq k (1+ k) s (vlax-curve-getDistAtParam e (float k)) step (- s prev))
    (if (< step nck:tiny)
     (progn
      (if (not spot) (setq spot (vlax-curve-getPointAtParam e (float k))))
      (if (or (not small) (< step small)) (setq small step))
      (setq count (1+ count))))
    (setq prev s)))
  (if (< len nck:tiny) (setq count 1 spot a small len)))
 (append (mapcar '(lambda (x y) (/ (+ x y) 2.0)) lo hi)
  (list id e len (if (vlax-curve-isClosed e) T) a b (nck:colour d)
        (and (member (cdr (assoc 0 d)) '("LWPOLYLINE" "POLYLINE"))
             (not (vlax-curve-isClosed e)) (nck:lead e a b ep len))
        count spot small)))

; Sort by X so each point only meets its neighbours. The id keeps ties distinct.
(defun nck:sort (rows)
 (vl-sort rows '(lambda (p q) (if (= (car p) (car q)) (< (nth 3 p) (nth 3 q)) (< (car p) (car q))))))
(defun nck:xyz (row) (list (car row) (cadr row) (caddr row)))
; Rows within lim of row. Rows must be in sweep order moving away from row.
(defun nck:near (row rows lim / out)
 (while (and rows (<= (abs (- (car (car rows)) (car row))) lim))
  (if (<= (distance (nck:xyz row) (nck:xyz (car rows))) lim) (setq out (cons (car rows) out)))
  (setq rows (cdr rows)))
 out)

(defun nck:same (r q / tol len e)
 (setq len (nth 5 r) tol (min nck:copy (* 0.01 len)) e (nth 4 q))
 (and (equal len (nth 5 q) tol)
      (not (vl-some
       '(lambda (p) (not (and p (<= (distance p (vlax-curve-getClosestPointTo e p)) tol))))
       (append (list (nth 7 r) (nth 8 r))
        (mapcar '(lambda (f) (vlax-curve-getPointAtDist (nth 4 r) (* f len))) '(0.17 0.39 0.61 0.83)))))))

; Issue: kind, WCS point, view height, message, entities to select.
(defun nck:copies (recs / rows r q dead out)
 (setq rows (nck:sort recs))
 (while rows
  (setq r (car rows) rows (cdr rows))
  (if (and (> (nth 5 r) nck:join) (not (member (nth 3 r) dead)))
   (foreach q (nck:near r rows (* 2.0 nck:copy))
    (if (and (not (member (nth 3 q) dead)) (nck:same r q))
     (setq dead (cons (nth 3 q) dead)
           out (cons (list 'copy (vlax-curve-getPointAtDist (nth 4 q) (* 0.5 (nth 5 q)))
                       (max 1.0 (* 1.5 (nth 5 q))) "Duplicate curve on top of another" (list (nth 4 q))) out))))))
 (cons dead out))

(defun nck:joints (recs / id r ends back row touch loose out mate pairs other d size)
 (setq id 0)
 (foreach r recs
  (if (and (not (nth 6 r)) (not (nth 10 r)) (> (nth 5 r) nck:join))
   (setq ends (cons (append (nth 7 r) (list id (nth 4 r) (nth 5 r)))
               (cons (append (nth 8 r) (list (1+ id) (nth 4 r) (nth 5 r))) ends))
         id (+ id 2))))
 (setq ends (nck:sort ends))
 (while ends
  (setq row (car ends) ends (cdr ends)
        touch (nck:near row back nck:join) d (nck:near row ends nck:join))
  (cond
   ((and (not touch) (not d)) (setq loose (cons row loose)))
   ; Report a branch once, from the first end reached.
   ((and (not touch) (cdr d))
    (setq out (cons (list 'branch (nck:xyz row) (max 1.0 (min 50.0 (nth 5 row)))
                (strcat "Branch: " (itoa (1+ (length d))) " ends meet here")
                (cons (nth 4 row) (mapcar '(lambda (x) (nth 4 x)) d))) out))))
  (setq back (cons row back)))
 ; Pair each loose end with its nearest neighbour when the choice is mutual.
 (setq ends (reverse loose) back nil)
 (while ends
  (setq row (car ends) ends (cdr ends) mate nil)
  (foreach other (append (nck:near row back nck:gap) (nck:near row ends nck:gap))
   (setq d (distance (nck:xyz row) (nck:xyz other)))
   (if (and (or (not (eq (nth 4 row) (nth 4 other))) (> (nth 5 row) (* 3.0 d)))
            (or (not mate) (< d (car mate))))
    (setq mate (list d (nth 3 other) other))))
  (setq pairs (cons (cons (nth 3 row) (cons row mate)) pairs) back (cons row back)))
 (foreach row pairs
  (setq r (cadr row) mate (cddr row))
  (if (and mate (= (car row) (cadr (cddr (assoc (cadr mate) pairs)))))
   ; Both ends hold the same pair. Report it from the lower id.
   (if (< (car row) (cadr mate))
    (setq size (car mate) other (caddr mate)
          out (cons (list 'gap (mapcar '(lambda (x y) (/ (+ x y) 2.0)) (nck:xyz r) (nck:xyz other))
                      (max 0.05 (* 20.0 size)) (strcat "Gap of " (rtos size 2 5))
                      (if (eq (nth 4 r) (nth 4 other)) (list (nth 4 r)) (list (nth 4 r) (nth 4 other)))) out)))
   (setq out (cons (list 'open (nck:xyz r) (max 1.0 (min 50.0 (nth 5 r)))
               "Open end: nothing joins here" (list (nth 4 r))) out))))
 out)

(defun nck:short (recs / r out)
 (foreach r recs
  (if (> (nth 11 r) 0)
   (setq out (cons (list 'tiny (nth 12 r) 0.5
               (strcat "Tiny segment of " (rtos (nth 13 r) 2 5)
                (if (> (nth 11 r) 1) (strcat ", smallest of " (itoa (nth 11 r)) " in this polyline") ""))
               (list (nth 4 r))) out))))
 out)

; Yellow top and magenta bottom profiles may share edges. Check them apart.
(defun nck:analyse (recs / split groups group found out)
 (setq split (and (vl-some '(lambda (r) (= 2 (nth 9 r))) recs)
                  (vl-some '(lambda (r) (= 6 (nth 9 r))) recs))
       groups (if split
               (list (vl-remove-if '(lambda (r) (= 6 (nth 9 r))) recs)
                     (vl-remove-if-not '(lambda (r) (= 6 (nth 9 r))) recs))
               (list recs)))
 (foreach group groups
  (setq found (nck:copies group)
        out (append out (cdr found)
             (nck:joints (vl-remove-if '(lambda (r) (member (nth 3 r) (car found))) group)))))
 (setq out (append out (nck:short recs)))
 (apply 'append
  (mapcar '(lambda (kind) (vl-remove-if-not '(lambda (x) (eq kind (car x))) out))
          '(gap open branch copy tiny))))

(defun nck:mark (pt size col / p x y row)
 (setq p (trans pt 0 1) x (car p) y (cadr p))
 (foreach row (list (list (- size) (- size) size size) (list (- size) size size (- size)))
  (grdraw (list (+ x (car row)) (+ y (cadr row))) (list (+ x (caddr row)) (+ y (cadddr row))) col)))
(defun nck:box (pt size col / p x y row)
 (setq p (trans pt 0 1) x (car p) y (cadr p))
 (foreach row (list (list -1 -1 1 -1) (list 1 -1 1 1) (list 1 1 -1 1) (list -1 1 -1 -1))
  (grdraw (list (+ x (* size (car row))) (+ y (* size (cadr row))))
          (list (+ x (* size (caddr row))) (+ y (* size (cadddr row)))) col)))
(defun nck:show (issues n / item app size x)
 (setq item (nth n issues) app (vlax-get-acad-object))
 (vla-ZoomCenter app (vlax-3d-point (cadr item)) (caddr item))
 ; Regenerate so arcs are smooth enough to judge a small gap.
 (vla-Regen (vla-get-ActiveDocument app) 0)
 (setq size (/ (caddr item) 60.0))
 (foreach x issues (nck:mark (cadr x) size 1))
 (nck:box (cadr item) (* 3.0 size) 4)
 (prompt (strcat "\n" (itoa (1+ n)) " of " (itoa (length issues)) ": " (cadddr item))))
(defun nck:count (issues kind)
 (itoa (length (vl-remove-if-not '(lambda (x) (eq kind (car x))) issues))))

(defun c:NXCHECK (/ *error* filter ss i e rec recs skipped leads issues n key picked)
 (defun *error* (msg)
  (redraw)
  (if (not (member (strcase msg) '("FUNCTION CANCELLED" "QUIT / EXIT ABORT" "CONSOLE BREAK")))
   (princ (strcat "\nProfile Check: " msg)))
  (princ))
 (setq filter '((0 . "LINE,ARC,CIRCLE,ELLIPSE,SPLINE,LWPOLYLINE,POLYLINE"))
       ss (if (ssget "_I") (ssget "_I" filter)
           (progn
            (prompt "\nSelect profiles to check, or press Enter for all curves in this space: ")
            (cond ((ssget filter))
                  ((ssget "_X" (append filter (list (cons 410 (if (= 1 (getvar "CVPORT")) (getvar "CTAB") "Model"))))))))))
 (if (not ss)
  (prompt "\nNo curves to check.")
  (progn
   (sssetfirst nil nil)
   (setq i 0 skipped 0 leads 0)
   (repeat (sslength ss)
    (setq e (ssname ss i) i (1+ i))
    (if (nck:visible (entget e))
     (progn
      (setq rec (vl-catch-all-apply 'nck:measure (list e i)))
      (if (vl-catch-all-error-p rec) (setq skipped (1+ skipped))
       (progn (if (nth 10 rec) (setq leads (1+ leads))) (setq recs (cons rec recs)))))))
   (setq issues (nck:analyse recs))
   (prompt (strcat "\nProfile Check: " (itoa (length recs)) " curves checked."
            "  Gaps: " (nck:count issues 'gap) "  Open ends: " (nck:count issues 'open)
            "  Branches: " (nck:count issues 'branch) "  Duplicates: " (nck:count issues 'copy)
            "  Tiny segments: " (nck:count issues 'tiny)))
   (if (> leads 0) (prompt (strcat "\nJoined lead paths accepted as complete: " (itoa leads))))
   (if (> skipped 0) (prompt (strcat "\nCurves that could not be read: " (itoa skipped))))
   (if (not issues)
    (if recs (prompt "\nNo problems found."))
    (progn
     (setq n 0 key "Next")
     (while (/= key "eXit")
      (nck:show issues n)
      (initget "Next Previous Select eXit")
      (setq key (cond ((getkword "\nProblem [Next/Previous/Select/eXit] <Next>: ")) ("Next")))
      (cond
       ((= key "Next") (setq n (rem (1+ n) (length issues))))
       ((= key "Previous") (setq n (rem (+ n (1- (length issues))) (length issues))))
       ((= key "Select")
        (setq picked (ssadd))
        (foreach e (nth 4 (nth n issues)) (ssadd e picked))
        (setq key "eXit"))))
     (redraw)
     (if picked
      (progn (sssetfirst nil picked)
             (prompt "\nThe curves at this problem are selected.")))))))
 (princ))
(princ)
