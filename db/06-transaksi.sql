-- 06 Proses bisnis sebagai transaksi (Lab sesi 23)
-- Satu proses bisnis aplikasi group berisi minimal 2 perintah DML.
-- Tidak dipanggil 00-run-all.sql. Jalankan dengan F5 setelah 00-run-all.sql.

-- Skenario A: berhasil -> COMMIT (tampilkan data sebelum dan sesudah)
-- SELECT ... ;
-- INSERT INTO ... ;
-- UPDATE ... ;
-- COMMIT;
-- SELECT ... ;

-- Skenario B: perintah kedua sengaja ditolak constraint (catat kode ORA) -> ROLLBACK -> buktikan data kembali
-- INSERT INTO ... ;
-- UPDATE ... ;   -- expected ORA-.....
-- ROLLBACK;
-- SELECT ... ;
-- SELECT COUNT(*) AS baris_bermasalah FROM <awalan>_cek_validasi;

-- Implementasi proyek Wondr (mengikuti 01-ddl.sql).
-- Proses bisnis: panggilan tamu dalam antrean dibatalkan penelepon, dicatat pada audit CALL_EVENT.
-- Demo commit dan rollback. Jalankan setelah 00-run-all.sql (skenario A hanya berefek sekali per reset).

-- Skenario A: berhasil -> COMMIT
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SELECT call_uuid, status, ended_at, ended_by FROM call_session WHERE call_uuid = 'SIM-CALL-03';

INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
SELECT id, 'CANCELLED', 'CALLER', NULL, 'SIM-TX-OK', SYS_EXTRACT_UTC(SYSTIMESTAMP)
FROM call_session
WHERE call_uuid = 'SIM-CALL-03' AND status = 'QUEUED';

UPDATE call_session
SET status = 'CANCELLED', ended_at = SYS_EXTRACT_UTC(SYSTIMESTAMP), ended_by = 'CALLER'
WHERE call_uuid = 'SIM-CALL-03' AND status = 'QUEUED';
COMMIT;

SELECT call_uuid, status, ended_at, ended_by FROM call_session WHERE call_uuid = 'SIM-CALL-03';

-- Skenario B: DML kedua ditolak karena status CANCELLED wajib punya ended_at -> ROLLBACK
SELECT call_uuid, status FROM call_session WHERE call_uuid = 'SIM-CALL-01';

INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
SELECT id, 'CANCELLED', 'CALLER', NULL, 'SIM-TX-ROLLBACK', SYS_EXTRACT_UTC(SYSTIMESTAMP)
FROM call_session
WHERE call_uuid = 'SIM-CALL-01';

WHENEVER SQLERROR CONTINUE
-- Expected: ORA-02290 (CK_CALL_SESSION_ENDED_AT)
UPDATE call_session
SET status = 'CANCELLED', ended_at = NULL, ended_by = 'CALLER'
WHERE call_uuid = 'SIM-CALL-01';
ROLLBACK;

-- Bukti data kembali: status tetap QUEUED, audit SIM-TX-ROLLBACK = 0, validasi = 0
SELECT call_uuid, status FROM call_session WHERE call_uuid = 'SIM-CALL-01';
SELECT COUNT(*) AS audit_tersisa FROM call_event WHERE detail = 'SIM-TX-ROLLBACK';
SELECT COUNT(*) AS baris_bermasalah FROM wnd_cek_validasi;
