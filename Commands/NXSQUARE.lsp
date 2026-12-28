; Delegate the radius preview and UCS handling to AutoCAD's four-sided polygon.
(defun c:NXSQUARE (/ center size)
 (if (setq center (getpoint "\nSquare center: "))
  (progn
   (initget 70 "Corner Midpoint")
   (setq size (getdist center "\nSide length or [Corner/Midpoint]: "))
   (cond
    ((numberp size)
     (command "_.POLYGON" 4 "_non" center "_Circumscribed" (/ size 2.0)))
    ((eq size "Corner")
     (command "_.POLYGON" 4 "_non" center "_Inscribed" pause))
    ((eq size "Midpoint")
     (command "_.POLYGON" 4 "_non" center "_Circumscribed" pause)))))
 (princ))
(princ)
