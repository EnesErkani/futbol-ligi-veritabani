-- =============================================================================
-- Örnek sorgular
-- =============================================================================
USE futbol_ligi;

-- 1) Maç sonuçlarından canlı hesaplanan puan durumu (view)
--    Galibiyet 3, beraberlik 1 puan. Eşitlikte averaj, sonra atılan gol.
CREATE OR REPLACE VIEW v_PuanDurumu AS
SELECT t.tk_Ad                                   AS takim,
       COUNT(m.mac_ID)                           AS oynanan,
       SUM(m.atilan > m.yenilen)                 AS galibiyet,
       SUM(m.atilan = m.yenilen)                 AS beraberlik,
       SUM(m.atilan < m.yenilen)                 AS maglubiyet,
       COALESCE(SUM(m.atilan), 0)                AS atilan_gol,
       COALESCE(SUM(m.yenilen), 0)               AS yenilen_gol,
       COALESCE(SUM(m.atilan - m.yenilen), 0)    AS averaj,
       COALESCE(SUM(CASE WHEN m.atilan > m.yenilen THEN 3
                         WHEN m.atilan = m.yenilen THEN 1 ELSE 0 END), 0) AS puan
FROM tk_Takimlar t
LEFT JOIN (
    SELECT mac_ID, tk_EvSahibi_ID  AS tk_ID, mac_SkorEv  AS atilan, mac_SkorDep AS yenilen
    FROM mac_Maclar WHERE mac_SkorEv IS NOT NULL
    UNION ALL
    SELECT mac_ID, tk_Deplasman_ID AS tk_ID, mac_SkorDep AS atilan, mac_SkorEv  AS yenilen
    FROM mac_Maclar WHERE mac_SkorEv IS NOT NULL
) m ON m.tk_ID = t.tk_ID
GROUP BY t.tk_ID, t.tk_Ad;

SELECT * FROM v_PuanDurumu ORDER BY puan DESC, averaj DESC, atilan_gol DESC;

-- 2) Saklanan haftalık puan durumu, canlı hesapla tutarlı mı? (Boş sonuç = tutarlı)
SELECT t.tk_Ad, pd.pd_Puan AS saklanan, v.puan AS hesaplanan
FROM pd_PuanDurumu pd
JOIN tk_Takimlar t ON t.tk_ID = pd.tk_ID
JOIN v_PuanDurumu v ON v.takim = t.tk_Ad
WHERE pd.hf_ID = (SELECT MAX(hf_ID) FROM hf_Haftalar)
  AND pd.pd_Puan <> v.puan;

-- 3) Bir takımın haftalara göre sıralama değişimi
SELECT h.hf_No AS hafta, pd.pd_Sira AS sira, pd.pd_Puan AS puan
FROM pd_PuanDurumu pd
JOIN hf_Haftalar h ON h.hf_ID = pd.hf_ID
JOIN tk_Takimlar t ON t.tk_ID = pd.tk_ID
WHERE t.tk_Ad = 'Nilüfer FK'
ORDER BY h.hf_No;

-- 4) Gol krallığı (eşitlikte asist, sonra daha az dakika)
SELECT CONCAT(o.oyn_Ad, ' ', o.oyn_Soyad) AS oyuncu, t.tk_Ad AS takim,
       SUM(i.ist_Gol) AS gol, SUM(i.ist_Asist) AS asist, SUM(i.ist_Dakika) AS dakika
FROM ist_Istatistikler i
JOIN oyn_Oyuncular o ON o.oyn_ID = i.oyn_ID
JOIN tk_Takimlar t   ON t.tk_ID  = o.tk_ID
GROUP BY o.oyn_ID, oyuncu, t.tk_Ad
HAVING gol > 0
ORDER BY gol DESC, asist DESC, dakika ASC;

-- 5) Fikstür ve sonuçlar (oynanmamış maçlar "-" ile)
SELECT h.hf_No AS hafta, ev.tk_Ad AS ev_sahibi,
       COALESCE(CONCAT(m.mac_SkorEv, ' - ', m.mac_SkorDep), '-') AS skor,
       dep.tk_Ad AS deplasman, s.std_Ad AS stadyum
FROM mac_Maclar m
JOIN hf_Haftalar h      ON h.hf_ID   = m.hf_ID
JOIN tk_Takimlar ev     ON ev.tk_ID  = m.tk_EvSahibi_ID
JOIN tk_Takimlar dep    ON dep.tk_ID = m.tk_Deplasman_ID
JOIN std_Stadyumlar s   ON s.std_ID  = m.std_ID
ORDER BY h.hf_No, m.mac_ID;

-- 6) Maç skoru ile oyuncu gollerinin toplamı uyuşuyor mu? (Boş sonuç = tutarlı)
SELECT m.mac_ID, m.mac_SkorEv, m.mac_SkorDep,
       SUM(CASE WHEN o.tk_ID = m.tk_EvSahibi_ID  THEN i.ist_Gol ELSE 0 END) AS ev_goller,
       SUM(CASE WHEN o.tk_ID = m.tk_Deplasman_ID THEN i.ist_Gol ELSE 0 END) AS dep_goller
FROM mac_Maclar m
JOIN ist_Istatistikler i ON i.mac_ID = m.mac_ID
JOIN oyn_Oyuncular o     ON o.oyn_ID = i.oyn_ID
GROUP BY m.mac_ID, m.mac_SkorEv, m.mac_SkorDep
HAVING ev_goller <> m.mac_SkorEv OR dep_goller <> m.mac_SkorDep;

-- 7) Takımların kadro piyasa değeri (değeri bilinmeyen oyuncular ayrıca sayılır)
SELECT t.tk_Ad AS takim, COUNT(*) AS oyuncu_sayisi,
       SUM(o.oyn_PiyasaDegeri) AS toplam_deger_avro,
       SUM(o.oyn_PiyasaDegeri IS NULL) AS degeri_bilinmeyen
FROM oyn_Oyuncular o
JOIN tk_Takimlar t ON t.tk_ID = o.tk_ID
GROUP BY t.tk_ID, t.tk_Ad
ORDER BY toplam_deger_avro DESC;
