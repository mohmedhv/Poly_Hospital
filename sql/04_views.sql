-- ============================================================================
-- 04_views.sql : 1 view + 1 materialized view
-- ============================================================================
-- Plain view: always live. Reception's work screen (no medical data inside).
CREATE OR REPLACE VIEW v_upcoming_appointments AS
SELECT a.appointment_id, s.starts_at, d.full_name AS doctor, p.full_name AS patient, p.phone
  FROM appointment a
  JOIN slot s    ON s.slot_id = a.slot_id
  JOIN doctor d  ON d.staff_id = s.doctor_id
  JOIN patient p ON p.patient_id = a.patient_id
 WHERE a.status = 'scheduled';

-- Materialized view: heavy aggregate over the big visit table, stored on disk.
-- Refresh with:  REFRESH MATERIALIZED VIEW CONCURRENTLY mv_monthly_visits;
DROP MATERIALIZED VIEW IF EXISTS mv_monthly_visits;
CREATE MATERIALIZED VIEW mv_monthly_visits AS
SELECT date_trunc('month', visit_date)::date AS month,
       doctor_id,
       count(*)  AS visits,
       sum(fee)  AS revenue
  FROM visit
 GROUP BY 1, 2;
CREATE UNIQUE INDEX ON mv_monthly_visits (month, doctor_id);   -- needed for CONCURRENTLY
