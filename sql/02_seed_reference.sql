-- 02_seed_reference.sql : hand-written reference rows
INSERT INTO department(name) VALUES
 ('General Medicine'),('Cardiology'),('Pediatrics'),('Dermatology'),('Orthopedics');

INSERT INTO diagnosis VALUES
 ('J06','Acute upper respiratory infection'),('I10','Hypertension'),
 ('E11','Type 2 diabetes'),('K29','Gastritis'),('M54','Back pain');

INSERT INTO medication(name, active_ingredient, stock_qty) VALUES
 ('Amoxil 500','amoxicillin',200),('Doliprane 1g','paracetamol',500),
 ('Aspegic','aspirin',300),('Brufen 400','ibuprofen',300),('Glucophage','metformin',150);

INSERT INTO doctor(full_name,email,department_id,specialty,license_no) VALUES
 ('Dr. Amine Benali','a.benali@clinic.dz',1,'General practice','LIC-001'),
 ('Dr. Nadia Cherif','n.cherif@clinic.dz',2,'Cardiology','LIC-002');
INSERT INTO nurse(full_name,email,department_id,ward) VALUES
 ('Samira Khelifi','s.khelifi@clinic.dz',1,'Ward A');

INSERT INTO patient(national_id,full_name,birth_date,sex,blood_type,address,allergies) VALUES
 ('100000000001','Sara Mansouri','1990-04-12','F','O+',
   ROW('12 Rue Didouche','Constantine','25','25000')::address_t, ARRAY['amoxicillin']),
 ('100000000002','Yacine Boudiaf','1975-09-30','M','A+',
   ROW('5 Cite Boussouf','Constantine','25','25000')::address_t, '{}');

INSERT INTO slot(doctor_id, starts_at) VALUES
 (1,'2027-01-05 09:00'),(1,'2027-01-05 09:30'),(1,'2027-01-05 10:00');
