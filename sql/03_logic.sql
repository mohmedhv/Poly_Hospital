-- Book a patient into a free appointment slot.
-- Arguments: patient_id, slot_id.
CREATE OR REPLACE PROCEDURE public.sp_book_appointment(
  p_patient_id integer,
  p_slot_id integer
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_slot_status text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM patient WHERE patient_id = p_patient_id) THEN
    RAISE EXCEPTION 'Patient % does not exist', p_patient_id;
  END IF;

  SELECT status
    INTO v_slot_status
    FROM slot
   WHERE slot_id = p_slot_id
   FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Slot % does not exist', p_slot_id;
  END IF;

  IF v_slot_status <> 'free' THEN
    RAISE EXCEPTION 'Slot % is not free (current status: %)', p_slot_id, v_slot_status;
  END IF;

  INSERT INTO appointment (slot_id, patient_id)
  VALUES (p_slot_id, p_patient_id);

  UPDATE slot
     SET status = 'booked'
   WHERE slot_id = p_slot_id;
END;
$$;