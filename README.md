# İlişkisel Futbol İstatistikleri ve Lig Yönetim Sistemi

Futbol liglerindeki takımları, oyuncuları, maç sonuçlarını, oyuncuların maç bazlı istatistiklerini ve haftalık puan durumunu tutan, 3. Normal Form'a uygun 8 tablolu bir MySQL veri tabanı.

Veri Tabanı Yönetim Sistemleri dersi projesi, Bursa Teknik Üniversitesi (2025-2026 Bahar).

**Proje ekibi:** Ayşe Nur Büyükoflaz · Enes Erkani

![EER diyagramı](tasarim/eer-diyagrami.png)

## Tablolar

| Tablo | İçerik | Bağlantılar | Tasarlayan |
|---|---|---|---|
| `lig_Ligler` | Lig adı ve sezon | – | Enes Erkani |
| `std_Stadyumlar` | Ad, kapasite, şehir | – | Ayşe Nur Büyükoflaz |
| `hf_Haftalar` | Hafta numarası ve başlangıç tarihi | – | Ayşe Nur Büyükoflaz |
| `tk_Takimlar` | Takım adı, kuruluş yılı | Lig, stadyum | Ayşe Nur Büyükoflaz |
| `oyn_Oyuncular` | Ad, soyad, mevki, piyasa değeri | Takım | Enes Erkani |
| `mac_Maclar` | Ev sahibi ve deplasman takımı, skor | Hafta, stadyum, iki ayrı takım | Ayşe Nur Büyükoflaz |
| `ist_Istatistikler` | Gol, asist, kart, dakika | Maç, oyuncu | Enes Erkani |
| `pd_PuanDurumu` | Her haftanın sonundaki puan ve sıra | Takım, hafta | Enes Erkani |

## İş kuralları

- Bir takım tek bir ligde, bir oyuncu aynı anda tek bir takımda yer alır. Bir maç tek bir stadyumda oynanır.
- Her maçın bir ev sahibi bir de deplasman takımı vardır ve bu ikisi aynı takım olamaz. Skor, maç oynanana kadar boş (NULL) kalır.
- Oyuncu istatistikleri sezon toplamı olarak değil, maç bazında tutulur. Bir oyuncunun bir maçta tek kaydı olur.
- Puan durumu her hafta için ayrı saklanır, böylece geçmiş haftalardaki sıralamaya da bakılabilir.
- Tüm yabancı anahtarlar `ON DELETE RESTRICT`: geçmiş maç veya puan kaydı olan bir takım ya da stadyum silinemez, yetim kayıt oluşmaz.

## Dosyalar

| Dosya | İçerik |
|---|---|
| `01_sema.sql` | Veri tabanı, tablolar, anahtarlar ve CHECK kısıtları |
| `02_ornek_veri.sql` | Kurgusal bir lig: 4 takım, 12 oyuncu, 3 hafta, 6 maç (biri henüz oynanmamış) |
| `03_sorgular.sql` | Maçlardan canlı puan durumu (view), gol krallığı, fikstür ve tutarlılık kontrolleri |
| `04_mac_sonucu_girme.sql` | Skor, istatistikler ve puan durumunu tek transaction içinde güncelleme |
| `tasarim/` | Chen ve kazayağı (EER) diyagramları, MySQL Workbench modeli, tasarım raporu |

## Çalıştırma

MySQL 8.0.16+ veya MariaDB 10.5+ gerekir. Dosyaları sırayla çalıştırın:

```bash
mysql -u root -p < 01_sema.sql
mysql -u root -p < 02_ornek_veri.sql
mysql -u root -p < 03_sorgular.sql
mysql -u root -p < 04_mac_sonucu_girme.sql
```

MySQL Workbench'te dosyaları açıp aynı sırayla çalıştırmak da yeterli.

## Örnek çıktı

`03_sorgular.sql` içindeki puan durumu sorgusu, saklanan bir tabloya değil doğrudan maç skorlarına dayanır:

```
+----------------+---------+-----------+------------+------------+--------+------+
| takim          | oynanan | galibiyet | beraberlik | maglubiyet | averaj | puan |
+----------------+---------+-----------+------------+------------+--------+------+
| Nilüfer FK     |       3 |         2 |          1 |          0 |      3 |    7 |
| Gemlik Gençlik |       3 |         1 |          2 |          0 |      1 |    5 |
| Mudanya Spor   |       2 |         0 |          1 |          1 |     -2 |    1 |
| Osmangazi SK   |       2 |         0 |          0 |          2 |     -2 |    0 |
+----------------+---------+-----------+------------+------------+--------+------+
```

Kısıtlar hatalı veriyi reddeder:

```sql
DELETE FROM tk_Takimlar WHERE tk_ID = 1;
-- ERROR 1451: Cannot delete or update a parent row: a foreign key constraint fails

INSERT INTO mac_Maclar (hf_ID, tk_EvSahibi_ID, tk_Deplasman_ID, std_ID) VALUES (1, 2, 2, 2);
-- ERROR: CONSTRAINT `chk_mac_farkli_takim` failed
```

## Ders tesliminden sonra eklenenler

Ders kapsamında tasarım aşaması (gereksinimler, iş kuralları, Chen ve kazayağı diyagramları, Workbench modeli) teslim edildi. Bu depoda tasarım çalıştırılabilir hale getirildi:

- Modelden SQL şeması yazıldı. Modelde eksik kalan ev sahibi ve deplasman takımı yabancı anahtarları eklendi.
- Lig adı tek başına değil, sezonla birlikte benzersiz yapıldı. Böylece aynı lig farklı sezonlarda kaydedilebiliyor.
- Haftalık puan durumu ve maç istatistikleri için tekrar eden kaydı önleyen benzersiz anahtarlar ve CHECK kısıtları eklendi.
- Örnek veri, sorgular ve transaction örneği eklendi. Tüm dosyalar MariaDB 10.11 üzerinde sırayla çalıştırılarak test edildi.
