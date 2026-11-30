# Component B - Why MongoDB for consultation records

**Access pattern.** The clinic's most frequent read is "show me everything about
this consultation / this patient's last consultations": vitals, diagnosis, tags and
every drug prescribed, together, on one screen. The write pattern is append-only:
a consultation is created once, then rarely changed.

**Why a document store fits.** A consultation is a self-contained aggregate. In
MongoDB it is one document (nested `vitals.bp`, an embedded `prescriptions` array,
snapshots of patient and doctor), so the whole history is one indexed read with no
joins. Documents may also differ in shape (a cardiology visit can add ECG fields,
a dermatology visit photos) without ALTER TABLE.

**What PostgreSQL would lose by keeping it there.** The same read needs a 5-table
join (visit, patient, doctor, prescription, prescription_item, medication) plus
aggregation of the child rows; adding a specialty-specific field means a schema
migration or a sparse, mostly-NULL column set. Conversely, PostgreSQL stays the
system of record for what needs integrity and concurrency (patients, booking,
security) - which is why the NoSQL part is only one slice.

**Trade-off we accept.** Patient and doctor names are duplicated inside each
document (snapshots), so a renamed doctor is not reflected in old consultations
- acceptable for a medical record that must show what was true at the time.
