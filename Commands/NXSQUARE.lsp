; Run POL exactly as if the user entered 4 at the side-count prompt.
(defun c:NXSQUARE ()
 (command "_.POLYGON" 4)
 (while (= 1 (logand 1 (getvar "CMDACTIVE")))
  (command pause))
 (princ))
(princ)
