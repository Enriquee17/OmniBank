-- DDL
CREATE TABLE IF NOT EXISTS core.review_units (
 unit_id integer PRIMARY KEY,
 parent_unit_id integer REFERENCES core.review_units (unit_id),
 unit_name text NOT NULL);

INSERT INTO core.review_units (unit_id, parent_unit_id, unit_name)
VALUES (1,NULL,'Central'),(2,1,'Revision Norte'),
       (3,1,'Revision Sur'),(4,2,'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;

-- CTE recursiva
WITH RECURSIVE arbol AS(
SELECT unit_id, parent_unit_id, unit_name, 0 AS profundidad,
ARRAY[unit_id] AS ruta
FROM core.review_units WHERE unit_id = 1
UNION ALL
SELECT u.unit_id, u.parent_unit_id, u.unit_name, a.profundidad+1,
a.ruta||u.unit_id
FROM core.review_units u JOIN arbol a ON u.parent_unit_id = a.unit_id)
SELECT unit_id, unit_name, parent_unit_id, profundidad, ruta
FROM arbol
ORDER BY profundidad, unit_id;

-- Verificación cuatro nodos y del linaje 1->2-4
SELECT COUNT (*) AS total_unidades FROM arbol;
SELECT unit_id, unit_name, parent_unit_id, profundidad, ruta
FROM arbol WHERE unit_id = 4;