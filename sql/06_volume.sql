-- ============================================================================
-- 06_volume.sql : realistic volume with generate_series (Component C needs it,
-- Component B exports 30,000 of these visits to MongoDB)
--   patients 5,000 | doctors +10 | visits 100,000 | prescriptions ~60,000
-- ============================================================================
INSERT INTO doctor(full_name, email, department_id, specialty, license_no)
SELECT 'Dr. Generated ' || g, 'doc' || g || '@clinic.dz', 1 + (g % 5),
       (ARRAY['General practice','Cardiology','Pediatrics','Dermatology','Orthopedics'])[1 + (g % 5)],
       'LIC-G' || lpad(g::text, 3, '0')
FROM generate_series(1, 10) g;

INSERT INTO patient(national_id, full_name, birth_date, sex, blood_type, address, allergies)
SELECT '2' || lpad(g::text, 11, '0'),
       (ARRAY['Sara','Yacine','Amel','Karim','Lina','Walid','Nour','Anis','Imane','Riad'])[1 + g % 10]
         || ' ' ||
       (ARRAY['Mansouri','Boudiaf','Hamidi','Zerrouki','Bensalem','Khelifa','Medjani'])[1 + g % 7],
       DATE '1940-01-01' + (random() * 25000)::int,
       (ARRAY['M','F'])[1 + g % 2],
       (ARRAY['A+','A-','B+','B-','AB+','AB-','O+','O-'])[1 + g % 8],
       ROW(g || ' Rue ' || g, (ARRAY['Constantine','Alger','Oran','Setif','Annaba'])[1 + g % 5], '25', '25000')::address_t,
       CASE WHEN g % 10 = 0 THEN ARRAY['amoxicillin']
            WHEN g % 17 = 0 THEN ARRAY['aspirin','ibuprofen']
            ELSE '{}'::text[] END
FROM generate_series(1, 5000) g;

WITH d AS (SELECT array_agg(staff_id) ids FROM doctor),
     p AS (SELECT array_agg(patient_id) ids FROM patient),
     dx AS (SELECT array_agg(code) codes FROM diagnosis)
INSERT INTO visit(patient_id, doctor_id, visit_date, diagnosis_code, symptoms, vitals, fee)
SELECT p.ids[1 + floor(random() * array_length(p.ids,1))::int],
       d.ids[1 + floor(random() * array_length(d.ids,1))::int],
       DATE '2024-01-01' + (random() * 900)::int,
       dx.codes[1 + floor(random() * array_length(dx.codes,1))::int],
       ARRAY(SELECT s FROM unnest(ARRAY['fever','cough','headache','fatigue','chest pain','nausea','back pain','rash']) s
              ORDER BY random() LIMIT 1 + (g % 3)),
       ROW(100 + (random()*80)::int, 60 + (random()*40)::int, 55 + (random()*60)::int,
           round((36 + random()*3)::numeric, 1))::vitals_t,
       (ARRAY[1500,2000,2500,3000,5000])[1 + (g % 5)]
FROM generate_series(1, 100000) g, d, p, dx;

-- ~60% of visits get one drug; never one the patient is allergic to
INSERT INTO prescription(visit_id, medication_id, dose, duration_days)
SELECT v.visit_id, m.medication_id, '1 tab x 3/day', 3 + (v.visit_id % 12)::int
  FROM visit v
  JOIN patient p    ON p.patient_id = v.patient_id
  JOIN medication m ON m.medication_id = 1 + (v.visit_id % 5)::int
 WHERE v.visit_id % 5 < 3
   AND NOT (m.active_ingredient = ANY (p.allergies));

REFRESH MATERIALIZED VIEW mv_monthly_visits;
ANALYZE;
