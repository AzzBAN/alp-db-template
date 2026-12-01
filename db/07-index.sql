-- 07 Index untuk query utama + bukti plan (Lab sesi 23)
-- Index composite: kolom filter "=" dulu, kolom rentang (waktu) sesudahnya.

-- DROP INDEX IF EXISTS <awalan>_idx_<nama>;

-- Sebelum index
-- EXPLAIN PLAN SET STATEMENT_ID = '<AWALAN>_SEBELUM' FOR SELECT * FROM <awalan>_query_utama;
-- SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, '<AWALAN>_SEBELUM', 'BASIC +COST +ROWS'));

-- CREATE INDEX <awalan>_idx_<nama> ON <awalan>_<tabel_transaksi> (<kolom_filter>, <kolom_waktu>);

-- Sesudah index
-- EXPLAIN PLAN SET STATEMENT_ID = '<AWALAN>_SESUDAH' FOR SELECT * FROM <awalan>_query_utama;
-- SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, '<AWALAN>_SESUDAH', 'BASIC +COST +ROWS'));

-- DELETE FROM plan_table WHERE statement_id IN ('<AWALAN>_SEBELUM', '<AWALAN>_SESUDAH');
-- COMMIT;

-- Implementasi proyek Wondr (mengikuti 01-ddl.sql).
-- Bandingkan execution plan wnd_query_utama sebelum dan sesudah index (customer_id "=", lalu queued_at rentang).
DROP INDEX IF EXISTS wnd_idx_call_customer_queued;
DELETE FROM plan_table WHERE statement_id IN ('WND_SEBELUM', 'WND_SESUDAH');

-- Sebelum index
EXPLAIN PLAN SET STATEMENT_ID = 'WND_SEBELUM' FOR SELECT * FROM wnd_query_utama;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'WND_SEBELUM', 'BASIC +COST +ROWS +PREDICATE'));

CREATE INDEX wnd_idx_call_customer_queued ON call_session (customer_id, queued_at);

-- Sesudah index
EXPLAIN PLAN SET STATEMENT_ID = 'WND_SESUDAH' FOR SELECT * FROM wnd_query_utama;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'WND_SESUDAH', 'BASIC +COST +ROWS +PREDICATE'));

DELETE FROM plan_table WHERE statement_id IN ('WND_SEBELUM', 'WND_SESUDAH');
COMMIT;
