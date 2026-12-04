-- Función PL/pgSQL -Contar movimientos de una cuenta
CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id uuid)
RETURNS bigint LANGUAGE plpgsql STABLE AS $$
DECLARE v_count bigint;
BEGIN
 SELECT COUNT(*) INTO v_count
 FROM core.transactions WHERE account_id=p_account_id;
 RETURN v_count;
END; $$;

-- Prueba de la función
SELECT account_number,core.fn_account_tx_count(account_id) AS tx_count
FROM core.accounts
WHERE account_number IN ('ACCT-3002','ACCT-1001');

-- Comparación con COUNT(*) directo
SELECT a.account_number,COUNT(t.transaction_id) AS direct_count
FROM core.accounts a
LEFT JOIN core.transactions t ON a.account_id=t.account_id
WHERE a.account_number IN ('ACCT-3002','ACCT-1001')
GROUP BY a.account_id,a.account_number;

-- Prueba con un UUID desconocido
SELECT core.fn_account_tx_count('ffffffff-ffff-ffff-ffff-ffffffffffff') AS tx_count;

-- La función devuelve cero cuando una cuenta no tiene movimientos. También devuelve cero si
-- recibe un UUID que no corresponde a ninguna cuenta, porque únicamente consulta la tabla transactions.
-- Por lo tanto, el resultado cero significa que no encontró eventos asociados, pero no confirma que la cuenta exista.