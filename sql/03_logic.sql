-- ============================================================================
-- 03_logic.sql : PL/pgSQL  (2 functions + 2 trigger functions + 2 procedures)
-- ============================================================================

-- ---------- FUNCTION 1 : derived value (age) --------------------------------
CREATE OR REPLACE FUNCTION fn_patient_age(p_birth date)
RETURNS int LANGUAGE sql STABLE AS $$
  SELECT date_part('year', age(CURRENT_DATE, p_birth))::int;
$$;

-- ---------- FUNCTION 2 : free slots of a doctor on a day ---------------------
CREATE OR REPLACE FUNCTION fn_free_slots(p_doctor_id int, p_day date)
RETURNS TABLE (slot_id int, starts_at timestamp)
LANGUAGE sql STABLE AS $$
  SELECT s.slot_id, s.starts_at
    FROM slot s
   WHERE s.doctor_id = p_doctor_id
     AND s.status = 'free'
     AND s.starts_at >= p_day AND s.starts_at < p_day + 1
   ORDER BY s.starts_at;
$$;

-- ---------- TRIGGER 1 : business validation (allergy) ------------------------
-- Refuses a prescription if the drug's active ingredient is in the patient's
-- allergies[] array (both stored lowercase).
CREATE OR REPLACE FUNCTION trg_prescription_allergy() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_ingredient text;
  v_allergic   boolean;
BEGIN
  SELECT m.active_ingredient, (m.active_ingredient = ANY (p.allergies))
    INTO v_ingredient, v_allergic
    FROM visit v
    JOIN patient p    ON p.patient_id = v.patient_id
    JOIN medication m ON m.medication_id = NEW.medication_id
   WHERE v.visit_id = NEW.visit_id;

  IF v_allergic THEN
    RAISE EXCEPTION 'Patient is allergic to % - prescription refused', v_ingredient
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS prescription_allergy ON prescription;
CREATE TRIGGER prescription_allergy
  BEFORE INSERT ON prescription
  FOR EACH ROW EXECUTE FUNCTION trg_prescription_allergy();

-- ---------- TRIGGER 2 : auditing of changes to medical records ---------------
-- SECURITY DEFINER: a doctor has no INSERT right on audit_log, but the trigger
-- must still be able to write there. session_user = the real login role.
CREATE OR REPLACE FUNCTION trg_audit_visit() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO audit_log(table_name, operation, row_id, changed_by, old_data, new_data)
  VALUES ('visit', TG_OP,
          COALESCE(OLD.visit_id, NEW.visit_id)::text,
          session_user,
          CASE WHEN TG_OP IN ('UPDATE','DELETE') THEN to_jsonb(OLD) END,
          CASE WHEN TG_OP IN ('INSERT','UPDATE') THEN to_jsonb(NEW) END);
  RETURN COALESCE(NEW, OLD);
END $$;

DROP TRIGGER IF EXISTS visit_audit ON visit;
CREATE TRIGGER visit_audit
  AFTER UPDATE OR DELETE ON visit
  FOR EACH ROW EXECUTE FUNCTION trg_audit_visit();

-- ---------- PROCEDURE 1 : CRITICAL OPERATION - book a slot -------------------
-- Anomaly prevented: DOUBLE BOOKING (a lost update / write-write race: two
-- receptionists read status='free' at the same time and both book it).
-- How: SELECT ... FOR UPDATE takes a row lock on the slot; the second
-- transaction WAITS, then re-reads status='booked' and raises.
-- Second safety net: appointment.slot_id is UNIQUE.
CREATE OR REPLACE PROCEDURE sp_book_appointment(p_patient_id integer, p_slot_id integer)
LANGUAGE plpgsql AS $$
DECLARE
  v_slot_status text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM patient WHERE patient_id = p_patient_id) THEN
    RAISE EXCEPTION 'Patient % does not exist', p_patient_id;
  END IF;

  SELECT status INTO v_slot_status FROM slot WHERE slot_id = p_slot_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Slot % does not exist', p_slot_id;
  END IF;
  IF v_slot_status <> 'free' THEN
    RAISE EXCEPTION 'Slot % is not free (current status: %)', p_slot_id, v_slot_status;
  END IF;

  INSERT INTO appointment (slot_id, patient_id) VALUES (p_slot_id, p_patient_id);
  UPDATE slot SET status = 'booked' WHERE slot_id = p_slot_id;
END $$;

-- ---------- PROCEDURE 2 : cancel an appointment and free its slot -------------
CREATE OR REPLACE PROCEDURE sp_cancel_appointment(p_appointment_id integer)
LANGUAGE plpgsql AS $$
DECLARE
  v_slot int;
BEGIN
  UPDATE appointment SET status = 'cancelled'
   WHERE appointment_id = p_appointment_id AND status = 'scheduled'
  RETURNING slot_id INTO v_slot;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Appointment % not found or not cancellable', p_appointment_id;
  END IF;
  UPDATE slot SET status = 'free' WHERE slot_id = v_slot;
END $$;
