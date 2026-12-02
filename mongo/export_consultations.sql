-- Exports 30,000 visits from PostgreSQL as one JSON document per line (NDJSON),
-- already shaped for MongoDB: patient/doctor snapshots, nested vitals, embedded
-- prescriptions array. csv-format with control-char quoting avoids backslash escaping.
COPY (
  SELECT json_build_object(
    '_id', v.visit_id,
    'visit_date', json_build_object('$date', to_char(v.visit_date, 'YYYY-MM-DD"T"00:00:00"Z"')),
    'patient', json_build_object(
        'id', p.patient_id, 'name', p.full_name, 'sex', p.sex,
        'birth_year', extract(year FROM p.birth_date)::int,
        'city', (p.address).city, 'allergies', to_json(p.allergies)),
    'doctor', json_build_object('id', d.staff_id, 'name', d.full_name, 'specialty', d.specialty),
    'vitals', json_build_object(
        'temp_c', (v.vitals).temp_c,
        'bp', json_build_object('systolic', (v.vitals).systolic, 'diastolic', (v.vitals).diastolic),
        'heart_rate', (v.vitals).heart_rate),
    'diagnosis_code', v.diagnosis_code,
    'symptoms', to_json(v.symptoms),
    'fee', v.fee,
    'prescriptions', COALESCE((
        SELECT json_agg(json_build_object(
                 'medication', m.name, 'ingredient', m.active_ingredient,
                 'dose', pr.dose, 'days', pr.duration_days))
        FROM prescription pr
        JOIN medication m ON m.medication_id = pr.medication_id
        WHERE pr.visit_id = v.visit_id), '[]'::json)
  )
  FROM visit v
  JOIN patient p ON p.patient_id = v.patient_id
  JOIN doctor d  ON d.staff_id   = v.doctor_id
  ORDER BY v.visit_id
  LIMIT 30000
) TO '/tmp/consultations.ndjson' WITH (FORMAT csv, QUOTE E'\x01', DELIMITER E'\x02');
