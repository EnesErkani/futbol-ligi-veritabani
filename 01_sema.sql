-- =============================================================================
-- İlişkisel Futbol İstatistikleri ve Lig Yönetim Sistemi
-- Şema (MySQL 8 / MariaDB 10.5+)
-- =============================================================================

DROP DATABASE IF EXISTS futbol_ligi;
CREATE DATABASE futbol_ligi CHARACTER SET utf8mb4 COLLATE utf8mb4_turkish_ci;
USE futbol_ligi;

-- Bağımsız tablolar -----------------------------------------------------------

CREATE TABLE lig_Ligler (
    lig_ID     INT          NOT NULL AUTO_INCREMENT,
    lig_Ad     VARCHAR(50)  NOT NULL,
    lig_Sezon  VARCHAR(9)   NOT NULL,              -- örn. 2025-2026
    PRIMARY KEY (lig_ID),
    UNIQUE KEY uq_lig_ad_sezon (lig_Ad, lig_Sezon)
) ENGINE=InnoDB;

CREATE TABLE std_Stadyumlar (
    std_ID        INT           NOT NULL AUTO_INCREMENT,
    std_Ad        VARCHAR(100)  NOT NULL,
    std_Kapasite  INT           NOT NULL,
    std_Sehir     VARCHAR(80)   NOT NULL,
    PRIMARY KEY (std_ID),
    CONSTRAINT chk_stadyum_kapasite CHECK (std_Kapasite > 0)
) ENGINE=InnoDB;

CREATE TABLE hf_Haftalar (
    hf_ID              INT   NOT NULL AUTO_INCREMENT,
    hf_No              INT   NOT NULL,
    hf_BaslangicTarih  DATE  NOT NULL,
    PRIMARY KEY (hf_ID),
    UNIQUE KEY uq_hafta_no (hf_No),
    CONSTRAINT chk_hafta_no CHECK (hf_No > 0)
) ENGINE=InnoDB;

-- Bağımlı tablolar ------------------------------------------------------------

CREATE TABLE tk_Takimlar (
    tk_ID         INT           NOT NULL AUTO_INCREMENT,
    lig_ID        INT           NOT NULL,
    std_ID        INT           NOT NULL,
    tk_Ad         VARCHAR(100)  NOT NULL,
    tk_KurulusYil YEAR          NOT NULL,
    PRIMARY KEY (tk_ID),
    UNIQUE KEY uq_takim_ad (tk_Ad),
    CONSTRAINT fk_takim_lig    FOREIGN KEY (lig_ID) REFERENCES lig_Ligler (lig_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_takim_stadyum FOREIGN KEY (std_ID) REFERENCES std_Stadyumlar (std_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE oyn_Oyuncular (
    oyn_ID            INT          NOT NULL AUTO_INCREMENT,
    tk_ID             INT          NOT NULL,
    oyn_Ad            VARCHAR(50)  NOT NULL,
    oyn_Soyad         VARCHAR(50)  NOT NULL,
    oyn_Mevkii        VARCHAR(20)  NOT NULL,
    oyn_PiyasaDegeri  INT          NULL,               -- avro, bilinmiyorsa NULL
    PRIMARY KEY (oyn_ID),
    CONSTRAINT fk_oyuncu_takim FOREIGN KEY (tk_ID) REFERENCES tk_Takimlar (tk_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_oyuncu_mevki CHECK (oyn_Mevkii IN ('Kaleci', 'Defans', 'Orta Saha', 'Forvet')),
    CONSTRAINT chk_oyuncu_deger CHECK (oyn_PiyasaDegeri IS NULL OR oyn_PiyasaDegeri >= 0)
) ENGINE=InnoDB;

CREATE TABLE mac_Maclar (
    mac_ID           INT  NOT NULL AUTO_INCREMENT,
    hf_ID            INT  NOT NULL,
    tk_EvSahibi_ID   INT  NOT NULL,
    tk_Deplasman_ID  INT  NOT NULL,
    std_ID           INT  NOT NULL,
    mac_SkorEv       INT  NULL,                        -- maç oynanana kadar NULL
    mac_SkorDep      INT  NULL,
    PRIMARY KEY (mac_ID),
    CONSTRAINT fk_mac_hafta     FOREIGN KEY (hf_ID) REFERENCES hf_Haftalar (hf_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_mac_evsahibi  FOREIGN KEY (tk_EvSahibi_ID) REFERENCES tk_Takimlar (tk_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_mac_deplasman FOREIGN KEY (tk_Deplasman_ID) REFERENCES tk_Takimlar (tk_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_mac_stadyum   FOREIGN KEY (std_ID) REFERENCES std_Stadyumlar (std_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_mac_farkli_takim CHECK (tk_EvSahibi_ID <> tk_Deplasman_ID),
    CONSTRAINT chk_mac_skor CHECK ((mac_SkorEv IS NULL AND mac_SkorDep IS NULL) OR (mac_SkorEv >= 0 AND mac_SkorDep >= 0))
) ENGINE=InnoDB;

CREATE TABLE ist_Istatistikler (
    ist_ID           INT  NOT NULL AUTO_INCREMENT,
    mac_ID           INT  NOT NULL,
    oyn_ID           INT  NOT NULL,
    ist_Gol          INT  NOT NULL DEFAULT 0,
    ist_Asist        INT  NOT NULL DEFAULT 0,
    ist_SariKart     INT  NOT NULL DEFAULT 0,
    ist_KirmiziKart  INT  NOT NULL DEFAULT 0,
    ist_Dakika       INT  NOT NULL,
    PRIMARY KEY (ist_ID),
    UNIQUE KEY uq_oyuncu_mac (mac_ID, oyn_ID),       -- bir oyuncunun bir maçta tek kaydı olur
    CONSTRAINT fk_ist_mac    FOREIGN KEY (mac_ID) REFERENCES mac_Maclar (mac_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_ist_oyuncu FOREIGN KEY (oyn_ID) REFERENCES oyn_Oyuncular (oyn_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_ist_gol_asist CHECK (ist_Gol >= 0 AND ist_Asist >= 0),
    CONSTRAINT chk_ist_kart CHECK (ist_SariKart BETWEEN 0 AND 2 AND ist_KirmiziKart BETWEEN 0 AND 1),
    CONSTRAINT chk_ist_dakika CHECK (ist_Dakika BETWEEN 0 AND 130)
) ENGINE=InnoDB;

CREATE TABLE pd_PuanDurumu (
    pd_ID    INT  NOT NULL AUTO_INCREMENT,
    tk_ID    INT  NOT NULL,
    hf_ID    INT  NOT NULL,
    pd_Puan  INT  NOT NULL,
    pd_Sira  INT  NOT NULL,
    PRIMARY KEY (pd_ID),
    UNIQUE KEY uq_takim_hafta (tk_ID, hf_ID),        -- her hafta, her takım için tek satır
    CONSTRAINT fk_pd_takim FOREIGN KEY (tk_ID) REFERENCES tk_Takimlar (tk_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_pd_hafta FOREIGN KEY (hf_ID) REFERENCES hf_Haftalar (hf_ID)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_pd_degerler CHECK (pd_Puan >= 0 AND pd_Sira > 0)
) ENGINE=InnoDB;
