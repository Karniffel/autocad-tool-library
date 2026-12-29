# autocad-tool-library

Proje mühendisliğinde kullandığım AutoCAD LISP araçları

## Araçlar

| Dosya | Komut | Ne yapar |
|---|---|---|
| `adresleme.lsp` | `ADR` | Seçtiğiniz hattaki cihaz bloklarına tıklama sırasıyla adres verir (L1-01, L1-02 …). `G` ile son adres geri alınır. |
| `adresleme.lsp` | `ADRSIL` | Seçilen cihazların adresini ve adres yazısını siler. |
| `metraj.lsp` | `TOP` | Seçilen çizgi, yay, polyline, spline ve elipslerin toplam uzunluğunu layer ve tür bazında metre olarak verir. |

## Kurulum

1. `.lsp` dosyalarını indirin.
2. AutoCAD'de `APPLOAD` yazın, dosyayı seçip **Load** deyin veya .lsp dosyalarını projenize sürükleyip bırakın.
3. İlgili komutu yazın.

## Notlar

- `ADR`: Blokta `ADRES` etiketli attribute varsa adres oraya yazılır, yoksa `ADRES-ETIKET` layer'ında yazı oluşturulur.
- `ADR` aynı adresin daha önce kullanılıp kullanılmadığını kontrol etmez. Devam ederken başlangıç numarasını doğru girin.
- Adresli bir blok kopyalanırsa kopya da adresli görünür. Önce `ADRSIL` ile temizleyin.
- `TOP`: Daire çevreleri toplama katılmaz. Z değeri 0 olmayan objeler için uyarı verir. İlgili bölgeleri seçili olarak kullanıcıya gösterir. Z değerini otomatik olarak sıfırlayacak şekilde düzenleyebilirsiniz, ben projelerde elle düzeltmek istediğim için böyle bir yol izledim.
- `TOP`: Projenin hangi ölçüde çizildiğini sorar, toplam sonucunu her zaman metre olarak verir. 


