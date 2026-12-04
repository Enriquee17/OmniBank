-- Recorrido ascendente
WITH RECURSIVE arbol AS(
SELECT unit_id, parent_unit_id, unit_name, 0 AS profundidad,
ARRAY[unit_id] AS ruta
FROM core.review_units WHERE unit_id = 4
UNION ALL
SELECT u.unit_id, u.parent_unit_id, u.unit_name, a.profundidad+1,
a.ruta||u.unit_id
FROM core.review_units u JOIN arbol a ON u.unit_id = a.parent_unit_id)
SELECT unit_id, unit_name, parent_unit_id, profundidad, ruta
FROM arbol
ORDER BY profundidad, unit_id;

-- Comprobar cantidad de filas
SELECT COUNT (*) AS total_filas
FROM arbol;