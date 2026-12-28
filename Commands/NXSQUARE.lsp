; Full sizes in drawing units. LINE makes four independent edges in one undo step.
(defun c:NXSQUARE (/ center len wid dx dy)
 (if (setq center (getpoint "\nSquare or rectangle center: "))
  (progn
   (initget 71)
   (setq len (getdist center "\nFull length (X): "))
   (initget 70)
   (setq wid (getdist center (strcat "\nFull width (Y) <square: " (rtos len) ">: "))
         dx (/ len 2.0)
         dy (/ (if wid wid len) 2.0))
   (command "_.LINE"
    "_non" (mapcar '+ center (list (- dx) (- dy) 0.0))
    "_non" (mapcar '+ center (list dx (- dy) 0.0))
    "_non" (mapcar '+ center (list dx dy 0.0))
    "_non" (mapcar '+ center (list (- dx) dy 0.0))
    "_Close")))
 (princ))
(princ)
