-- =============================================================================
-- Bir maçın sonucunu tek bir işlem (transaction) olarak girmek
-- Skor, oyuncu istatistikleri ve haftalık puan durumu birlikte güncellenir.
-- Herhangi bir adım hata verirse ROLLBACK ile hiçbiri kaydedilmez.
-- =============================================================================
USE futbol_ligi;

START TRANSACTION;

-- 3. haftanın oynanmamış maçı: Osmangazi SK - Mudanya Spor (mac_ID = 6)
UPDATE mac_Maclar
SET mac_SkorEv = 2, mac_SkorDep = 0
WHERE mac_ID = 6 AND mac_SkorEv IS NULL;      -- sonucu daha önce girilmiş maçı ezmez

INSERT INTO ist_Istatistikler (mac_ID, oyn_ID, ist_Gol, ist_Asist, ist_SariKart, ist_KirmiziKart, ist_Dakika) VALUES
  (6, 4, 0, 0, 0, 0, 90),
  (6, 5, 1, 1, 0, 0, 90),
  (6, 6, 1, 0, 1, 0, 84),
  (6, 7, 0, 0, 0, 0, 90),
  (6, 8, 0, 0, 1, 0, 90),
  (6, 9, 0, 0, 0, 0, 72);

-- 3. haftanın puan durumunu canlı hesaptan (v_PuanDurumu) yeniden yaz.
-- v_PuanDurumu, 03_sorgular.sql içinde oluşturulur.
UPDATE pd_PuanDurumu pd
JOIN (
    SELECT t.tk_ID, v.puan,
           ROW_NUMBER() OVER (ORDER BY v.puan DESC, v.averaj DESC, v.atilan_gol DESC, v.takim) AS sira
    FROM v_PuanDurumu v
    JOIN tk_Takimlar t ON t.tk_Ad = v.takim
) yeni ON yeni.tk_ID = pd.tk_ID
SET pd.pd_Puan = yeni.puan, pd.pd_Sira = yeni.sira
WHERE pd.hf_ID = 3;

COMMIT;

SELECT t.tk_Ad AS takim, pd.pd_Puan AS puan, pd.pd_Sira AS sira
FROM pd_PuanDurumu pd JOIN tk_Takimlar t ON t.tk_ID = pd.tk_ID
WHERE pd.hf_ID = 3
ORDER BY pd.pd_Sira;
