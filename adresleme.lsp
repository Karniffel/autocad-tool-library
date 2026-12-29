;; https://github.com/Karniffel
;; Cihaz bloklarına tıklama sırasıyla loop adresi verir: L1-01, L1-02 ...
;; Komutlar: ADR (adresle), ADRSIL (seçilenlerin adresini sil)
(vl-load-com)

;; Bloğa kayıtlı adres, yoksa nil
(defun adr:oku (ent / x)
  (setq x (assoc -3 (entget ent '("ES_ADRES"))))
  (if x (cdr (assoc 1000 (cdr (cadr x)))))
)

;; Blokta ADRES etiketli attribute varsa değerini yazar, yoksa nil döner
(defun adr:att (ent deger / a d bulundu)
  (if (= (cdr (assoc 66 (entget ent))) 1)
    (progn
      (setq a (entnext ent))
      (while (and a (= (cdr (assoc 0 (setq d (entget a)))) "ATTRIB"))
        (if (= (strcase (cdr (assoc 2 d))) "ADRES")
          (progn
            (entmod (subst (cons 1 deger) (assoc 1 d) d))
            (entupd ent)
            (setq bulundu T)
          )
        )
        (setq a (entnext a))
      )
    )
  )
  bulundu
)

(defun adr:yaz (ent adres h / p)
  (if (not (adr:att ent adres))
    (progn
      (setq p (trans (cdr (assoc 10 (entget ent))) ent 0)
            p (list (+ (car p) h) (+ (cadr p) h) (caddr p)))
      (entmake (list '(0 . "TEXT") '(8 . "ADRES-ETIKET")
                     (cons 10 p) (cons 40 h) (cons 1 adres)
                     (list -3 (list "ES_ADRES" (cons 1000 (cdr (assoc 5 (entget ent)))))))))
  )
  (entmod (append (entget ent)
                  (list (list -3 (list "ES_ADRES" (cons 1000 adres))))))
)

(defun adr:sil (ent / el ss i t1)
  (setq el (cdr (assoc 5 (entget ent))))
  (adr:att ent "")
  ;; bu bloğa ait etiket yazısını sil
  (if (setq ss (ssget "_X" '((0 . "TEXT") (-3 ("ES_ADRES")))))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq t1 (ssname ss i) i (1+ i))
        (if (= (adr:oku t1) el) (entdel t1))
      )
    )
  )
  (entmod (append (entget ent) '((-3 ("ES_ADRES")))))
)

(defun c:ADR (/ loop no h sec ent adres liste devam eski)
  (regapp "ES_ADRES")
  (initget 6)
  (setq loop (cond ((getint "\nLoop numarası <1>: ")) (1)))
  (initget 6)
  (setq no (cond ((getint "\nBaşlangıç adresi <1>: ")) (1)))
  (if (null adr:h) (setq adr:h (getvar "TEXTSIZE")))
  (initget 6)
  (if (setq h (getdist (strcat "\nYazı yüksekliği (çizim birimi) <" (rtos adr:h 2 2) ">: ")))
    (setq adr:h h))

  (setq devam T liste nil)
  (while devam
    (setq adres (strcat "L" (itoa loop) "-" (if (< no 10) "0" "") (itoa no)))
    (setvar "ERRNO" 0)
    (initget "Geri")
    (setq sec (entsel (strcat "\n" adres " için cihazı tıklayın [Geri] <bitir>: ")))
    (cond
      ((= sec "Geri")
        (if liste
          (progn (adr:sil (car liste)) (setq liste (cdr liste) no (1- no)))
          (princ "\nGeri alınacak adres yok.")))
      (sec
        (setq ent (car sec))
        (cond
          ((/= (cdr (assoc 0 (entget ent))) "INSERT")
            (princ "\nBu bir blok değil."))
          ((setq eski (adr:oku ent))
            (princ (strcat "\nBu cihaz zaten adresli: " eski)))
          (T
            (adr:yaz ent adres adr:h)
            (setq liste (cons ent liste) no (1+ no)))
        ))
      ((= (getvar "ERRNO") 7) (princ "\nBoşa tıklandı."))
      (T (setq devam nil))
    )
  )
  (princ (strcat "\n" (itoa (length liste)) " cihaz adreslendi."))
  (princ)
)

(defun c:ADRSIL (/ ss i ent say)
  (regapp "ES_ADRES")
  (prompt "\nAdresi silinecek cihazları seçiniz.")
  (setq say 0)
  (if (setq ss (ssget '((0 . "INSERT") (-3 ("ES_ADRES")))))
    (progn
      (setq i 0)
      (repeat (sslength ss)
        (setq ent (ssname ss i) i (1+ i))
        (adr:sil ent)
        (setq say (1+ say))
      )
    )
  )
  (princ (strcat "\n" (itoa say) " cihazın adresi silindi."))
  (princ)
)

(princ "\nhttps://github.com/Karniffel")
(princ "\nadresleme.lsp yüklendi. Komutlar: ADR, ADRSIL")
(princ)
