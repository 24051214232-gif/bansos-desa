-- ============================================================================
--  SiBansos Desa - Administrasi dan Distribusi Bantuan Sosial Desa
--  Skrip database MySQL / MariaDB
--
--  Cara impor:
--    mysql -u root -p < database/bansos_desa.sql
--  atau lewat phpMyAdmin (menu Import).
--
--  Akun contoh:
--    admin@desa.id  / admin123   (admin)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS bansos_desa
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE bansos_desa;

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- FITUR 1: AUTENTIKASI
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS personal_access_tokens;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(100) NOT NULL,
  email       VARCHAR(100) NOT NULL,
  password    VARCHAR(255) NOT NULL,
  no_hp       VARCHAR(20) NULL,
  role        ENUM('admin','warga') NOT NULL DEFAULT 'warga',
  warga_id    BIGINT UNSIGNED NULL,
  foto        VARCHAR(255) NULL,
  created_at  TIMESTAMP NULL DEFAULT NULL,
  updated_at  TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY users_email_unique (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Token API (Laravel Sanctum)
CREATE TABLE personal_access_tokens (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tokenable_type VARCHAR(255) NOT NULL,
  tokenable_id   BIGINT UNSIGNED NOT NULL,
  name           VARCHAR(255) NOT NULL,
  token          VARCHAR(64) NOT NULL,
  abilities      TEXT NULL,
  last_used_at   TIMESTAMP NULL DEFAULT NULL,
  expires_at     TIMESTAMP NULL DEFAULT NULL,
  created_at     TIMESTAMP NULL DEFAULT NULL,
  updated_at     TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY personal_access_tokens_token_unique (token),
  KEY personal_access_tokens_tokenable_type_tokenable_id_index (tokenable_type, tokenable_id),
  KEY personal_access_tokens_expires_at_index (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Data awal: akun admin (password: admin123, di-hash bcrypt)
INSERT INTO users (id, name, email, password, no_hp, role, created_at, updated_at) VALUES
(1, 'Admin Desa', 'admin@desa.id', '$2y$10$NuCVTQJe2ghvY.MOmvAeZ.YhV9H5Keq1GZG4T/CCOupTUpZVL3i.i', '081200000001', 'admin', NOW(), NOW());

-- ----------------------------------------------------------------------------
-- FITUR 2: PENDATAAN MASYARAKAT
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS warga;

CREATE TABLE warga (
  id                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nik                VARCHAR(16) NOT NULL,
  no_kk              VARCHAR(16) NULL,
  nama               VARCHAR(100) NOT NULL,
  jenis_kelamin      ENUM('L','P') NOT NULL,
  tanggal_lahir      DATE NULL,
  alamat             VARCHAR(255) NOT NULL,
  rt                 VARCHAR(5) NOT NULL,
  rw                 VARCHAR(5) NOT NULL,
  pekerjaan          VARCHAR(100) NULL,
  penghasilan        BIGINT UNSIGNED NOT NULL DEFAULT 0,
  jumlah_tanggungan  TINYINT UNSIGNED NOT NULL DEFAULT 0,
  no_hp              VARCHAR(20) NULL,
  status_ekonomi     ENUM('sangat_miskin','miskin','rentan','mampu') NOT NULL DEFAULT 'rentan',
  created_at         TIMESTAMP NULL DEFAULT NULL,
  updated_at         TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY warga_nik_unique (nik)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Hubungkan akun pengguna dengan data warga
ALTER TABLE users
  ADD CONSTRAINT users_warga_id_foreign
  FOREIGN KEY (warga_id) REFERENCES warga (id) ON DELETE SET NULL;

-- ----------------------------------------------------------------------------
-- FITUR 3: PROGRAM BANTUAN SOSIAL
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS program_bantuan;

CREATE TABLE program_bantuan (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nama             VARCHAR(150) NOT NULL,
  jenis            ENUM('tunai','sembako','pendidikan','kesehatan','lainnya') NOT NULL DEFAULT 'tunai',
  deskripsi        TEXT NULL,
  persyaratan      TEXT NULL,
  kuota            INT UNSIGNED NOT NULL,
  nilai_bantuan    BIGINT UNSIGNED NOT NULL DEFAULT 0,
  periode_mulai    DATE NOT NULL,
  periode_selesai  DATE NOT NULL,
  status           ENUM('draft','dibuka','ditutup') NOT NULL DEFAULT 'dibuka',
  created_at       TIMESTAMP NULL DEFAULT NULL,
  updated_at       TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- FITUR 4: PENGAJUAN BANTUAN DAN VERIFIKASI DATA
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS pengajuan;

CREATE TABLE pengajuan (
  id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  warga_id            BIGINT UNSIGNED NOT NULL,
  program_id          BIGINT UNSIGNED NOT NULL,
  alasan              TEXT NOT NULL,
  status              ENUM('diajukan','disetujui','ditolak') NOT NULL DEFAULT 'diajukan',
  catatan_verifikasi  TEXT NULL,
  verifikator_id      BIGINT UNSIGNED NULL,
  tanggal_verifikasi  TIMESTAMP NULL DEFAULT NULL,
  created_at          TIMESTAMP NULL DEFAULT NULL,
  updated_at          TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  -- Satu warga hanya boleh mengajukan satu kali untuk tiap program
  UNIQUE KEY pengajuan_warga_program_unique (warga_id, program_id),
  KEY pengajuan_status_index (status),
  CONSTRAINT pengajuan_warga_id_foreign
    FOREIGN KEY (warga_id) REFERENCES warga (id) ON DELETE RESTRICT,
  CONSTRAINT pengajuan_program_id_foreign
    FOREIGN KEY (program_id) REFERENCES program_bantuan (id) ON DELETE RESTRICT,
  CONSTRAINT pengajuan_verifikator_id_foreign
    FOREIGN KEY (verifikator_id) REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- FITUR 5: PENGELOLAAN PENERIMA
-- (dibuat otomatis ketika pengajuan disetujui)
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS penerima;

CREATE TABLE penerima (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  pengajuan_id  BIGINT UNSIGNED NULL,
  warga_id      BIGINT UNSIGNED NOT NULL,
  program_id    BIGINT UNSIGNED NOT NULL,
  status        ENUM('aktif','selesai','dicabut') NOT NULL DEFAULT 'aktif',
  catatan       TEXT NULL,
  created_at    TIMESTAMP NULL DEFAULT NULL,
  updated_at    TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY penerima_pengajuan_id_unique (pengajuan_id),
  UNIQUE KEY penerima_warga_program_unique (warga_id, program_id),
  KEY penerima_status_index (status),
  CONSTRAINT penerima_pengajuan_id_foreign
    FOREIGN KEY (pengajuan_id) REFERENCES pengajuan (id) ON DELETE SET NULL,
  CONSTRAINT penerima_warga_id_foreign
    FOREIGN KEY (warga_id) REFERENCES warga (id) ON DELETE RESTRICT,
  CONSTRAINT penerima_program_id_foreign
    FOREIGN KEY (program_id) REFERENCES program_bantuan (id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- FITUR 6: PENJADWALAN DISTRIBUSI
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS jadwal_distribusi;

CREATE TABLE jadwal_distribusi (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  program_id   BIGINT UNSIGNED NOT NULL,
  tanggal      DATE NOT NULL,
  jam_mulai    TIME NOT NULL,
  jam_selesai  TIME NULL,
  lokasi       VARCHAR(200) NOT NULL,
  keterangan   TEXT NULL,
  status       ENUM('terjadwal','berlangsung','selesai','dibatalkan') NOT NULL DEFAULT 'terjadwal',
  created_at   TIMESTAMP NULL DEFAULT NULL,
  updated_at   TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  KEY jadwal_distribusi_tanggal_index (tanggal),
  KEY jadwal_distribusi_status_index (status),
  CONSTRAINT jadwal_distribusi_program_id_foreign
    FOREIGN KEY (program_id) REFERENCES program_bantuan (id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- FITUR 7: PENCATATAN DISTRIBUSI
-- ----------------------------------------------------------------------------

DROP TABLE IF EXISTS distribusi;

CREATE TABLE distribusi (
  id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  jadwal_id         BIGINT UNSIGNED NOT NULL,
  penerima_id       BIGINT UNSIGNED NOT NULL,
  status            ENUM('diterima','diwakilkan') NOT NULL DEFAULT 'diterima',
  nama_pengambil    VARCHAR(100) NULL,
  catatan           TEXT NULL,
  petugas_id        BIGINT UNSIGNED NULL,
  tanggal_diterima  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at        TIMESTAMP NULL DEFAULT NULL,
  updated_at        TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id),
  -- Satu penerima hanya tercatat satu kali pada tiap jadwal
  UNIQUE KEY distribusi_jadwal_penerima_unique (jadwal_id, penerima_id),
  CONSTRAINT distribusi_jadwal_id_foreign
    FOREIGN KEY (jadwal_id) REFERENCES jadwal_distribusi (id) ON DELETE RESTRICT,
  CONSTRAINT distribusi_penerima_id_foreign
    FOREIGN KEY (penerima_id) REFERENCES penerima (id) ON DELETE RESTRICT,
  CONSTRAINT distribusi_petugas_id_foreign
    FOREIGN KEY (petugas_id) REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- DATA CONTOH (untuk demo)
-- Akun: admin@desa.id / admin123  dan  warga@desa.id / warga123
-- ----------------------------------------------------------------------------

INSERT INTO warga (id, nik, no_kk, nama, jenis_kelamin, tanggal_lahir, alamat, rt, rw, pekerjaan, penghasilan, jumlah_tanggungan, no_hp, status_ekonomi, created_at, updated_at) VALUES
(1, '3301010101800001', '3301010101800010', 'Sutrisno',       'L', '1980-01-01', 'Dusun Krajan No. 12',  '01', '01', 'Buruh tani',     900000, 4, '081211110001', 'sangat_miskin', NOW(), NOW()),
(2, '3301010202850002', '3301010202850020', 'Siti Aminah',    'P', '1985-02-02', 'Dusun Krajan No. 25',  '02', '01', 'Pedagang kecil', 1200000, 3, '081211110002', 'miskin',         NOW(), NOW()),
(3, '3301010303700003', '3301010303700030', 'Karto Wijoyo',   'L', '1970-03-03', 'Dusun Sidomulyo No. 7','01', '02', 'Tukang bangunan',1500000, 5, '081211110003', 'rentan',         NOW(), NOW()),
(4, '3301010404900004', '3301010404900040', 'Dewi Lestari',   'P', '1990-04-04', 'Dusun Sidomulyo No. 9','03', '02', 'Buruh pabrik',   2500000, 2, '081211110004', 'mampu',          NOW(), NOW()),
(5, '3301010505650005', '3301010505650050', 'Mbah Painem',    'P', '1965-05-05', 'Dusun Krajan No. 3',   '02', '01', 'Tidak bekerja',  0,       1, NULL,           'sangat_miskin', NOW(), NOW());

-- Akun warga contoh (password: warga123) terhubung ke data warga id 1
INSERT INTO users (id, name, email, password, no_hp, role, warga_id, created_at, updated_at) VALUES
(2, 'Sutrisno', 'warga@desa.id', '$2y$10$9ime3ZVAbszcCfUTaw/f7u/zZrIsgG2FLE4YGYiGIUTDTxIQ4iDj.', '081211110001', 'warga', 1, NOW(), NOW());

INSERT INTO program_bantuan (id, nama, jenis, deskripsi, persyaratan, kuota, nilai_bantuan, periode_mulai, periode_selesai, status, created_at, updated_at) VALUES
(1, 'Bantuan Langsung Tunai Desa', 'tunai',      'Bantuan uang tunai bagi keluarga kurang mampu.',        'Warga desa, terdata di DTKS/data desa, penghasilan di bawah UMR.', 50,  600000, '2026-11-01', '2026-12-31', 'dibuka', NOW(), NOW()),
(2, 'Paket Sembako Desa',          'sembako',    'Paket kebutuhan pokok (beras, minyak, gula, telur).',   'Warga desa dengan status ekonomi miskin atau rentan.',             100, 250000, '2026-11-15', '2026-12-15', 'dibuka', NOW(), NOW()),
(3, 'Beasiswa Anak Desa',          'pendidikan', 'Bantuan biaya pendidikan untuk anak usia sekolah.',     'Memiliki anak usia sekolah, melampirkan keterangan sekolah.',      20,  1000000,'2027-01-01', '2027-06-30', 'draft',  NOW(), NOW());

INSERT INTO pengajuan (id, warga_id, program_id, alasan, status, catatan_verifikasi, verifikator_id, tanggal_verifikasi, created_at, updated_at) VALUES
(1, 1, 1, 'Penghasilan tidak tetap sebagai buruh tani dan menanggung empat anggota keluarga.', 'disetujui', 'Data sesuai hasil survei.', 1, NOW(), NOW(), NOW()),
(2, 2, 1, 'Usaha dagang sepi dan memiliki tiga tanggungan.',                                   'disetujui', NULL,                       1, NOW(), NOW(), NOW()),
(3, 3, 1, 'Pekerjaan bangunan sedang sepi order dalam beberapa bulan terakhir.',               'diajukan',  NULL,                       NULL, NULL, NOW(), NOW()),
(4, 4, 2, 'Membutuhkan bantuan kebutuhan pokok untuk keluarga.',                               'ditolak',   'Penghasilan di atas batas kriteria.', 1, NOW(), NOW(), NOW()),
(5, 1, 2, 'Membutuhkan bantuan sembako untuk kebutuhan sehari-hari.',                          'diajukan',  NULL,                       NULL, NULL, NOW(), NOW());

INSERT INTO penerima (id, pengajuan_id, warga_id, program_id, status, catatan, created_at, updated_at) VALUES
(1, 1, 1, 1, 'aktif', NULL, NOW(), NOW()),
(2, 2, 2, 1, 'aktif', NULL, NOW(), NOW());

INSERT INTO jadwal_distribusi (id, program_id, tanggal, jam_mulai, jam_selesai, lokasi, keterangan, status, created_at, updated_at) VALUES
(1, 1, '2026-11-10', '09:00:00', '12:00:00', 'Balai Desa',   'Tahap 1. Bawa KTP asli.',                   'selesai',    NOW(), NOW()),
(2, 1, '2026-11-28', '09:00:00', '12:00:00', 'Balai Desa',   'Tahap 2. Bawa KTP asli saat mengambil.',    'terjadwal',  NOW(), NOW());

INSERT INTO distribusi (id, jadwal_id, penerima_id, status, nama_pengambil, catatan, petugas_id, tanggal_diterima, created_at, updated_at) VALUES
(1, 1, 1, 'diterima',   NULL,         NULL,                           1, '2026-11-10 09:30:00', NOW(), NOW()),
(2, 1, 2, 'diwakilkan', 'Budi Santoso','Diwakilkan, sedang sakit.',   1, '2026-11-10 10:15:00', NOW(), NOW());

SET FOREIGN_KEY_CHECKS = 1;
