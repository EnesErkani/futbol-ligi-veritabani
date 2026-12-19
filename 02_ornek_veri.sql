-- Örnek veri: kurgusal bir lig. Takım, stadyum ve oyuncu adları uydurmadır.
USE futbol_ligi;
START TRANSACTION;

INSERT INTO lig_Ligler (lig_ID, lig_Ad, lig_Sezon) VALUES (1, 'Örnek Lig', '2025-2026');

INSERT INTO std_Stadyumlar (std_ID, std_Ad, std_Kapasite, std_Sehir) VALUES
  (1, 'Uludağ Arena', 22000, 'Bursa'),
  (2, 'Hanlar Stadyumu', 15000, 'Bursa'),
  (3, 'Sahil Stadyumu', 8000, 'Bursa'),
  (4, 'Körfez Stadyumu', 6500, 'Bursa');

INSERT INTO tk_Takimlar (tk_ID, lig_ID, std_ID, tk_Ad, tk_KurulusYil) VALUES
  (1, 1, 1, 'Nilüfer FK', 1978),
  (2, 1, 2, 'Osmangazi SK', 1965),
  (3, 1, 3, 'Mudanya Spor', 1990),
  (4, 1, 4, 'Gemlik Gençlik', 1984);

INSERT INTO oyn_Oyuncular (oyn_ID, tk_ID, oyn_Ad, oyn_Soyad, oyn_Mevkii, oyn_PiyasaDegeri) VALUES
  (1, 1, 'Can', 'Aydın', 'Kaleci', 900000),
  (2, 1, 'Emre', 'Kaplan', 'Defans', 1500000),
  (3, 1, 'Burak', 'Şahin', 'Forvet', 3200000),
  (4, 2, 'Mert', 'Öztürk', 'Kaleci', 700000),
  (5, 2, 'Kerem', 'Arslan', 'Orta Saha', 2100000),
  (6, 2, 'Yusuf', 'Doğan', 'Forvet', 2800000),
  (7, 3, 'Onur', 'Çelik', 'Kaleci', NULL),
  (8, 3, 'Serkan', 'Yıldız', 'Defans', 800000),
  (9, 3, 'Tolga', 'Koç', 'Forvet', 1900000),
  (10, 4, 'Hakan', 'Polat', 'Kaleci', 500000),
  (11, 4, 'Barış', 'Kurt', 'Orta Saha', 1200000),
  (12, 4, 'Ozan', 'Aksoy', 'Forvet', 1600000);

INSERT INTO hf_Haftalar (hf_ID, hf_No, hf_BaslangicTarih) VALUES
  (1, 1, '2025-08-15'),
  (2, 2, '2025-08-22'),
  (3, 3, '2025-08-29');

-- Son maç henüz oynanmadı: skorlar NULL.
INSERT INTO mac_Maclar (mac_ID, hf_ID, tk_EvSahibi_ID, tk_Deplasman_ID, std_ID, mac_SkorEv, mac_SkorDep) VALUES
  (1, 1, 1, 2, 1, 2, 1),
  (2, 1, 3, 4, 3, 0, 0),
  (3, 2, 1, 3, 1, 3, 1),
  (4, 2, 2, 4, 2, 1, 2),
  (5, 3, 4, 1, 4, 1, 1),
  (6, 3, 2, 3, 2, NULL, NULL);

INSERT INTO ist_Istatistikler (mac_ID, oyn_ID, ist_Gol, ist_Asist, ist_SariKart, ist_KirmiziKart, ist_Dakika) VALUES
  (1, 1, 0, 1, 0, 0, 90),
  (1, 2, 0, 0, 1, 0, 65),
  (1, 3, 2, 0, 1, 0, 65),
  (1, 4, 0, 0, 0, 0, 90),
  (1, 5, 1, 0, 1, 0, 65),
  (1, 6, 0, 1, 0, 0, 65),
  (2, 7, 0, 0, 1, 0, 90),
  (2, 8, 0, 0, 1, 0, 65),
  (2, 9, 0, 0, 0, 0, 65),
  (2, 10, 0, 0, 0, 0, 90),
  (2, 11, 0, 0, 1, 0, 90),
  (2, 12, 0, 0, 1, 0, 90),
  (3, 1, 0, 3, 0, 0, 90),
  (3, 2, 1, 0, 0, 0, 90),
  (3, 3, 2, 0, 0, 0, 65),
  (3, 7, 0, 0, 0, 0, 90),
  (3, 8, 1, 0, 0, 0, 78),
  (3, 9, 0, 1, 0, 0, 90),
  (4, 4, 0, 1, 1, 0, 90),
  (4, 5, 1, 0, 0, 0, 78),
  (4, 6, 0, 0, 0, 0, 78),
  (4, 10, 0, 2, 0, 0, 90),
  (4, 11, 1, 0, 1, 0, 78),
  (4, 12, 1, 0, 0, 0, 90),
  (5, 10, 0, 0, 0, 0, 90),
  (5, 11, 0, 1, 0, 0, 78),
  (5, 12, 1, 0, 1, 0, 90),
  (5, 1, 0, 1, 1, 0, 90),
  (5, 2, 0, 0, 0, 0, 65),
  (5, 3, 1, 0, 0, 0, 78);

-- Her haftanın sonundaki puan durumu (sıralama: puan, averaj, atılan gol).
INSERT INTO pd_PuanDurumu (tk_ID, hf_ID, pd_Puan, pd_Sira) VALUES
  (1, 1, 3, 1),
  (4, 1, 1, 2),
  (3, 1, 1, 3),
  (2, 1, 0, 4),
  (1, 2, 6, 1),
  (4, 2, 4, 2),
  (3, 2, 1, 3),
  (2, 2, 0, 4),
  (1, 3, 7, 1),
  (4, 3, 5, 2),
  (3, 3, 1, 3),
  (2, 3, 0, 4);

COMMIT;
