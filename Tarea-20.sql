WITH RECURSIVE hierarchy(unit_id,parent_unit_id,unit_name,depth) AS (
    SELECT unit_id, parent_unit_id, unit_name, 0
    FROM core.review_units
    WHERE parent_unit_id IS NULL
    UNION ALL
    SELECT r.unit_id, r.parent_unit_id, r.unit_name, h.depth + 1
    FROM core.review_units r JOIN hierarchy h
        ON r.parent_unit_id = h.unit_id)
CYCLE unit_id SET is_cycle USING path
SELECT
 COUNT (*) AS visited_rows,
 MAX (depth) AS max_depth,
 COUNT (*) FILTER (WHERE is_cycle) AS cycle_rows
FROM hierarchy;

WITH RECURSIVE edges(origin,destination) AS (
    VALUES (1,2),(2,3),(3,1),(1,4) ),
    route(node,depth) AS (
    SELECT 1,0
    UNION ALL
    SELECT e.destination, r.depth + 1
    FROM edges e JOIN route r
        ON e.origin = r.node)
CYCLE node SET is_cycle USING path
SELECT
 COUNT (*) AS visited_rows,
 MAX (depth) AS max_depth,
 COUNT (*) FILTER (WHERE is_cycle) AS cycle_rows
FROM route;