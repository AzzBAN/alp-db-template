-- 02 Data contoh (Lab sesi 22)
-- Minimal 3 baris per tabel, data simulasi saja: kode bertanda SIM, email example.com,
-- password_hash berisi teks placeholder (mis. 'HASH-SIMULASI-BUKAN-PASSWORD').
-- Siapkan juga satu data parent yang sengaja belum punya pasangan (dipakai laporan sesi 23).

-- INSERT INTO <awalan>_<tabel_parent> (...) VALUES (...);
-- INSERT INTO <awalan>_<tabel_child> (..., <parent>_id)
--   VALUES (..., (SELECT <parent>_id FROM <awalan>_<tabel_parent> WHERE <kode> = '<KODE-SIM-01>'));
-- COMMIT;

-- Implementasi proyek Wondr (mengikuti 01-ddl.sql).
-- Data SIM. Jalankan setelah 01-ddl.sql.
-- Catatan: DDL tidak memberi DEFAULT pada kolom waktu, jadi created_at/updated_at/status_changed_at diisi eksplisit.
-- Data tanpa pasangan (sesi 23): CB_CUSTOMER SIM-CIF-04 sengaja tidak punya CB_ACCOUNT.

-- ===== CORE BANKING =====
INSERT INTO cb_customer (cif_number, wondr_user_id, full_name, phone, birth_date, mother_maiden_name, password_hash, is_active, created_at)
VALUES ('SIM-CIF-01', 'SIM-USER-01', 'Nadia Putri', '080000000001', DATE '1993-04-12', 'Ibu Simulasi 1', 'HASH-SIMULASI-BUKAN-PASSWORD', 1, SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_customer (cif_number, wondr_user_id, full_name, phone, birth_date, mother_maiden_name, password_hash, is_active, created_at)
VALUES ('SIM-CIF-02', NULL, 'Andi Pratama', '080000000002', DATE '1994-04-12', 'Ibu Simulasi 2', NULL, 1, SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_customer (cif_number, wondr_user_id, full_name, phone, birth_date, mother_maiden_name, password_hash, is_active, created_at)
VALUES ('SIM-CIF-03', 'SIM-USER-03', 'Maya Sari', '080000000003', DATE '1995-04-12', 'Ibu Simulasi 3', 'HASH-SIMULASI-BUKAN-PASSWORD', 1, SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_customer (cif_number, wondr_user_id, full_name, phone, birth_date, mother_maiden_name, password_hash, is_active, created_at)
VALUES ('SIM-CIF-04', 'SIM-USER-04', 'Dimas Saputra', '080000000004', DATE '1996-04-12', 'Ibu Simulasi 4', 'HASH-SIMULASI-BUKAN-PASSWORD', 1, SYS_EXTRACT_UTC(SYSTIMESTAMP));

INSERT INTO cb_account (customer_id, account_number, account_type, status, created_at)
VALUES ((SELECT id FROM cb_customer WHERE cif_number = 'SIM-CIF-01'), 'SIM-ACC-01', 'SAVINGS', 'ACTIVE', SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_account (customer_id, account_number, account_type, status, created_at)
VALUES ((SELECT id FROM cb_customer WHERE cif_number = 'SIM-CIF-02'), 'SIM-ACC-02', 'SAVINGS', 'ACTIVE', SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_account (customer_id, account_number, account_type, status, created_at)
VALUES ((SELECT id FROM cb_customer WHERE cif_number = 'SIM-CIF-03'), 'SIM-ACC-03', 'SAVINGS', 'ACTIVE', SYS_EXTRACT_UTC(SYSTIMESTAMP));

INSERT INTO cb_card (account_id, card_type, masked_number, last4, status, created_at)
VALUES ((SELECT id FROM cb_account WHERE account_number = 'SIM-ACC-01'), 'DEBIT', '9999 **** **** 0001', '0001', 'ACTIVE', SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_card (account_id, card_type, masked_number, last4, status, blocked_at, blocked_reason, block_ref, blocked_channel, blocked_by_ref, source_ref, created_at)
VALUES ((SELECT id FROM cb_account WHERE account_number = 'SIM-ACC-02'), 'DEBIT', '9999 **** **** 0002', '0002', 'BLOCKED',
        SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '26' MINUTE, 'LOST', 'SIM-BLOCK-02', 'CS_CALL', 'SIM-AGENT-01', 'SIM-CALL-02', SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '30' DAY);
INSERT INTO cb_card (account_id, card_type, masked_number, last4, status, created_at)
VALUES ((SELECT id FROM cb_account WHERE account_number = 'SIM-ACC-03'), 'CREDIT', '9999 **** **** 0003', '0003', 'ACTIVE', SYS_EXTRACT_UTC(SYSTIMESTAMP));

-- Token lama SIM-CIF-01 dirotasi (revoked + replaced_by), token baru masih aktif.
INSERT INTO cb_refresh_token (customer_id, token_hash, device_id, expires_at, revoked_at, created_at)
VALUES ((SELECT id FROM cb_customer WHERE cif_number = 'SIM-CIF-01'), LOWER(RAWTOHEX(STANDARD_HASH('SIM-TOKEN-01B', 'SHA256'))), 'SIM-DEVICE-01',
        SYS_EXTRACT_UTC(SYSTIMESTAMP) + INTERVAL '30' DAY, NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_refresh_token (customer_id, token_hash, device_id, expires_at, revoked_at, replaced_by, created_at)
VALUES ((SELECT id FROM cb_customer WHERE cif_number = 'SIM-CIF-01'), LOWER(RAWTOHEX(STANDARD_HASH('SIM-TOKEN-01A', 'SHA256'))), 'SIM-DEVICE-01',
        SYS_EXTRACT_UTC(SYSTIMESTAMP) + INTERVAL '29' DAY, SYS_EXTRACT_UTC(SYSTIMESTAMP),
        (SELECT id FROM cb_refresh_token WHERE token_hash = LOWER(RAWTOHEX(STANDARD_HASH('SIM-TOKEN-01B', 'SHA256')))),
        SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '1' DAY);
INSERT INTO cb_refresh_token (customer_id, token_hash, device_id, expires_at, revoked_at, created_at)
VALUES ((SELECT id FROM cb_customer WHERE cif_number = 'SIM-CIF-03'), LOWER(RAWTOHEX(STANDARD_HASH('SIM-TOKEN-03', 'SHA256'))), 'SIM-DEVICE-03',
        SYS_EXTRACT_UTC(SYSTIMESTAMP) + INTERVAL '30' DAY, NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO cb_refresh_token (customer_id, token_hash, device_id, expires_at, revoked_at, created_at)
VALUES ((SELECT id FROM cb_customer WHERE cif_number = 'SIM-CIF-04'), LOWER(RAWTOHEX(STANDARD_HASH('SIM-TOKEN-04', 'SHA256'))), 'SIM-DEVICE-04',
        SYS_EXTRACT_UTC(SYSTIMESTAMP) + INTERVAL '30' DAY, SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '2' DAY);

-- ===== CS APP =====
INSERT INTO staff_user (full_name, email, password_hash, role, created_at, updated_at)
VALUES ('Staf Simulasi 1', 'sim-staff-01@example.com', 'HASH-SIMULASI-BUKAN-PASSWORD', 'AGENT', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO staff_user (full_name, email, password_hash, role, created_at, updated_at)
VALUES ('Staf Simulasi 2', 'sim-staff-02@example.com', 'HASH-SIMULASI-BUKAN-PASSWORD', 'AGENT', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO staff_user (full_name, email, password_hash, role, created_at, updated_at)
VALUES ('Staf Simulasi 3', 'sim-staff-03@example.com', 'HASH-SIMULASI-BUKAN-PASSWORD', 'AGENT', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO staff_user (full_name, email, password_hash, role, created_at, updated_at)
VALUES ('Staf Simulasi 4', 'sim-staff-04@example.com', 'HASH-SIMULASI-BUKAN-PASSWORD', 'ADMIN', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));

-- AGENT.user_id = STAFF_USER.id (relasi 1:0..1)
INSERT INTO agent (user_id, employee_code, availability, status_changed_at, created_at)
VALUES ((SELECT id FROM staff_user WHERE email = 'sim-staff-01@example.com'), 'SIM-AGENT-01', 'AVAILABLE', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO agent (user_id, employee_code, availability, status_changed_at, created_at)
VALUES ((SELECT id FROM staff_user WHERE email = 'sim-staff-02@example.com'), 'SIM-AGENT-02', 'AVAILABLE', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO agent (user_id, employee_code, availability, status_changed_at, created_at)
VALUES ((SELECT id FROM staff_user WHERE email = 'sim-staff-03@example.com'), 'SIM-AGENT-03', 'OFFLINE', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));

INSERT INTO customer (cif_number, wondr_user_id, full_name, phone, created_at, updated_at)
VALUES ('SIM-CIF-01', 'SIM-USER-01', 'Nadia Putri', '080000000001', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO customer (cif_number, wondr_user_id, full_name, phone, created_at, updated_at)
VALUES ('SIM-CIF-02', NULL, 'Andi Pratama', '080000000002', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO customer (cif_number, wondr_user_id, full_name, phone, created_at, updated_at)
VALUES ('SIM-CIF-03', 'SIM-USER-03', 'Maya Sari', '080000000003', SYS_EXTRACT_UTC(SYSTIMESTAMP), SYS_EXTRACT_UTC(SYSTIMESTAMP));

-- call_uuid maks 26 karakter (VARCHAR2(26) di DDL).
-- SIM-CALL-01: nasabah login, masih antre.
INSERT INTO call_session (call_uuid, caller_type, customer_id, device_id, call_reason, verification_status, status, queued_at)
VALUES ('SIM-CALL-01', 'AUTHENTICATED', (SELECT id FROM customer WHERE cif_number = 'SIM-CIF-01'), 'SIM-DEVICE-01', 'FRAUD_REPORT', 'LOGGED_IN', 'QUEUED', SYS_EXTRACT_UTC(SYSTIMESTAMP));
-- SIM-CALL-02: tamu diverifikasi agent, kartu diblokir, panggilan selesai.
INSERT INTO call_session (call_uuid, caller_type, customer_id, device_id, guest_name, guest_phone, call_reason, verification_status, verified_by, verified_at,
                          agent_id, status, queued_at, answered_at, ended_at, duration_sec, ended_by, agent_notes)
VALUES ('SIM-CALL-02', 'GUEST', (SELECT id FROM customer WHERE cif_number = 'SIM-CIF-02'), 'SIM-DEVICE-02', 'Andi Pratama', '080000000002', 'BLOCK_CARD', 'VERIFIED',
        (SELECT user_id FROM agent WHERE employee_code = 'SIM-AGENT-01'), SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '27' MINUTE,
        (SELECT user_id FROM agent WHERE employee_code = 'SIM-AGENT-01'), 'ENDED',
        SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '31' MINUTE, SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '30' MINUTE,
        SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '25' MINUTE, 300, 'AGENT', 'SIM - Kartu debit hilang, sudah diblokir');
-- SIM-CALL-03: tamu belum terverifikasi, masih antre (dipakai skenario A di 06-transaksi.sql).
INSERT INTO call_session (call_uuid, caller_type, customer_id, device_id, guest_name, call_reason, verification_status, status, queued_at)
VALUES ('SIM-CALL-03', 'GUEST', NULL, 'SIM-DEVICE-03', 'Tamu Simulasi', 'GENERAL', 'UNVERIFIED', 'QUEUED', SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '10' SECOND);

INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-01'), 'CREATED', 'CALLER', NULL, NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP));
INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-02'), 'CREATED', 'CALLER', NULL, NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '31' MINUTE);
INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-02'), 'RINGING', 'SYSTEM', NULL, NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '30' MINUTE - INTERVAL '10' SECOND);
INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-02'), 'ANSWERED', 'AGENT', (SELECT user_id FROM agent WHERE employee_code = 'SIM-AGENT-01'), NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '30' MINUTE);
INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-02'), 'VERIFIED', 'AGENT', (SELECT user_id FROM agent WHERE employee_code = 'SIM-AGENT-01'), NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '27' MINUTE);
INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-02'), 'CARD_BLOCKED', 'AGENT', (SELECT user_id FROM agent WHERE employee_code = 'SIM-AGENT-01'), 'last4=0002;reason=LOST;core_ref=SIM-BLOCK-02', SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '26' MINUTE);
INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-02'), 'ENDED', 'AGENT', (SELECT user_id FROM agent WHERE employee_code = 'SIM-AGENT-01'), NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '25' MINUTE);
INSERT INTO call_event (call_id, event_type, actor_type, actor_id, detail, created_at)
VALUES ((SELECT id FROM call_session WHERE call_uuid = 'SIM-CALL-03'), 'CREATED', 'CALLER', NULL, NULL, SYS_EXTRACT_UTC(SYSTIMESTAMP) - INTERVAL '10' SECOND);
COMMIT;
