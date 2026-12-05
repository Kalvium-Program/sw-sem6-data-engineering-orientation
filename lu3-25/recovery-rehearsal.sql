-- PostgreSQL 16. Disposable fixture; no writes outside temporary tables.
\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP TABLE published (report_date date PRIMARY KEY, rides integer NOT NULL CHECK (rides >= 0));
CREATE TEMP TABLE publication (published_at text NOT NULL);
INSERT INTO published VALUES ('2026-03-06', 100), ('2026-03-07', 0), ('2026-03-08', 60);
INSERT INTO publication VALUES ('2026-03-09 15:00 UTC');
CREATE TEMP TABLE candidate (report_date date NOT NULL, rides text NOT NULL);
INSERT INTO candidate VALUES ('2026-03-07', 'not-a-count');

-- A failed cast aborts a real transaction unless caught or rolled back.
-- This inner block uses a subtransaction so the rehearsal can continue.
DO $$
BEGIN
    BEGIN
        DELETE FROM published WHERE report_date = DATE '2026-03-07';
        INSERT INTO published SELECT report_date, rides::integer FROM candidate;
        UPDATE publication SET published_at = '2026-03-10 15:00 UTC';
    EXCEPTION WHEN invalid_text_representation THEN
        RAISE NOTICE 'Candidate rejected (%): %; replacement rolled back.', SQLSTATE, SQLERRM;
    END;
END $$;
SELECT 'after rejection' AS phase, p.*, s.published_at FROM published p CROSS JOIN publication s ORDER BY report_date;

-- Known-good replacement, restricted to the one intended report date.
UPDATE candidate SET rides = '12' WHERE report_date = DATE '2026-03-07';
DELETE FROM published WHERE report_date = DATE '2026-03-07';
INSERT INTO published SELECT report_date, rides::integer FROM candidate WHERE report_date = DATE '2026-03-07';
UPDATE publication SET published_at = '2026-03-10 15:00 UTC';
SELECT 'after repair' AS phase, p.*, s.published_at FROM published p CROSS JOIN publication s ORDER BY report_date;

-- Same corrected input again; compare exact daily rows and date-key counts.
DELETE FROM published WHERE report_date = DATE '2026-03-07';
INSERT INTO published SELECT report_date, rides::integer FROM candidate WHERE report_date = DATE '2026-03-07';
SELECT 'after replay' AS phase, p.*, s.published_at FROM published p CROSS JOIN publication s ORDER BY report_date;
ROLLBACK;
