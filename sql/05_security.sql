-- demo passwords only
DO $$
DECLARE r text;
BEGIN
  FOREACH r IN ARRAY ARRAY['clinic_admin','clinic_doctor','clinic_reception'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('CREATE ROLE %I LOGIN PASSWORD %L', r, r || '_pw');
    END IF;
  END LOOP;
END $$;

REVOKE EXECUTE ON PROCEDURE sp_book_appointment(int,int), sp_cancel_appointment(int) FROM PUBLIC;

-- reception: patients + booking only, NO medical data
GRANT SELECT, INSERT, UPDATE ON patient, appointment TO clinic_reception;
GRANT SELECT, UPDATE ON slot TO clinic_reception;
GRANT SELECT ON doctor, department, v_upcoming_appointments TO clinic_reception;
GRANT EXECUTE ON PROCEDURE sp_book_appointment(int,int), sp_cancel_appointment(int) TO clinic_reception;
GRANT EXECUTE ON FUNCTION fn_free_slots(int,date) TO clinic_reception;
REVOKE ALL ON visit, prescription, audit_log FROM clinic_reception;

-- doctor: reads most things, writes visits and prescriptions
GRANT SELECT ON patient, medication, diagnosis, department, doctor,
                slot, appointment, mv_monthly_visits TO clinic_doctor;
GRANT SELECT, INSERT, UPDATE ON visit TO clinic_doctor;
GRANT SELECT, INSERT ON prescription TO clinic_doctor;

-- admin: everything
GRANT ALL ON ALL TABLES IN SCHEMA public TO clinic_admin;

-- needed for serial/bigserial inserts
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public
  TO clinic_admin, clinic_doctor, clinic_reception;

-- Row-Level Security: a doctor sees only HIS visits
ALTER TABLE visit ENABLE ROW LEVEL SECURITY;
CREATE POLICY doctor_own_visits ON visit FOR ALL TO clinic_doctor
  USING      (doctor_id = NULLIF(current_setting('app.doctor_id', true), '')::int)
  WITH CHECK (doctor_id = NULLIF(current_setting('app.doctor_id', true), '')::int);
CREATE POLICY admin_all_visits ON visit FOR ALL TO clinic_admin
  USING (true) WITH CHECK (true);
-- Same idea on prescription: a doctor sees only prescriptions of HIS visits.
-- The sub-select on visit is itself filtered by visit's policy above.
ALTER TABLE prescription ENABLE ROW LEVEL SECURITY;
CREATE POLICY doctor_own_prescriptions ON prescription FOR ALL TO clinic_doctor
  USING      (EXISTS (SELECT 1 FROM visit v WHERE v.visit_id = prescription.visit_id))
  WITH CHECK (EXISTS (SELECT 1 FROM visit v WHERE v.visit_id = prescription.visit_id));
CREATE POLICY admin_all_prescriptions ON prescription FOR ALL TO clinic_admin
  USING (true) WITH CHECK (true);
