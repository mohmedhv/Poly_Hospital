// Component B queries - run by scripts/load_mongo.ps1 (or paste into mongosh)
const h = db.getSiblingDB("hospital");
const c = h.consultations;

// Indexes supporting the access patterns below
c.createIndex({ "patient.id": 1, visit_date: -1 });
c.createIndex({ "doctor.id": 1, visit_date: -1 });
c.createIndex({ diagnosis_code: 1 });
c.createIndex({ symptoms: 1 });            // multikey index on an array

print("\n=== Q1. One patient's consultation history - ONE read, no joins ===");
printjson(c.find({ "patient.id": 42 }, { visit_date: 1, "doctor.name": 1, diagnosis_code: 1, prescriptions: 1 })
           .sort({ visit_date: -1 }).limit(3).toArray());

print("\n=== Q2. [AGGREGATION] Average fee and number of visits per specialty ===");
printjson(c.aggregate([
  { $group: { _id: "$doctor.specialty", visits: { $sum: 1 }, avg_fee: { $avg: "$fee" } } },
  { $project: { visits: 1, avg_fee: { $round: ["$avg_fee", 2] } } },
  { $sort: { visits: -1 } }
]).toArray());

print("\n=== Q3. [AGGREGATION] Top 5 most prescribed medications ($unwind on the embedded array) ===");
printjson(c.aggregate([
  { $unwind: "$prescriptions" },
  { $group: { _id: "$prescriptions.medication", times: { $sum: 1 }, total_days: { $sum: "$prescriptions.days" } } },
  { $sort: { times: -1 } }, { $limit: 5 }
]).toArray());

print("\n=== Q4. Chest-pain visits with high blood pressure (array match + nested field) ===");
print("count =", c.countDocuments({ symptoms: "chest pain", "vitals.bp.systolic": { $gte: 150 } }));

print("\n=== Q5. [AGGREGATION] Visits per month for the Cardiology specialty ===");
printjson(c.aggregate([
  { $match: { "doctor.specialty": "Cardiology" } },
  { $group: { _id: { $dateToString: { format: "%Y-%m", date: "$visit_date" } }, visits: { $sum: 1 } } },
  { $sort: { _id: 1 } }, { $limit: 6 }
]).toArray());

print("\n=== Q6. [AGGREGATION] Most common allergies among patients seen ($unwind on patient.allergies) ===");
printjson(c.aggregate([
  { $unwind: "$patient.allergies" },
  { $group: { _id: "$patient.allergies", consultations: { $sum: 1 } } },
  { $sort: { consultations: -1 } }
]).toArray());

print("\nTotal documents:", c.countDocuments());
