// ============================================================================
// Advanced Databases · Chapter 4 · Neo4j seed
// Paste into the Neo4j Browser at http://localhost:7474  (neo4j / studentpw)
// or:  docker exec -i advdb-neo4j cypher-shell -u neo4j -p studentpw < neo4j_seed.cypher
// ============================================================================
MATCH (n) DETACH DELETE n;   // clean slate

CREATE (eng:Department {name:'Engineering', city:'Constantine'})
CREATE (sales:Department {name:'Sales', city:'Algiers'})
CREATE (amina:Employee {name:'Amina', salary:9500})
CREATE (karim:Employee {name:'Karim', salary:7200})
CREATE (yasmine:Employee {name:'Yasmine', salary:8800})
CREATE (platform:Project {name:'Platform'})
CREATE (amina)-[:WORKS_IN]->(eng)
CREATE (karim)-[:WORKS_IN]->(eng)
CREATE (yasmine)-[:WORKS_IN]->(sales)
CREATE (amina)-[:ASSIGNED_TO]->(platform)
CREATE (karim)-[:ASSIGNED_TO]->(platform);

// verify
MATCH (e:Employee)-[:WORKS_IN]->(d:Department) RETURN e.name, d.name;
