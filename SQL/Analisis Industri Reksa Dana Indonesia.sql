USE datadb;
-- ---------------------------------------------------------
-- 2. DATA OVERVIEW
-- 2.1 GAMBARAN UMUM DATASET
SELECT
    'winandaport' AS nama_tabel,
    COUNT(*) AS total_baris,
    (SELECT COUNT(*)
     FROM INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE()
       AND TABLE_NAME = 'winandaport') AS total_kolom,
    COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal,
    COUNT(DISTINCT DATE_FORMAT(tanggal_lengkap, '%Y-%m')) AS jumlah_periode_bulan,
    MIN(tanggal_lengkap) AS tanggal_awal,
    MAX(tanggal_lengkap) AS tanggal_terakhir,
    COUNT(DISTINCT manajer_investasi) AS jumlah_manajer_investasi,
    COUNT(DISTINCT bank_kustodian) AS jumlah_bank_kustodian,
    COUNT(DISTINCT produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT tipe_reksa_dana) AS jumlah_jenis_reksa_dana,
    COUNT(DISTINCT denominasi) AS jumlah_denominasi
FROM winandaport;
-- 2.2 DAFTAR VARIABEL DATASET
SELECT
    ORDINAL_POSITION AS nomor,
    COLUMN_NAME AS nama_variabel,
    COLUMN_TYPE AS tipe_data,
    IS_NULLABLE AS boleh_kosong,
    COLUMN_KEY AS kunci,
    CASE COLUMN_NAME
        WHEN 'id' THEN 'Identitas unik setiap baris data'
        WHEN 'tahun' THEN 'Tahun pencatatan data'
        WHEN 'bulan' THEN 'Bulan pencatatan data'
        WHEN 'tanggal' THEN 'Tanggal pencatatan data'
        WHEN 'tanggal_lengkap' THEN 'Tanggal lengkap pencatatan data'
        WHEN 'manajer_investasi' THEN 'Nama perusahaan manajer investasi'
        WHEN 'bank_kustodian' THEN 'Nama bank kustodian'
        WHEN 'produk_reksa_dana' THEN 'Nama produk reksa dana'
        WHEN 'tipe_reksa_dana' THEN 'Kategori atau jenis reksa dana'
        WHEN 'denominasi' THEN 'Denominasi mata uang produk reksa dana'
        WHEN 'nab' THEN 'Nilai Aktiva Bersih produk reksa dana'
        WHEN 'unit_penyertaan' THEN 'Jumlah unit penyertaan produk reksa dana'
        WHEN 'nab_per_unit' THEN 'Nilai NAB per unit penyertaan'
        ELSE 'Variabel dataset'
    END AS deskripsi_variabel
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'winandaport'
ORDER BY ORDINAL_POSITION;
-- 2.3 CONTOH ISI DATASET
SELECT *
FROM winandaport
ORDER BY id
LIMIT 10;
-- 2.4 CONTOH DATA TERBARU
SELECT
    id,
    tahun,
    bulan,
    tanggal,
    tanggal_lengkap,
    manajer_investasi,
    bank_kustodian,
    produk_reksa_dana,
    tipe_reksa_dana,
    denominasi,
    nab,
    unit_penyertaan,
    nab_per_unit
FROM winandaport
WHERE tanggal_lengkap = (
    SELECT MAX(tanggal_lengkap)
    FROM winandaport)
ORDER BY nab DESC
LIMIT 10;

USE datadb;
-- ---------------------------------------------------------
-- 3. DATA UNDERSTANDING
-- 3.1 PERIODE PENGAMATAN
SELECT
    MIN(tanggal_lengkap) AS tanggal_awal_pengamatan,
    MAX(tanggal_lengkap) AS tanggal_akhir_pengamatan,
    COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal_pengamatan,
    COUNT(DISTINCT DATE_FORMAT(tanggal_lengkap, '%Y-%m')) AS jumlah_periode_bulan,
    COUNT(DISTINCT YEAR(tanggal_lengkap)) AS jumlah_tahun_pengamatan,
    COUNT(*) AS total_baris_data
FROM winandaport;
SELECT
    YEAR(tanggal_lengkap) AS tahun,
    COUNT(DISTINCT DATE_FORMAT(tanggal_lengkap, '%Y-%m')) AS jumlah_periode_bulan,
    COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal_pengamatan,
    COUNT(*) AS jumlah_baris
FROM winandaport
GROUP BY YEAR(tanggal_lengkap)
ORDER BY tahun;
-- 3.2 JENIS REKSA DANA
SELECT
    tipe_reksa_dana AS jenis_reksa_dana,
    COUNT(DISTINCT produk_reksa_dana) AS jumlah_produk,
    COUNT(*) AS jumlah_baris,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (), 0), 2) AS kontribusi_nab_persen
FROM winandaport
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport)
GROUP BY tipe_reksa_dana
ORDER BY total_nab DESC;
-- 3.3 PRODUK REKSA DANA
SELECT
    COUNT(DISTINCT produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT manajer_investasi) AS jumlah_manajer_investasi,
    COUNT(DISTINCT bank_kustodian) AS jumlah_bank_kustodian
FROM winandaport
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport);
SELECT
    produk_reksa_dana AS nama_produk_reksa_dana,
    manajer_investasi,
    bank_kustodian,
    tipe_reksa_dana AS jenis_reksa_dana,
    denominasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat
FROM winandaport
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport)
GROUP BY
    produk_reksa_dana,
    manajer_investasi,
    bank_kustodian,
    tipe_reksa_dana,
    denominasi
ORDER BY total_nab DESC
LIMIT 20;
-- 3.4 MANAJER INVESTASI
SELECT
    manajer_investasi AS nama_manajer_investasi,
    COUNT(DISTINCT produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT tipe_reksa_dana) AS jumlah_jenis_reksa_dana,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (), 0), 2) AS kontribusi_nab_persen
FROM winandaport
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport)
GROUP BY manajer_investasi
ORDER BY total_nab DESC;
-- 3.5 BANK KUSTODIAN
SELECT
    bank_kustodian AS nama_bank_kustodian,
    COUNT(DISTINCT produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT manajer_investasi) AS jumlah_manajer_investasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (), 0), 2) AS kontribusi_nab_persen
FROM winandaport
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport)
GROUP BY bank_kustodian
ORDER BY total_nab DESC;
-- 3.6 DENOMINASI
SELECT
    denominasi,
    COUNT(DISTINCT produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT manajer_investasi) AS jumlah_manajer_investasi,
    COUNT(DISTINCT bank_kustodian) AS jumlah_bank_kustodian,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat
FROM winandaport
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport)
GROUP BY denominasi
ORDER BY total_nab DESC;
-- 3.7 PERKEMBANGAN NAB
WITH tanggal_terakhir_bulanan AS (
    SELECT
        DATE_SUB(tanggal_lengkap, INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY) AS periode_bulan,
        denominasi,
        MAX(tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport
    GROUP BY
        DATE_SUB(tanggal_lengkap, INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY),
        denominasi)
SELECT
    t.periode_bulan,
    t.tanggal_snapshot,
    r.denominasi,
    SUM(r.nab) AS total_nab,
    COUNT(DISTINCT r.produk_reksa_dana) AS jumlah_produk_reksa_dana
FROM tanggal_terakhir_bulanan t
JOIN winandaport r
    ON r.tanggal_lengkap = t.tanggal_snapshot
   AND r.denominasi = t.denominasi
GROUP BY
    t.periode_bulan,
    t.tanggal_snapshot,
    r.denominasi
ORDER BY t.periode_bulan, r.denominasi;
-- 3.8 PERKEMBANGAN UNIT PENYERTAAN
WITH tanggal_terakhir_bulanan AS (
    SELECT
        DATE_SUB(tanggal_lengkap, INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY) AS periode_bulan,
        denominasi,
        MAX(tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport
    GROUP BY
        DATE_SUB(tanggal_lengkap, INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY),
        denominasi)
SELECT
    t.periode_bulan,
    t.tanggal_snapshot,
    r.denominasi,
    SUM(r.unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT r.produk_reksa_dana) AS jumlah_produk_reksa_dana
FROM tanggal_terakhir_bulanan t
JOIN winandaport r
    ON r.tanggal_lengkap = t.tanggal_snapshot
   AND r.denominasi = t.denominasi
GROUP BY
    t.periode_bulan,
    t.tanggal_snapshot,
    r.denominasi
ORDER BY t.periode_bulan, r.denominasi;
-- 3.9 PERTUMBUHAN NAB
WITH bulan_perbandingan AS (
    SELECT MONTH(MAX(tanggal_lengkap)) AS bulan
    FROM winandaport),
tanggal_snapshot_tahunan AS (
    SELECT
        YEAR(r.tanggal_lengkap) AS tahun,
        r.denominasi,
        MAX(r.tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport r
    CROSS JOIN bulan_perbandingan b
    WHERE MONTH(r.tanggal_lengkap) = b.bulan
    GROUP BY YEAR(r.tanggal_lengkap), r.denominasi),
agregat_tahunan AS (
    SELECT
        YEAR(r.tanggal_lengkap) AS tahun,
        r.denominasi,
        SUM(r.nab) AS total_nab
    FROM tanggal_snapshot_tahunan t
    JOIN winandaport r
        ON r.tanggal_lengkap = t.tanggal_snapshot
       AND r.denominasi = t.denominasi
    GROUP BY YEAR(r.tanggal_lengkap), r.denominasi)
SELECT
    a.tahun,
    a.denominasi,
    a.total_nab,
    b.total_nab AS nab_tahun_sebelumnya,
    a.total_nab - b.total_nab AS selisih_nab,
    ROUND(
        (a.total_nab - b.total_nab) * 100.0 /
        NULLIF(b.total_nab, 0), 2) AS pertumbuhan_nab_persen
FROM agregat_tahunan a
LEFT JOIN agregat_tahunan b
    ON b.tahun = a.tahun - 1
   AND b.denominasi = a.denominasi
ORDER BY a.tahun, a.denominasi;
-- 3.10 PERTUMBUHAN UNIT PENYERTAAN
WITH bulan_perbandingan AS (
    SELECT MONTH(MAX(tanggal_lengkap)) AS bulan
    FROM winandaport),
tanggal_snapshot_tahunan AS (
    SELECT
        YEAR(r.tanggal_lengkap) AS tahun,
        r.denominasi,
        MAX(r.tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport r
    CROSS JOIN bulan_perbandingan b
    WHERE MONTH(r.tanggal_lengkap) = b.bulan
    GROUP BY YEAR(r.tanggal_lengkap), r.denominasi),
agregat_tahunan AS (
    SELECT
        YEAR(r.tanggal_lengkap) AS tahun,
        r.denominasi,
        SUM(r.unit_penyertaan) AS total_unit_penyertaan
    FROM tanggal_snapshot_tahunan t
    JOIN winandaport r
        ON r.tanggal_lengkap = t.tanggal_snapshot
       AND r.denominasi = t.denominasi
    GROUP BY YEAR(r.tanggal_lengkap), r.denominasi)
SELECT
    a.tahun,
    a.denominasi,
    a.total_unit_penyertaan,
    b.total_unit_penyertaan AS unit_tahun_sebelumnya,
    a.total_unit_penyertaan - b.total_unit_penyertaan AS selisih_unit,
    ROUND(
        (a.total_unit_penyertaan - b.total_unit_penyertaan) * 100.0 /
        NULLIF(b.total_unit_penyertaan, 0), 2) AS pertumbuhan_unit_persen
FROM agregat_tahunan a
LEFT JOIN agregat_tahunan b
    ON b.tahun = a.tahun - 1
   AND b.denominasi = a.denominasi
ORDER BY a.tahun, a.denominasi;

USE datadb;
-- ---------------------------------------------------------
-- 4. DATA QUALITY
-- 4.1 PEMERIKSAAN MISSING VALUES
SELECT 'tahun' AS nama_kolom, SUM(tahun IS NULL) AS jumlah_null, 0 AS jumlah_kosong FROM winandaport
UNION ALL
SELECT 'bulan', SUM(bulan IS NULL), 0 FROM winandaport
UNION ALL
SELECT 'tanggal', SUM(tanggal IS NULL), 0 FROM winandaport
UNION ALL
SELECT 'tanggal_lengkap', SUM(tanggal_lengkap IS NULL), 0 FROM winandaport
UNION ALL
SELECT 'manajer_investasi', SUM(manajer_investasi IS NULL), SUM(manajer_investasi IS NOT NULL AND TRIM(manajer_investasi) = '') FROM winandaport
UNION ALL
SELECT 'bank_kustodian', SUM(bank_kustodian IS NULL), SUM(bank_kustodian IS NOT NULL AND TRIM(bank_kustodian) = '') FROM winandaport
UNION ALL
SELECT 'produk_reksa_dana', SUM(produk_reksa_dana IS NULL), SUM(produk_reksa_dana IS NOT NULL AND TRIM(produk_reksa_dana) = '') FROM winandaport
UNION ALL
SELECT 'tipe_reksa_dana', SUM(tipe_reksa_dana IS NULL), SUM(tipe_reksa_dana IS NOT NULL AND TRIM(tipe_reksa_dana) = '') FROM winandaport
UNION ALL
SELECT 'denominasi', SUM(denominasi IS NULL), SUM(denominasi IS NOT NULL AND TRIM(denominasi) = '') FROM winandaport
UNION ALL
SELECT 'nab', SUM(nab IS NULL), 0 FROM winandaport
UNION ALL
SELECT 'unit_penyertaan', SUM(unit_penyertaan IS NULL), 0 FROM winandaport
UNION ALL
SELECT 'nab_per_unit', SUM(nab_per_unit IS NULL), 0 FROM winandaport;
-- 4.2 PEMERIKSAAN DATA DUPLIKAT
WITH data_duplikat AS (
    SELECT tahun, bulan, tanggal, tanggal_lengkap, manajer_investasi, bank_kustodian,
           produk_reksa_dana, tipe_reksa_dana, denominasi, nab, unit_penyertaan, nab_per_unit,
           COUNT(*) AS jumlah_baris
    FROM winandaport
    GROUP BY tahun, bulan, tanggal, tanggal_lengkap, manajer_investasi, bank_kustodian,
             produk_reksa_dana, tipe_reksa_dana, denominasi, nab, unit_penyertaan, nab_per_unit
    HAVING COUNT(*) > 1)
SELECT COUNT(*) AS jumlah_kelompok_duplikat,
       SUM(jumlah_baris) AS total_baris_dalam_kelompok,
       SUM(jumlah_baris - 1) AS jumlah_baris_duplikat_berlebih
FROM data_duplikat;
-- DETAIL DATA DUPLIKAT
SELECT tahun, bulan, tanggal, tanggal_lengkap, manajer_investasi, bank_kustodian,
       produk_reksa_dana, tipe_reksa_dana, denominasi, nab, unit_penyertaan, nab_per_unit,
       COUNT(*) AS jumlah_pengulangan
FROM winandaport
GROUP BY tahun, bulan, tanggal, tanggal_lengkap, manajer_investasi, bank_kustodian,
         produk_reksa_dana, tipe_reksa_dana, denominasi, nab, unit_penyertaan, nab_per_unit
HAVING COUNT(*) > 1
ORDER BY jumlah_pengulangan DESC
LIMIT 20;
-- 4.3 PEMERIKSAAN TIPE DATA
SELECT COLUMN_NAME AS nama_kolom,
       DATA_TYPE AS tipe_data,
       COLUMN_TYPE AS detail_tipe_data,
       IS_NULLABLE AS dapat_null,
       COLUMN_KEY AS kunci_kolom
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'datadb'
  AND TABLE_NAME = 'winandaport'
ORDER BY ORDINAL_POSITION;
-- 4.4 PEMERIKSAAN KONSISTENSI DATA
-- A. KONSISTENSI KOMPONEN TANGGAL
SELECT COUNT(*) AS total_baris,
       SUM(tanggal_lengkap IS NULL) AS tanggal_lengkap_kosong,
       SUM(tanggal_lengkap IS NOT NULL AND (tahun <> YEAR(tanggal_lengkap)
           OR bulan <> MONTH(tanggal_lengkap)
           OR tanggal <> DAY(tanggal_lengkap))) AS tanggal_tidak_konsisten,
       SUM(tanggal_lengkap IS NOT NULL AND tahun = YEAR(tanggal_lengkap)
           AND bulan = MONTH(tanggal_lengkap)
           AND tanggal = DAY(tanggal_lengkap)) AS tanggal_konsisten
FROM winandaport;
-- B. KONSISTENSI NAB PER UNIT
SELECT COUNT(*) AS total_baris,
       SUM(unit_penyertaan > 0 AND nab > 0) AS data_dapat_diperiksa,
       SUM(unit_penyertaan > 0 AND nab > 0
           AND ABS(nab_per_unit - nab / unit_penyertaan) <= 0.01) AS data_konsisten,
       SUM(unit_penyertaan > 0 AND nab > 0
           AND ABS(nab_per_unit - nab / unit_penyertaan) > 0.01) AS data_tidak_konsisten,
       SUM(unit_penyertaan = 0) AS unit_penyertaan_nol,
       SUM(nab = 0) AS nab_nol
FROM winandaport;
-- C. KONSISTENSI POLA NILAI NOL
SELECT
    SUM(nab = 0 AND unit_penyertaan = 0 AND nab_per_unit = 0) AS seluruh_nilai_nol,
    SUM(nab > 0 AND unit_penyertaan = 0) AS nab_positif_unit_nol,
    SUM(nab = 0 AND unit_penyertaan > 0) AS nab_nol_unit_positif,
    SUM(nab > 0 AND unit_penyertaan > 0 AND nab_per_unit = 0) AS nab_unit_positif_nab_per_unit_nol,
    SUM(nab < 0 OR unit_penyertaan < 0 OR nab_per_unit < 0) AS nilai_negatif
FROM winandaport;
-- 4.5 PEMERIKSAAN NILAI NUMERIK TIDAK WAJAR
-- A. IDENTIFIKASI NILAI NEGATIF DAN NOL
SELECT
    COUNT(*) AS total_baris,
    SUM(nab < 0) AS nab_negatif,
    SUM(unit_penyertaan < 0) AS unit_penyertaan_negatif,
    SUM(nab_per_unit < 0) AS nab_per_unit_negatif,
    SUM(nab = 0) AS nab_nol,
    SUM(unit_penyertaan = 0) AS unit_penyertaan_nol,
    SUM(nab_per_unit = 0) AS nab_per_unit_nol,
    SUM(nab = 0 AND unit_penyertaan = 0 AND nab_per_unit = 0) AS seluruh_nilai_nol,
    SUM(nab > 0 AND unit_penyertaan = 0) AS nab_positif_unit_nol,
    SUM(nab = 0 AND unit_penyertaan > 0) AS nab_nol_unit_positif
FROM winandaport;
-- B. STATISTIK RENTANG NILAI NUMERIK
SELECT
    MIN(nab) AS nab_minimum,
    MAX(nab) AS nab_maksimum,
    AVG(nab) AS nab_rata_rata,
    MIN(unit_penyertaan) AS unit_minimum,
    MAX(unit_penyertaan) AS unit_maksimum,
    AVG(unit_penyertaan) AS unit_rata_rata,
    MIN(nab_per_unit) AS nab_per_unit_minimum,
    MAX(nab_per_unit) AS nab_per_unit_maksimum,
    AVG(nab_per_unit) AS nab_per_unit_rata_rata
FROM winandaport;
-- C. DETAIL NILAI NUMERIK YANG PERLU DITELUSURI
SELECT tanggal_lengkap, manajer_investasi, bank_kustodian, produk_reksa_dana,
       tipe_reksa_dana, denominasi, nab, unit_penyertaan, nab_per_unit
FROM winandaport
WHERE nab < 0
   OR unit_penyertaan < 0
   OR nab_per_unit < 0
   OR (nab > 0 AND unit_penyertaan = 0)
   OR (nab = 0 AND unit_penyertaan > 0)
ORDER BY tanggal_lengkap DESC
LIMIT 50;
-- 4.6 VALIDASI RENTANG TANGGAL
-- A. RINGKASAN RENTANG TANGGAL
SELECT
    COUNT(*) AS total_baris,
    MIN(tanggal_lengkap) AS tanggal_awal,
    MAX(tanggal_lengkap) AS tanggal_akhir,
    COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal_unik,
    COUNT(DISTINCT DATE_FORMAT(tanggal_lengkap, '%Y-%m')) AS jumlah_periode_bulanan,
    COUNT(DISTINCT YEAR(tanggal_lengkap)) AS jumlah_tahun,
    SUM(tanggal_lengkap IS NULL) AS tanggal_kosong,
    SUM(tanggal_lengkap > CURDATE()) AS tanggal_masa_depan,
    SUM(tanggal_lengkap IS NOT NULL AND tanggal_lengkap < '1900-01-01') AS tanggal_sebelum_1900
FROM winandaport;
-- B. DISTRIBUSI DATA BERDASARKAN TAHUN
SELECT YEAR(tanggal_lengkap) AS tahun,
       COUNT(*) AS jumlah_baris,
       COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal,
       MIN(tanggal_lengkap) AS tanggal_awal,
       MAX(tanggal_lengkap) AS tanggal_akhir
FROM winandaport
WHERE tanggal_lengkap IS NOT NULL
GROUP BY YEAR(tanggal_lengkap)
ORDER BY tahun;
-- C. DISTRIBUSI DATA BERDASARKAN PERIODE BULANAN
SELECT DATE_FORMAT(tanggal_lengkap, '%Y-%m') AS periode_bulan,
       COUNT(*) AS jumlah_baris,
       COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal,
       MAX(tanggal_lengkap) AS tanggal_snapshot
FROM winandaport
WHERE tanggal_lengkap IS NOT NULL
GROUP BY DATE_FORMAT(tanggal_lengkap, '%Y-%m')
ORDER BY periode_bulan;

USE datadb;
-- ---------------------------------------------------------
-- 5. DATA CLEANING
-- 5.1 MEMBUAT SALINAN DATASET
CREATE TABLE winandaport_cleaning LIKE winandaport;
INSERT INTO winandaport_cleaning
SELECT *
FROM winandaport;
-- VALIDASI JUMLAH DATA SALINAN
SELECT
    (SELECT COUNT(*) FROM winandaport) AS jumlah_data_sumber,
    (SELECT COUNT(*) FROM winandaport_cleaning) AS jumlah_data_salinan;
-- 5.2 STANDARDISASI NAMA KOLOM
ALTER TABLE winandaport_cleaning
RENAME COLUMN manajer_investasi TO nama_manajer_investasi,
RENAME COLUMN bank_kustodian TO nama_bank_kustodian,
RENAME COLUMN produk_reksa_dana TO nama_produk_reksa_dana,
RENAME COLUMN tipe_reksa_dana TO jenis_reksa_dana;
-- 5.3 STANDARDISASI FORMAT TANGGAL
-- MEMASTIKAN TIPE DATA TANGGAL
SELECT COLUMN_NAME, DATA_TYPE, COLUMN_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'datadb'
  AND TABLE_NAME = 'winandaport_cleaning'
  AND COLUMN_NAME IN ('tahun', 'bulan', 'tanggal', 'tanggal_lengkap');
-- MENYERAGAMKAN TIPE TANGGAL LENGKAP MENJADI DATE
ALTER TABLE winandaport_cleaning
MODIFY COLUMN tanggal_lengkap DATE;
-- VALIDASI FORMAT DAN RENTANG TANGGAL
SELECT
    MIN(tanggal_lengkap) AS tanggal_awal,
    MAX(tanggal_lengkap) AS tanggal_akhir,
    COUNT(*) AS total_baris,
    SUM(tanggal_lengkap IS NULL) AS tanggal_kosong
FROM winandaport_cleaning;
-- 5.4 STANDARDISASI KOLOM KATEGORIKAL
-- MENGHAPUS SPASI DI AWAL DAN AKHIR SERTA MENYERAGAMKAN SPASI GANDA
UPDATE winandaport_cleaning
SET
    nama_manajer_investasi = NULLIF(TRIM(nama_manajer_investasi), ''),
    nama_bank_kustodian = NULLIF(TRIM(nama_bank_kustodian), ''),
    nama_produk_reksa_dana = NULLIF(TRIM(nama_produk_reksa_dana), ''),
    jenis_reksa_dana = NULLIF(TRIM(jenis_reksa_dana), ''),
    denominasi = NULLIF(UPPER(TRIM(denominasi)), '');
-- MEMERIKSA JUMLAH KATEGORI SETELAH STANDARDISASI
SELECT
    COUNT(DISTINCT nama_manajer_investasi) AS jumlah_manajer_investasi,
    COUNT(DISTINCT nama_bank_kustodian) AS jumlah_bank_kustodian,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT jenis_reksa_dana) AS jumlah_jenis_reksa_dana,
    COUNT(DISTINCT denominasi) AS jumlah_denominasi
FROM winandaport_cleaning;
-- MEMERIKSA NILAI KATEGORIKAL YANG MASIH KOSONG
SELECT
    SUM(nama_manajer_investasi IS NULL OR TRIM(nama_manajer_investasi) = '') AS mi_kosong,
    SUM(nama_bank_kustodian IS NULL OR TRIM(nama_bank_kustodian) = '') AS bank_kustodian_kosong,
    SUM(nama_produk_reksa_dana IS NULL OR TRIM(nama_produk_reksa_dana) = '') AS produk_kosong,
    SUM(jenis_reksa_dana IS NULL OR TRIM(jenis_reksa_dana) = '') AS jenis_reksa_dana_kosong,
    SUM(denominasi IS NULL OR TRIM(denominasi) = '') AS denominasi_kosong
FROM winandaport_cleaning;
-- 5.5 MEMBENTUK PERIODE BULAN
-- MENAMBAHKAN KOLOM PERIODE BULAN
ALTER TABLE winandaport_cleaning
ADD COLUMN periode_bulan DATE;
-- MENGISI PERIODE BULAN BERDASARKAN TANGGAL LENGKAP
UPDATE winandaport_cleaning
SET periode_bulan = DATE_SUB(
    tanggal_lengkap,
    INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY)
WHERE tanggal_lengkap IS NOT NULL;
-- VALIDASI PERIODE BULAN
SELECT
    MIN(periode_bulan) AS periode_awal,
    MAX(periode_bulan) AS periode_akhir,
    COUNT(DISTINCT periode_bulan) AS jumlah_periode_bulanan,
    SUM(periode_bulan IS NULL) AS periode_kosong
FROM winandaport_cleaning;
-- 5.6 PEMERIKSAAN ULANG HASIL PEMBERSIHAN
-- A. PEMERIKSAAN STRUKTUR KOLOM
SELECT
    ORDINAL_POSITION AS urutan,
    COLUMN_NAME AS nama_kolom,
    DATA_TYPE AS tipe_data,
    COLUMN_TYPE AS detail_tipe_data,
    IS_NULLABLE AS dapat_null,
    COLUMN_KEY AS kunci_kolom
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'datadb'
  AND TABLE_NAME = 'winandaport_cleaning'
ORDER BY ORDINAL_POSITION;
-- B. PEMERIKSAAN MISSING VALUES
SELECT
    SUM(tahun IS NULL) AS tahun_kosong,
    SUM(bulan IS NULL) AS bulan_kosong,
    SUM(tanggal IS NULL) AS tanggal_kosong,
    SUM(tanggal_lengkap IS NULL) AS tanggal_lengkap_kosong,
    SUM(nama_manajer_investasi IS NULL) AS mi_kosong,
    SUM(nama_bank_kustodian IS NULL) AS bank_kustodian_kosong,
    SUM(nama_produk_reksa_dana IS NULL) AS produk_kosong,
    SUM(jenis_reksa_dana IS NULL) AS jenis_reksa_dana_kosong,
    SUM(denominasi IS NULL) AS denominasi_kosong,
    SUM(nab IS NULL) AS nab_kosong,
    SUM(unit_penyertaan IS NULL) AS unit_penyertaan_kosong,
    SUM(nab_per_unit IS NULL) AS nab_per_unit_kosong,
    SUM(periode_bulan IS NULL) AS periode_bulan_kosong
FROM winandaport_cleaning;
-- C. PEMERIKSAAN KONSISTENSI TANGGAL DAN PERIODE
SELECT
    COUNT(*) AS total_baris,
    SUM(tanggal_lengkap IS NOT NULL AND
        (tahun <> YEAR(tanggal_lengkap)
         OR bulan <> MONTH(tanggal_lengkap)
         OR tanggal <> DAYOFMONTH(tanggal_lengkap))) AS tanggal_tidak_konsisten,
    SUM(periode_bulan IS NOT NULL AND
        periode_bulan <> DATE_SUB(tanggal_lengkap,
        INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY)) AS periode_tidak_konsisten
FROM winandaport_cleaning;
-- D. PEMERIKSAAN SPASI KOLOM KATEGORIKAL
SELECT
    SUM(nama_manajer_investasi <> TRIM(nama_manajer_investasi)) AS mi_masih_berspasi,
    SUM(nama_bank_kustodian <> TRIM(nama_bank_kustodian)) AS bank_masih_berspasi,
    SUM(nama_produk_reksa_dana <> TRIM(nama_produk_reksa_dana)) AS produk_masih_berspasi,
    SUM(jenis_reksa_dana <> TRIM(jenis_reksa_dana)) AS jenis_masih_berspasi,
    SUM(denominasi <> TRIM(denominasi)) AS denominasi_masih_berspasi
FROM winandaport_cleaning;
-- E. PEMERIKSAAN DATA DUPLIKAT
SELECT COUNT(*) AS jumlah_kelompok_duplikat,
       SUM(jumlah_baris) AS total_baris_dalam_kelompok,
       SUM(jumlah_baris - 1) AS jumlah_baris_duplikat_berlebih
FROM (
    SELECT tahun, bulan, tanggal, tanggal_lengkap, nama_manajer_investasi,
           nama_bank_kustodian, nama_produk_reksa_dana, jenis_reksa_dana,
           denominasi, nab, unit_penyertaan, nab_per_unit, periode_bulan,
           COUNT(*) AS jumlah_baris
    FROM winandaport_cleaning
    GROUP BY tahun, bulan, tanggal, tanggal_lengkap, nama_manajer_investasi,
             nama_bank_kustodian, nama_produk_reksa_dana, jenis_reksa_dana,
             denominasi, nab, unit_penyertaan, nab_per_unit, periode_bulan
    HAVING COUNT(*) > 1) AS data_duplikat;
-- 5.7 HASIL AWAL DATASET BERSIH
SELECT
    COUNT(*) AS total_baris,
    COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal,
    COUNT(DISTINCT periode_bulan) AS jumlah_periode_bulanan,
    MIN(tanggal_lengkap) AS tanggal_awal,
    MAX(tanggal_lengkap) AS tanggal_akhir,
    COUNT(DISTINCT nama_manajer_investasi) AS jumlah_manajer_investasi,
    COUNT(DISTINCT nama_bank_kustodian) AS jumlah_bank_kustodian,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT jenis_reksa_dana) AS jumlah_jenis_reksa_dana,
    COUNT(DISTINCT denominasi) AS jumlah_denominasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan
FROM winandaport_cleaning;
-- DISTRIBUSI DATASET BERSIH BERDASARKAN PERIODE BULAN
SELECT
    periode_bulan,
    COUNT(*) AS jumlah_baris,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan
FROM winandaport_cleaning
WHERE periode_bulan IS NOT NULL
GROUP BY periode_bulan
ORDER BY periode_bulan;

USE datadb;
-- ---------------------------------------------------------
-- DATA VALIDATION
-- 6.1 VALIDASI DATA SUMBER
SELECT COUNT(*) AS total_baris_sumber,
       COUNT(tanggal_lengkap) AS tanggal_terisi,
       SUM(tanggal_lengkap IS NULL) AS tanggal_kosong,
       MIN(tanggal_lengkap) AS tanggal_awal,
       MAX(tanggal_lengkap) AS tanggal_terakhir,
       COUNT(DISTINCT DATE_FORMAT(tanggal_lengkap, '%Y-%m')) AS jumlah_periode_bulan
FROM winandaport;
SELECT COUNT(*) AS jumlah_tanggal_di_luar_periode
FROM winandaport
WHERE tanggal_lengkap < '2013-01-31'
   OR tanggal_lengkap > '2026-05-29';
-- 6.2 MEMBUAT TABEL HASIL TRANSFORMASI
DROP TABLE IF EXISTS winandaport_transformed;
CREATE TABLE winandaport_transformed (
    id BIGINT PRIMARY KEY,
    tahun INT,
    bulan INT,
    tanggal INT,
    tanggal_lengkap DATE,
    nama_manajer_investasi VARCHAR(255),
    nama_bank_kustodian VARCHAR(255),
    nama_produk_reksa_dana VARCHAR(500),
    jenis_reksa_dana VARCHAR(100),
    denominasi VARCHAR(20),
    nab DECIMAL(30,2),
    unit_penyertaan DECIMAL(30,2),
    nab_per_unit DECIMAL(20,8),
    periode_bulan DATE);
-- 6.3 INSERT DAN TRANSFORMASI DATA
INSERT INTO winandaport_transformed (
    id,
    tahun,
    bulan,
    tanggal,
    tanggal_lengkap,
    nama_manajer_investasi,
    nama_bank_kustodian,
    nama_produk_reksa_dana,
    jenis_reksa_dana,
    denominasi,
    nab,
    unit_penyertaan,
    nab_per_unit,
    periode_bulan)
SELECT
    id,
    tahun,
    bulan,
    tanggal,
    tanggal_lengkap,
    NULLIF(TRIM(manajer_investasi), ''),
    NULLIF(TRIM(bank_kustodian), ''),
    NULLIF(TRIM(produk_reksa_dana), ''),
    NULLIF(TRIM(tipe_reksa_dana), ''),
    UPPER(NULLIF(TRIM(denominasi), '')),
    nab,
    unit_penyertaan,
    nab_per_unit,
    DATE_SUB(tanggal_lengkap, INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY)
FROM winandaport;
-- 6.4 VALIDASI JUMLAH DAN STRUKTUR DATA
SELECT COUNT(*) AS total_baris_transformasi,
       COUNT(DISTINCT id) AS jumlah_id_unik,
       COUNT(DISTINCT tanggal_lengkap) AS jumlah_tanggal,
       COUNT(DISTINCT periode_bulan) AS jumlah_periode_bulan,
       MIN(tanggal_lengkap) AS tanggal_awal,
       MAX(tanggal_lengkap) AS tanggal_terakhir
FROM winandaport_transformed;
DESCRIBE winandaport_transformed;
SELECT *
FROM winandaport_transformed
ORDER BY tanggal_lengkap
LIMIT 10;
-- 6.5 VALIDASI NILAI KOSONG DAN KATEGORI
SELECT
    SUM(tanggal_lengkap IS NULL) AS tanggal_kosong,
    SUM(nama_manajer_investasi IS NULL) AS mi_kosong,
    SUM(nama_bank_kustodian IS NULL) AS bk_kosong,
    SUM(nama_produk_reksa_dana IS NULL) AS produk_kosong,
    SUM(jenis_reksa_dana IS NULL) AS jenis_kosong,
    SUM(denominasi IS NULL) AS denominasi_kosong,
    SUM(nab IS NULL) AS nab_kosong,
    SUM(unit_penyertaan IS NULL) AS unit_kosong,
    SUM(nab_per_unit IS NULL) AS nab_per_unit_kosong
FROM winandaport_transformed;
SELECT jenis_reksa_dana, COUNT(*) AS jumlah_baris
FROM winandaport_transformed
GROUP BY jenis_reksa_dana
ORDER BY jumlah_baris DESC;
SELECT denominasi, COUNT(*) AS jumlah_baris
FROM winandaport_transformed
GROUP BY denominasi
ORDER BY jumlah_baris DESC;
-- 6.6 VALIDASI NILAI FINANSIAL
SELECT
    SUM(nab = 0) AS nab_nol,
    SUM(nab < 0) AS nab_negatif,
    SUM(unit_penyertaan = 0) AS unit_nol,
    SUM(unit_penyertaan < 0) AS unit_negatif,
    SUM(nab_per_unit = 0) AS nab_per_unit_nol,
    SUM(nab_per_unit < 0) AS nab_per_unit_negatif
FROM winandaport_transformed;
SELECT
    CASE
        WHEN nab > 0 AND unit_penyertaan > 0 THEN 'NAB Positif dan Unit Positif'
        WHEN nab = 0 AND unit_penyertaan = 0 THEN 'NAB Nol dan Unit Nol'
        WHEN nab > 0 AND unit_penyertaan = 0 THEN 'NAB Positif dan Unit Nol'
        WHEN nab = 0 AND unit_penyertaan > 0 THEN 'NAB Nol dan Unit Positif'
        ELSE 'Kondisi Lainnya'
    END AS kondisi_data,
    COUNT(*) AS jumlah_baris
FROM winandaport_transformed
GROUP BY kondisi_data
ORDER BY jumlah_baris DESC;
SELECT
    COUNT(*) AS jumlah_data_yang_diperiksa,
    SUM(ROUND(nab_per_unit, 4) = ROUND(nab / NULLIF(unit_penyertaan, 0), 4)) AS sesuai,
    SUM(ROUND(nab_per_unit, 4) <> ROUND(nab / NULLIF(unit_penyertaan, 0), 4)) AS tidak_sesuai
FROM winandaport_transformed
WHERE nab > 0 AND unit_penyertaan > 0;
-- 6.7 VALIDASI DUPLIKASI DATA
SELECT
    COUNT(*) AS jumlah_kelompok_duplikat,
    SUM(jumlah_baris) AS jumlah_baris_dalam_kelompok_duplikat,
    SUM(jumlah_baris - 1) AS jumlah_baris_duplikat_berlebih
FROM (
    SELECT COUNT(*) AS jumlah_baris
    FROM winandaport_transformed
    GROUP BY
        tahun,
        bulan,
        tanggal,
        tanggal_lengkap,
        nama_manajer_investasi,
        nama_bank_kustodian,
        nama_produk_reksa_dana,
        jenis_reksa_dana,
        denominasi,
        nab,
        unit_penyertaan,
        nab_per_unit,
        periode_bulan
    HAVING COUNT(*) > 1) AS data_duplikat;
SELECT
    tanggal_lengkap,
    nama_manajer_investasi,
    nama_bank_kustodian,
    nama_produk_reksa_dana,
    denominasi,
    nab,
    unit_penyertaan,
    nab_per_unit,
    COUNT(*) AS jumlah_duplikasi
FROM winandaport_transformed
GROUP BY
    tanggal_lengkap,
    nama_manajer_investasi,
    nama_bank_kustodian,
    nama_produk_reksa_dana,
    denominasi,
    nab,
    unit_penyertaan,
    nab_per_unit
HAVING COUNT(*) > 1
ORDER BY jumlah_duplikasi DESC
LIMIT 20;
-- 6.8 VALIDASI PERIODE BULAN DAN PERBANDINGAN SUMBER
SELECT
    COUNT(*) AS jumlah_data,
    SUM(periode_bulan IS NULL) AS periode_bulan_kosong,
    SUM(periode_bulan <> DATE_SUB(tanggal_lengkap, INTERVAL DAYOFMONTH(tanggal_lengkap) - 1 DAY)) AS periode_tidak_sesuai
FROM winandaport_transformed;
SELECT
    (SELECT COUNT(*) FROM winandaport) AS total_data_sumber,
    (SELECT COUNT(*) FROM winandaport_transformed) AS total_data_transformasi,
    (SELECT SUM(nab) FROM winandaport) AS total_nab_sumber,
    (SELECT SUM(nab) FROM winandaport_transformed) AS total_nab_transformasi,
    (SELECT SUM(unit_penyertaan) FROM winandaport) AS total_unit_sumber,
    (SELECT SUM(unit_penyertaan) FROM winandaport_transformed) AS total_unit_transformasi;
    
USE datadb;
-- ---------------------------------------------------------
-- 7. BUSINESS ANALYSIS
-- 7.1 MENENTUKAN SNAPSHOT TERBARU
SET @snapshot_terbaru = (
    SELECT MAX(tanggal_lengkap)
    FROM winandaport_transformed);
SET @bulan_perbandingan = MONTH(@snapshot_terbaru);
SELECT
    @snapshot_terbaru AS tanggal_snapshot_terbaru,
    @bulan_perbandingan AS bulan_perbandingan;
-- 7.2 KPI REKSA DANA BERDASARKAN DENOMINASI
SELECT
    tanggal_lengkap AS tanggal_snapshot,
    denominasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    COUNT(DISTINCT nama_manajer_investasi) AS jumlah_manajer_investasi,
    COUNT(*) AS jumlah_baris
FROM winandaport_transformed
WHERE tanggal_lengkap = @snapshot_terbaru
GROUP BY tanggal_lengkap, denominasi
ORDER BY denominasi;
-- 7.3 PERKEMBANGAN NAB DAN UNIT PENYERTAAN BULANAN
WITH tanggal_terakhir_bulanan AS (
    SELECT
        periode_bulan,
        denominasi,
        MAX(tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport_transformed
    GROUP BY periode_bulan, denominasi)
SELECT
    t.periode_bulan,
    t.tanggal_snapshot,
    r.denominasi,
    SUM(r.nab) AS total_nab,
    SUM(r.unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT r.nama_produk_reksa_dana) AS jumlah_produk_reksa_dana
FROM tanggal_terakhir_bulanan t
JOIN winandaport_transformed r
    ON r.tanggal_lengkap = t.tanggal_snapshot
   AND r.denominasi = t.denominasi
GROUP BY t.periode_bulan, t.tanggal_snapshot, r.denominasi
ORDER BY t.periode_bulan, r.denominasi;
-- 7.4 PERTUMBUHAN NAB DAN UNIT PENYERTAAN TAHUNAN
WITH tanggal_snapshot_tahunan AS (
    SELECT
        YEAR(tanggal_lengkap) AS tahun,
        denominasi,
        MAX(tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport_transformed
    WHERE MONTH(tanggal_lengkap) = @bulan_perbandingan
    GROUP BY YEAR(tanggal_lengkap), denominasi),
agregat_tahunan AS (
    SELECT
        YEAR(r.tanggal_lengkap) AS tahun,
        r.denominasi,
        SUM(r.nab) AS total_nab,
        SUM(r.unit_penyertaan) AS total_unit_penyertaan
    FROM tanggal_snapshot_tahunan t
    JOIN winandaport_transformed r
        ON r.tanggal_lengkap = t.tanggal_snapshot
       AND r.denominasi = t.denominasi
    GROUP BY YEAR(r.tanggal_lengkap), r.denominasi)
SELECT
    a.tahun,
    a.denominasi,
    a.total_nab,
    b.total_nab AS nab_tahun_sebelumnya,
    ROUND((a.total_nab - b.total_nab) * 100.0 / NULLIF(b.total_nab, 0), 2) AS pertumbuhan_nab_persen,
    a.total_unit_penyertaan,
    b.total_unit_penyertaan AS unit_tahun_sebelumnya,
    ROUND((a.total_unit_penyertaan - b.total_unit_penyertaan) * 100.0 / NULLIF(b.total_unit_penyertaan, 0), 2) AS pertumbuhan_unit_persen
FROM agregat_tahunan a
LEFT JOIN agregat_tahunan b
    ON b.tahun = a.tahun - 1
   AND b.denominasi = a.denominasi
ORDER BY a.tahun, a.denominasi;
-- 7.5 DISTRIBUSI BERDASARKAN JENIS REKSA DANA
SELECT
    denominasi,
    jenis_reksa_dana,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = @snapshot_terbaru
GROUP BY denominasi, jenis_reksa_dana
ORDER BY denominasi, total_nab DESC;
-- 7.6 DISTRIBUSI BERDASARKAN DENOMINASI
-- ---------------------------------------------------------
SELECT
    denominasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat
FROM winandaport_transformed
WHERE tanggal_lengkap = @snapshot_terbaru
GROUP BY denominasi
ORDER BY total_nab DESC;
-- 7.7 DISTRIBUSI BERDASARKAN MANAJER INVESTASI
SELECT
    denominasi,
    nama_manajer_investasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = @snapshot_terbaru
GROUP BY denominasi, nama_manajer_investasi
ORDER BY denominasi, total_nab DESC;
-- 7.8 DISTRIBUSI BERDASARKAN PRODUK REKSA DANA
SELECT
    denominasi,
    nama_produk_reksa_dana,
    nama_manajer_investasi,
    jenis_reksa_dana,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = @snapshot_terbaru
GROUP BY
    denominasi,
    nama_produk_reksa_dana,
    nama_manajer_investasi,
    jenis_reksa_dana
ORDER BY denominasi, total_nab DESC;
-- 7.9 DISTRIBUSI BERDASARKAN BANK KUSTODIAN
SELECT
    denominasi,
    nama_bank_kustodian,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = @snapshot_terbaru
GROUP BY denominasi, nama_bank_kustodian
ORDER BY denominasi, total_nab DESC;

USE datadb;
-- ---------------------------------------------------------
-- 8. SQL VIEW
-- 8.1 VIEW KPI REKSA DANA
CREATE OR REPLACE VIEW vw_01_kpi_reksa_dana AS
SELECT
    tanggal_lengkap AS tanggal_snapshot,
    denominasi,
    SUM(nab) AS total_nab_kpi,
    SUM(unit_penyertaan) AS total_unit_penyertaan_kpi,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana_kpi,
    COUNT(DISTINCT nama_manajer_investasi) AS jumlah_manajer_investasi_kpi
FROM winandaport_transformed
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed)
GROUP BY tanggal_lengkap, denominasi;
-- 8.2 VIEW PERKEMBANGAN NAB DAN UNIT PENYERTAAN
CREATE OR REPLACE VIEW vw_02_perkembangan_nab_unit AS
WITH tanggal_terakhir_bulanan AS (
    SELECT
        periode_bulan,
        denominasi,
        MAX(tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport_transformed
    GROUP BY periode_bulan, denominasi)
SELECT
    t.periode_bulan,
    t.tanggal_snapshot,
    r.denominasi,
    SUM(r.nab) AS total_nab_bulanan,
    SUM(r.unit_penyertaan) AS total_unit_penyertaan_bulanan,
    COUNT(DISTINCT r.nama_produk_reksa_dana) AS jumlah_produk_reksa_dana_bulanan
FROM tanggal_terakhir_bulanan t
JOIN winandaport_transformed r
    ON r.tanggal_lengkap = t.tanggal_snapshot
   AND r.denominasi = t.denominasi
GROUP BY t.periode_bulan, t.tanggal_snapshot, r.denominasi;
-- 8.3 VIEW PERTUMBUHAN NAB DAN UNIT PENYERTAAN
CREATE OR REPLACE VIEW vw_03_pertumbuhan_nab_unit AS
WITH bulan_terbaru AS (
    SELECT MONTH(MAX(tanggal_lengkap)) AS bulan_perbandingan
    FROM winandaport_transformed),
tanggal_snapshot_tahunan AS (
    SELECT
        YEAR(r.tanggal_lengkap) AS tahun,
        r.denominasi,
        MAX(r.tanggal_lengkap) AS tanggal_snapshot
    FROM winandaport_transformed r
    CROSS JOIN bulan_terbaru b
    WHERE MONTH(r.tanggal_lengkap) = b.bulan_perbandingan
    GROUP BY YEAR(r.tanggal_lengkap), r.denominasi
),
agregat_tahunan AS (
    SELECT
        YEAR(r.tanggal_lengkap) AS tahun,
        r.denominasi,
        SUM(r.nab) AS total_nab,
        SUM(r.unit_penyertaan) AS total_unit_penyertaan
    FROM tanggal_snapshot_tahunan t
    JOIN winandaport_transformed r
        ON r.tanggal_lengkap = t.tanggal_snapshot
       AND r.denominasi = t.denominasi
    GROUP BY YEAR(r.tanggal_lengkap), r.denominasi)
SELECT
    a.tahun,
    a.denominasi,
    a.total_nab,
    b.total_nab AS nab_tahun_sebelumnya,
    ROUND((a.total_nab - b.total_nab) * 100.0 / NULLIF(b.total_nab, 0), 2) AS pertumbuhan_nab_persen,
    a.total_unit_penyertaan,
    b.total_unit_penyertaan AS unit_tahun_sebelumnya,
    ROUND((a.total_unit_penyertaan - b.total_unit_penyertaan) * 100.0 / NULLIF(b.total_unit_penyertaan, 0), 2) AS pertumbuhan_unit_persen
FROM agregat_tahunan a
LEFT JOIN agregat_tahunan b
    ON b.tahun = a.tahun - 1
   AND b.denominasi = a.denominasi;
-- 8.4 VIEW DISTRIBUSI BERDASARKAN JENIS REKSA DANA
CREATE OR REPLACE VIEW vw_04_distribusi_jenis_reksa_dana AS
SELECT
    denominasi,
    jenis_reksa_dana,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed)
GROUP BY denominasi, jenis_reksa_dana;
-- 8.5 VIEW DISTRIBUSI BERDASARKAN DENOMINASI
CREATE OR REPLACE VIEW vw_05_distribusi_denominasi AS
SELECT
    tanggal_lengkap AS tanggal_snapshot,
    denominasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat
FROM winandaport_transformed
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed)
GROUP BY tanggal_lengkap, denominasi;
-- 8.6 VIEW DISTRIBUSI BERDASARKAN MANAJER INVESTASI
CREATE OR REPLACE VIEW vw_06_distribusi_manajer_investasi AS
SELECT
    denominasi,
    nama_manajer_investasi,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed)
GROUP BY denominasi, nama_manajer_investasi;
-- 8.7 VIEW DISTRIBUSI BERDASARKAN PRODUK REKSA DANA
CREATE OR REPLACE VIEW vw_07_distribusi_produk_reksa_dana AS
SELECT
    denominasi,
    nama_produk_reksa_dana,
    nama_manajer_investasi,
    jenis_reksa_dana,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed)
GROUP BY
    denominasi,
    nama_produk_reksa_dana,
    nama_manajer_investasi,
    jenis_reksa_dana;
-- 8.8 VIEW DISTRIBUSI BERDASARKAN BANK KUSTODIAN
CREATE OR REPLACE VIEW vw_08_distribusi_bank_kustodian AS
SELECT
    denominasi,
    nama_bank_kustodian,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    ROUND(SUM(nab) / NULLIF(SUM(unit_penyertaan), 0), 8) AS nab_per_unit_agregat,
    ROUND(SUM(nab) * 100.0 / NULLIF(SUM(SUM(nab)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_nab_persen,
    ROUND(SUM(unit_penyertaan) * 100.0 / NULLIF(SUM(SUM(unit_penyertaan)) OVER (PARTITION BY denominasi), 0), 2) AS kontribusi_unit_persen
FROM winandaport_transformed
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed)
GROUP BY denominasi, nama_bank_kustodian;
-- 8.9 VERIFIKASI SELURUH VIEW
SHOW FULL TABLES IN datadb WHERE TABLE_TYPE = 'VIEW';
SELECT * FROM vw_01_kpi_reksa_dana;
SELECT * FROM vw_02_perkembangan_nab_unit
ORDER BY periode_bulan, denominasi;
SELECT * FROM vw_03_pertumbuhan_nab_unit
ORDER BY tahun, denominasi;
SELECT * FROM vw_04_distribusi_jenis_reksa_dana
ORDER BY denominasi, total_nab DESC;
SELECT * FROM vw_05_distribusi_denominasi
ORDER BY denominasi;
SELECT * FROM vw_06_distribusi_manajer_investasi
ORDER BY denominasi, total_nab DESC;
SELECT * FROM vw_07_distribusi_produk_reksa_dana
ORDER BY denominasi, total_nab DESC;
SELECT * FROM vw_08_distribusi_bank_kustodian
ORDER BY denominasi, total_nab DESC;


USE datadb;
-- ---------------------------------------------------------
-- 9. INSIGHT AND CONCLUSION
-- 9.1 RINGKASAN KONDISI PASAR SNAPSHOT TERBARU
-- 9.1.1 INDIKATOR UTAMA PASAR REKSA DANA
SELECT
    MAX(tanggal_lengkap) AS tanggal_snapshot,
    SUM(nab) AS total_nab,
    SUM(unit_penyertaan) AS total_unit_penyertaan,
    COUNT(DISTINCT nama_produk_reksa_dana) AS jumlah_produk_reksa_dana,
    (SELECT SUM(jumlah_mi) FROM (SELECT COUNT(DISTINCT nama_manajer_investasi) AS jumlah_mi FROM winandaport_transformed WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed) GROUP BY denominasi) AS mi_per_denominasi) AS jumlah_manajer_investasi,
    COUNT(DISTINCT nama_bank_kustodian) AS jumlah_bank_kustodian,
    COUNT(*) AS jumlah_baris
FROM winandaport_transformed
WHERE tanggal_lengkap = (SELECT MAX(tanggal_lengkap) FROM winandaport_transformed);
-- 9.1.2 DISTRIBUSI NAB BERDASARKAN JENIS REKSA DANA
SELECT
    tipe_rd,
    jumlah_produk,
    total_nab,
    total_unit_penyertaan,
    kontribusi_nab_persen
FROM vw_distribusi_jenis_reksadana
ORDER BY total_nab DESC;
-- 9.1.3 DISTRIBUSI NAB BERDASARKAN DENOMINASI
SELECT
    denominasi,
    jumlah_produk,
    total_nab,
    total_unit_penyertaan,
    kontribusi_nab_persen
FROM vw_distribusi_denominasi_reksadana
ORDER BY total_nab DESC;
-- 9.2 IDENTIFIKASI TEMUAN UTAMA
-- 9.2.1 JENIS REKSA DANA DENGAN NAB TERBESAR
SELECT
    tipe_rd,
    jumlah_produk,
    total_nab,
    kontribusi_nab_persen
FROM vw_distribusi_jenis_reksadana
ORDER BY total_nab DESC
LIMIT 1;
-- 9.2.2 DENOMINASI DENGAN NAB TERBESAR
SELECT
    denominasi,
    jumlah_produk,
    total_nab,
    kontribusi_nab_persen
FROM vw_distribusi_denominasi_reksadana
ORDER BY total_nab DESC
LIMIT 1;
-- 9.2.3 MANAJER INVESTASI DENGAN NAB TERBESAR
SELECT
    nama_mi,
    jumlah_produk,
    total_nab,
    kontribusi_nab_persen,
    nab_per_unit_agregat
FROM vw_kinerja_manajer_investasi
ORDER BY total_nab DESC
LIMIT 10;
-- 9.2.4 PRODUK REKSA DANA DENGAN NAB TERBESAR
SELECT
    produk_rd,
    nama_mi,
    nama_bk,
    tipe_rd,
    denominasi,
    nab,
    unit_penyertaan,
    nab_per_unit
FROM vw_produk_reksadana
ORDER BY nab DESC
LIMIT 10;
-- 9.2.5 PERIODE DENGAN NAB TERTINGGI
SELECT
    v.periode_bulan,
    v.tanggal_snapshot,
    v.total_nab,
    v.total_unit_penyertaan,
    v.jumlah_produk,
    (SELECT SUM(jumlah_mi) FROM (SELECT COUNT(DISTINCT nama_manajer_investasi) AS jumlah_mi FROM winandaport_transformed WHERE tanggal_lengkap = v.tanggal_snapshot GROUP BY denominasi) AS mi_per_denominasi) AS jumlah_manajer_investasi
FROM vw_perkembangan_nab v
ORDER BY v.total_nab DESC
LIMIT 1;
-- 9.2.6 PERIODE DENGAN NAB TERENDAH
SELECT
    v.periode_bulan,
    v.tanggal_snapshot,
    v.total_nab,
    v.total_unit_penyertaan,
    v.jumlah_produk,
    (SELECT SUM(jumlah_mi) FROM (SELECT COUNT(DISTINCT nama_manajer_investasi) AS jumlah_mi FROM winandaport_transformed WHERE tanggal_lengkap = v.tanggal_snapshot GROUP BY denominasi) AS mi_per_denominasi) AS jumlah_manajer_investasi
FROM vw_perkembangan_nab v
ORDER BY v.total_nab ASC
LIMIT 1;
-- 9.3 RINGKASAN INSIGHT UTAMA
-- 9.3.1 PERBANDINGAN PERTUMBUHAN NAB DAN UNIT PENYERTAAN
SELECT
    tahun,
    total_nab,
    total_unit_penyertaan,
    nab_tahun_sebelumnya,
    unit_tahun_sebelumnya,
    pertumbuhan_nab_persen,
    pertumbuhan_unit_persen
FROM vw_perbandingan_pertumbuhan_yoy
ORDER BY tahun DESC;
-- 9.3.2 PERTUMBUHAN NAB DAN UNIT PADA TAHUN TERAKHIR
SELECT
    tahun,
    total_nab,
    nab_tahun_sebelumnya,
    pertumbuhan_nab_persen
FROM vw_pertumbuhan_nab_yoy
ORDER BY tahun DESC
LIMIT 1;
SELECT
    tahun,
    total_unit_penyertaan,
    unit_tahun_sebelumnya,
    pertumbuhan_unit_persen
FROM vw_pertumbuhan_unit_yoy
ORDER BY tahun DESC
LIMIT 1;
-- 9.3.3 PERKEMBANGAN NAB PER UNIT
SELECT
    tahun,
    tanggal_snapshot,
    nab_per_unit_agregat,
    nab_per_unit_sebelumnya,
    pertumbuhan_nab_per_unit_persen
FROM vw_perkembangan_nab_per_unit
ORDER BY tahun DESC;
-- 9.3.4 PERKEMBANGAN NAB 12 PERIODE TERAKHIR
SELECT
    v.periode_bulan,
    v.tanggal_snapshot,
    v.total_nab,
    v.total_unit_penyertaan,
    v.jumlah_produk,
    (SELECT SUM(jumlah_mi) FROM (SELECT COUNT(DISTINCT nama_manajer_investasi) AS jumlah_mi FROM winandaport_transformed WHERE tanggal_lengkap = v.tanggal_snapshot GROUP BY denominasi) AS mi_per_denominasi) AS jumlah_manajer_investasi
FROM vw_perkembangan_nab v
ORDER BY v.periode_bulan DESC
LIMIT 12;
-- 9.4 KESIMPULAN
-- RINGKASAN AKHIR INDIKATOR PASAR
SELECT
    r.tanggal_lengkap AS tanggal_snapshot,
    r.total_nab,
    r.total_unit_penyertaan,
    r.jumlah_produk,
    (SELECT SUM(jumlah_mi) FROM (SELECT COUNT(DISTINCT nama_manajer_investasi) AS jumlah_mi FROM winandaport_transformed WHERE tanggal_lengkap = r.tanggal_lengkap GROUP BY denominasi) AS mi_per_denominasi) AS jumlah_manajer_investasi,
    r.jumlah_jenis_reksadana,
    r.jumlah_denominasi,
    r.nab_per_unit_agregat,
    g.pertumbuhan_nab_persen,
    g.pertumbuhan_unit_persen
FROM vw_ringkasan_kinerja_reksadana r
LEFT JOIN vw_perbandingan_pertumbuhan_yoy g ON YEAR(r.tanggal_lengkap) = g.tahun;