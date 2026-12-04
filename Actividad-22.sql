-- Función PL/pgSQL -Sumar importes
CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id uuid)
RETURNS numeric LANGUAGE plpgsql STABLE AS $$
DECLARE v_total numeric;
BEGIN
 SELECT COALESCE(SUM(t.amount),0) INTO v_total
 FROM core.accounts a
 JOIN core.transactions t ON a.account_id=t.account_id
 WHERE a.customer_id=p_customer_id;
 RETURN v_total;
END; $$;

-- Prueba de la función
SELECT first_name,core.fn_customer_gross(customer_id) AS gross_volume
FROM core.customers
WHERE first_name IN ('John','Humberto');

-- Comparación con la suma directa
SELECT c.first_name,COALESCE(SUM(t.amount),0) AS direct_volume
FROM core.customers c
LEFT JOIN core.accounts a ON c.customer_id=a.customer_id
LEFT JOIN core.transactions t ON a.account_id=t.account_id
WHERE c.first_name IN ('John','Humberto')
GROUP BY c.customer_id,c.first_name;