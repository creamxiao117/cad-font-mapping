;; ============================================
;; Universal Font Mapper - 万能字体替代
;; All missing fonts -> hztxt.shx
;; ============================================

;; Step 1: Set FONTALT to hztxt.shx
;; This is AutoCAD's universal fallback font mechanism
(setvar "FONTALT" "hztxt.shx")

;; Step 2: FontFix command - fix all text styles
(defun c:FontFix (/ doc styles count i styleObj styleName)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (setq styles (vla-get-TextStyles doc))
  (setq count (vla-get-Count styles))
  (princ (strcat "\nScanning " (itoa count) " text styles...\n"))
  (setq i 0)
  (while (< i count)
    (setq styleObj (vla-Item styles i))
    (setq styleName (vla-get-Name styleObj))
    (princ (strcat "  Style " (itoa i) ": " styleName " -> hztxt.shx\n"))
    (vla-put-FontFile styleObj "hztxt.shx")
    (setq i (1+ i))
  )
  (princ (strcat "\nFixed " (itoa count) " text styles to hztxt.shx\n"))
  (princ "Run REGEN to refresh display\n")
  (princ)
)

;; Auto execute
(princ "\n========================================")
(princ "\n  Font Auto-Fix Enabled")
(princ "\n  FONTALT = hztxt.shx")
(princ "\n  Missing fonts will auto-use hztxt.shx")
(princ "\n  Manual fix: type FontFix command")
(princ "\n========================================")
(princ)