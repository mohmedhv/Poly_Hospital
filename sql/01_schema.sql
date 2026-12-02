-- ===== Composite types =====

CREATE TYPE address_t AS (
  street text, city text, wilaya_code char(2), postal_code char(5)
);
CREATE TYPE vitals_t AS (
  systolic smallint, diastolic smallint, heart_rate smallint, temp_c numeric(3,1)
);

-- ===== Lookup tables =====
CREATE TABLE department (
  department_id serial PRIMARY KEY,
  name text NOT NULL UNIQUE
);
CREATE TABLE diagnosis (
  code  text PRIMARY KEY,
  label text NOT NULL
);
CREATE TABLE medication (
  medication_id     serial PRIMARY KEY,
  name              text NOT NULL UNIQUE,
  active_ingredient text NOT NULL,           -- stored lowercase
  stock_qty         int  NOT NULL DEFAULT 0 CHECK (stock_qty >= 0)
);

-- ===== Inheritance: staff -> doctor / nurse =====
CREATE SEQUENCE staff_id_seq;
CREATE TABLE staff (                          -- "abstract" parent: we never insert into it
  staff_id      int  NOT NULL DEFAULT nextval('staff_id_seq'),
  full_name     text NOT NULL,
  email         text NOT NULL,
  hired_on      date NOT NULL DEFAULT CURRENT_DATE,
  department_id int  NOT NULL
);
CREATE TABLE doctor (
  specialty  text NOT NULL,
  license_no text NOT NULL,
  PRIMARY KEY (staff_id),                     -- constraints are NOT inherited,
  UNIQUE (email), UNIQUE (license_no),        -- so we redeclare them here
  FOREIGN KEY (department_id) REFERENCES department(department_id)
) INHERITS (staff);
CREATE TABLE nurse (
  ward text NOT NULL,
  PRIMARY KEY (staff_id), UNIQUE (email),
  FOREIGN KEY (department_id) REFERENCES department(department_id)
) INHERITS (staff);

-- ===== Core tables =====
CREATE TABLE patient (
  patient_id  serial PRIMARY KEY,
  national_id text NOT NULL UNIQUE,
  full_name   text NOT NULL,
  birth_date  date NOT NULL CHECK (birth_date >= DATE '1900-01-01'),
  sex         char(1) NOT NULL CHECK (sex IN ('M','F')),
  blood_type  text CHECK (blood_type IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
  phone       text,
  address     address_t,
  allergies   text[] NOT NULL DEFAULT '{}'    -- lowercase active ingredients
);

CREATE TABLE slot (
  slot_id   serial PRIMARY KEY,
  doctor_id int NOT NULL REFERENCES doctor(staff_id),
  starts_at timestamp NOT NULL,
  status    text NOT NULL DEFAULT 'free' CHECK (status IN ('free','booked')),
  UNIQUE (doctor_id, starts_at)
);

CREATE TABLE appointment (
  appointment_id serial PRIMARY KEY,
  slot_id    int NOT NULL UNIQUE REFERENCES slot(slot_id),  -- 1 appointment per slot
  patient_id int NOT NULL REFERENCES patient(patient_id),
  status     text NOT NULL DEFAULT 'scheduled'
             CHECK (status IN ('scheduled','done','cancelled','no_show')),
  booked_at  timestamp NOT NULL DEFAULT now()
);

CREATE TABLE visit (
  visit_id       bigserial PRIMARY KEY,
  patient_id     int  NOT NULL REFERENCES patient(patient_id),
  doctor_id      int  NOT NULL REFERENCES doctor(staff_id),
  visit_date     date NOT NULL,
  diagnosis_code text REFERENCES diagnosis(code),
  symptoms       text[] NOT NULL DEFAULT '{}',
  vitals         vitals_t,
  fee            numeric(8,2) NOT NULL DEFAULT 0 CHECK (fee >= 0),
  notes          text
);

CREATE TABLE prescription (
  prescription_id bigserial PRIMARY KEY,
  visit_id      bigint NOT NULL REFERENCES visit(visit_id) ON DELETE CASCADE,
  medication_id int    NOT NULL REFERENCES medication(medication_id),
  dose          text   NOT NULL,
  duration_days int    NOT NULL CHECK (duration_days BETWEEN 1 AND 365),
  UNIQUE (visit_id, medication_id)
);

CREATE TABLE audit_log (
  audit_id   bigserial PRIMARY KEY,
  table_name text NOT NULL,
  operation  text NOT NULL,
  row_id     text,
  changed_by text NOT NULL DEFAULT current_user,
  changed_at timestamptz NOT NULL DEFAULT now(),
  old_data   jsonb,
  new_data   jsonb
);