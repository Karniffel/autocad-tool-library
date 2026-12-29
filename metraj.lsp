;; https://github.com/Karniffel
;; Seçilen çizgi, yay ve polyline'ların toplam uzunluğunu hesaplar.
;; Layer bazında döküm verir. Daireler ayrı gösterilir, toplama katılmaz.
(vl-load-com)

(defun c:TOP (/ birim kat sset i ent tip boy topdog topyay toppol topdiger topdai toplam atlanan katman kayit liste mn mx z1 z2 zsay egik zsec)
  (initget "MM CM M")
  (setq birim (getkword "\nÇizim birimi [MM/CM/M] <MM>: "))
  (setq kat (cond ((= birim "M") 1.0)
                  ((= birim "CM") 0.01)
                  (T 0.001)))

  (prompt "\nUzunlukları toplanacak objeleri seçiniz.")
  (setq sset (ssget '((0 . "LINE,ARC,CIRCLE,LWPOLYLINE,POLYLINE,SPLINE,ELLIPSE"))))

  (if sset
    (progn
      (setq i 0 topdog 0.0 topyay 0.0 toppol 0.0 topdiger 0.0 topdai 0.0 atlanan 0 liste nil zsay 0 egik 0 zsec (ssadd))
      (repeat (sslength sset)
        (setq ent (ssname sset i)
              tip (cdr (assoc 0 (entget ent)))
              boy (vl-catch-all-apply
                    '(lambda ()
                       (vlax-curve-getDistAtParam ent (vlax-curve-getEndParam ent)))))
        (if (or (vl-catch-all-error-p boy) (null boy))
          (setq atlanan (1+ atlanan))
          (cond
            ((= tip "LINE") (setq topdog (+ topdog boy)))
            ((= tip "ARC") (setq topyay (+ topyay boy)))
            ((= tip "CIRCLE") (setq topdai (+ topdai boy)))
            ((wcmatch tip "*POLYLINE") (setq toppol (+ toppol boy)))
            (T (setq topdiger (+ topdiger boy)))
          )
        )
        ;; layer toplamı (daire ve ölçülemeyenler hariç)
        (if (and (numberp boy) (/= tip "CIRCLE"))
          (progn
            (setq katman (cdr (assoc 8 (entget ent)))
                  kayit (assoc katman liste))
            (if kayit
              (setq liste (subst (cons katman (+ (cdr kayit) boy)) kayit liste))
              (setq liste (cons (cons katman boy) liste))
            )
          )
        )
        ;; Z kontrolü (toplama giren objeler)
        (if (and (numberp boy) (/= tip "CIRCLE")
                 (not (vl-catch-all-error-p
                        (vl-catch-all-apply 'vla-getboundingbox
                          (list (vlax-ename->vla-object ent) 'mn 'mx)))))
          (progn
            (setq z1 (caddr (vlax-safearray->list mn))
                  z2 (caddr (vlax-safearray->list mx)))
            (if (or (> (abs z1) 0.0001) (> (abs z2) 0.0001))
              (progn
                (setq zsay (1+ zsay))
                (ssadd ent zsec)
                (if (> (abs (- z2 z1)) 0.0001) (setq egik (1+ egik)))
              )
            )
          )
        )
        (setq i (1+ i))
      )
      (setq toplam (+ topdog topyay toppol topdiger))
      (princ "\n--- LAYER BAZINDA ---")
      (foreach katman (acad_strlsort (mapcar 'car liste))
        (princ (strcat "\n" katman " : " (rtos (* kat (cdr (assoc katman liste))) 2 2) " m"))
      )
      (princ "\n--- TÜR BAZINDA ---")
      (princ (strcat "\nDoğrular      : " (rtos (* kat topdog) 2 2) " m"
                     "\nYaylar        : " (rtos (* kat topyay) 2 2) " m"
                     "\nPolyline      : " (rtos (* kat toppol) 2 2) " m"
                     "\nSpline/Elips  : " (rtos (* kat topdiger) 2 2) " m"
                     "\nTOPLAM        : " (rtos (* kat toplam) 2 2) " m"
                     "\nDaire çevresi (toplama dahil değil): " (rtos (* kat topdai) 2 2) " m"))
      (if (> zsay 0)
        (progn
          (princ (strcat "\n*** UYARI: " (itoa zsay) " objede Z değeri 0 değil. ***"
                         "\n    Bunların " (itoa egik) " tanesi eğimli/düşey (boyu plandakinden uzun olabilir)."
                         "\n    Bu objeler çizimde seçili bırakıldı, kontrol ediniz."))
          (sssetfirst nil zsec)
        )
      )
      (if (> atlanan 0)
        (princ (strcat "\nUYARI: " (itoa atlanan) " obje ölçülemedi.")))
    )
    (princ "\nBir şey seçilmedi.")
  )
  (princ)
)

(princ "\nhttps://github.com/Karniffel")
(princ "\nmetraj.lsp yüklendi. TOP komutu ile çalıştırınız.")
(princ)
