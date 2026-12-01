-- 03 Test invalid input (Lab sesi 22)
-- Minimal 3 perintah yang HARUS ditolak database. Tulis kode ORA dan nama constraint yang seharusnya muncul.
-- Tidak dipanggil 00-run-all.sql. Jalankan terpisah dengan F5 setelah 00-run-all.sql.

-- 1. <aturan>. Expected: ORA-02290 (ck_<awalan>_...)
-- UPDATE ... ;
-- 2. <aturan>. Expected: ORA-00001 (uq_<awalan>_...)
-- INSERT INTO ... ;
-- 3. <aturan>. Expected: ORA-02291 atau ORA-02292 (fk_<awalan>_...)
-- DELETE FROM ... ;


-- Implementasi proyek Wondr (mengikuti 01-ddl.sql).
-- Uji constraint setelah menjalankan 00-run-all.sql.
WHENEVER SQLERROR CONTINUE

-- 1. Role staf hanya AGENT/ADMIN. Expected: ORA-02290 (CK_STAFF_USER_ROLE)
UPDATE staff_user SET role = 'INVALID' WHERE email = 'sim-staff-01@example.com';

-- 2. Email staf unik. Expected: ORA-00001 (QU_STAFF_USER_EMAIL)
INSERT INTO staff_user (full_name, email, password_hash, role, created_at, updated_at)
VALUES ('Duplikat', 'sim-staff-01@example.com', 'HASH-SIMULASI-BUKAN-PASSWORD', 'AGENT', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));

-- 3. Nasabah yang masih punya riwayat panggilan tidak boleh dihapus. Expected: ORA-02292 (FK_CALL_SESSION_CUSTOMER_ID)
DELETE FROM customer WHERE cif_number = 'SIM-CIF-02';

-- 4. Status VERIFIED wajib punya verified_by dan verified_at. Expected: ORA-02290 (CK_CALL_SESSION_VERIFIED)
UPDATE call_session SET verification_status = 'VERIFIED' WHERE call_uuid = 'SIM-CALL-03';

-- 5. Kartu BLOCKED wajib punya blocked_at, blocked_reason, block_ref, blocked_channel. Expected: ORA-02290 (CK_CB_CARD_BLOCKED_FIELDS)
UPDATE cb_card SET status = 'BLOCKED' WHERE last4 = '0001';

-- 6. Event harus menunjuk panggilan yang ada. Expected: ORA-02291 (FK_CALL_EVENT_CALL_ID)
INSERT INTO call_event (call_id, event_type, actor_type, created_at)
VALUES (-1, 'CREATED', 'CALLER', SYS_EXTRACT_UTC(SYSTIMESTAMP));

ROLLBACK;
