;;; TERRAVEX NON-OVERLAP DRAWING UPGRADE
;;; Command: TVXSEPARATE
;;; Purpose:
;;;   Package separately selected design groups into uniquely named blocks,
;;;   then arrange those blocks side-by-side with a user-defined clearance.
;;;   Original entity layers are retained inside each block.
;;;   This is a manual grouping tool: select one complete design group per pass.
;;;
;;; Compatibility: AutoCAD with Visual LISP / ActiveX support (Windows).
;;; Recommended workflow: SAVEAS a working copy before running this command.

(vl-load-com)

(defun tvx:unique-block-name (n / base name i)
  (setq base (strcat "TVX_DESIGN_SET_" (if (< n 10) "0" "") (itoa n)))
  (setq name base
        i 1)
  (while (tblsearch "BLOCK" name)
    (setq name (strcat base "_" (itoa i))
          i (1+ i)))
  name
)

(defun tvx:point3 (x y z)
  (list x y z)
)

(defun tvx:get-extents (ss / i en obj mn mx lo hi pmin pmax)
  (setq i 0
        lo nil
        hi nil)
  (while (< i (sslength ss))
    (setq en (ssname ss i)
          obj (vlax-ename->vla-object en))
    (if (not (vl-catch-all-error-p
               (vl-catch-all-apply
                 'vla-getboundingbox
                 (list obj 'mn 'mx))))
      (progn
        (setq pmin (vlax-safearray->list mn)
              pmax (vlax-safearray->list mx))
        (if (null lo)
          (setq lo pmin hi pmax)
          (setq lo (mapcar 'min lo pmin)
                hi (mapcar 'max hi pmax)))))
    (setq i (1+ i)))
  (if (and lo hi)
    (list lo hi)
    nil)
)

(defun tvx:ensure-layer (doc lname / layers lay)
  (setq layers (vla-get-Layers doc))
  (if (tblsearch "LAYER" lname)
    (setq lay (vla-Item layers lname))
    (setq lay (vla-Add layers lname)))
  lay
)

(defun c:TVXSEPARATE (/ acad doc gap ss ext lo hi width base target
                        idx bname ref layout-layer first-x row-y next-x
                        made)
  (vl-load-com)
  (setq acad (vlax-get-acad-object)
        doc  (vla-get-ActiveDocument acad))
  (prompt "\nTERRAVEX: Non-overlap drawing organizer")
  (prompt "\nSave a working copy first. Select each complete design group separately.")
  (setq gap (getdist "\nMinimum clear gap between design groups <1000>: "))
  (if (null gap) (setq gap 1000.0))
  (if (< gap 0.0) (setq gap 1000.0))
  (setq idx 1
        made 0
        next-x nil
        row-y nil
        first-x nil)
  (while (setq ss (ssget))
    (setq ext (tvx:get-extents ss))
    (if (null ext)
      (prompt "\nCould not calculate the selected group's extents; group skipped.")
      (progn
        (setq lo (car ext)
              hi (cadr ext)
              width (- (car hi) (car lo))
              base (tvx:point3 (car lo) (cadr lo) (caddr lo))
              bname (tvx:unique-block-name idx))
        (if (null first-x)
          (setq first-x (car lo)
                row-y (cadr lo)
                target base)
          (setq target (tvx:point3 next-x row-y (caddr lo))))
        ;; Create a block from exactly the selected group.
        ;; AutoCAD replaces the selected geometry with one block reference.
        (command "_.-BLOCK" bname base ss "")
        (setq ref (entlast))
        (if (and ref (= (cdr (assoc 0 (entget ref))) "INSERT"))
          (progn
            ;; Move the newly created block reference to its non-overlapping slot.
            (if (not (equal base target 1e-8))
              (command "_.MOVE" ref "" base target))
            (setq layout-layer (strcat "TVX_LAYOUT_REF_" (if (< idx 10) "0" "") (itoa idx)))
            (tvx:ensure-layer doc layout-layer)
            (vla-put-Layer (vlax-ename->vla-object (entlast)) layout-layer)
            (setq next-x (+ (car target) width gap)
                  idx (1+ idx)
                  made (1+ made))
            (prompt (strcat "\nCreated and placed: " bname)))
          (prompt "\nBlock creation could not be confirmed. Stop and inspect the drawing.")))))
  (if (> made 0)
    (progn
      (command "_.REGEN")
      (prompt (strcat "\nCompleted. " (itoa made) " design group(s) arranged without overlap.")))
    (prompt "\nNo design groups were processed."))
  (princ)
)

(princ "\nTERRAVEX upgrade loaded. Type TVXSEPARATE to organize selected design groups.")
(princ)
