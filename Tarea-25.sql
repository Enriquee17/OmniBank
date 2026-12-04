-- Consultas de retiros de John
SELECT transaction_id, amount, tx_timestamp
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
AND tx_type = 'WITHDRAWAL' AND amount >= 50
ORDER BY tx_timestamp;

-- Índice parcial de retiros
CREATE INDEX IF NOT EXISTS idx_withdrawals_amount
ON core.transactions(account_id, amount)
WHERE tx_type = 'WITHDRAWAL';

-- Plan observado
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id, amount, tx_timestamp
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
AND tx_type = 'WITHDRAWAL' AND amount >= 50
ORDER BY tx_timestamp;

--Consulta de cuenta activa
SELECT account_number, customer_id, is_active
FROM core.accounts
WHERE customer_id = '11111111-1111-1111-1111-111111111111'
AND is_active = TRUE;

-- Índice parcial de cuentas activas
CREATE INDEX IF NOT EXISTS idx_active_accounts
ON core.accounts(customer_id)
WHERE is_active = TRUE;

-- Plan observado
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number, customer_id, is_active
FROM core.accounts
WHERE customer_id = '11111111-1111-1111-1111-111111111111'
AND is_active = TRUE;

-- Después de crear los índices se ejecutó EXPLAIN (ANALYZE, BUFFERS) para observar 
-- los planes reales elegidos por PostgreSQL. Debido al tamaño reducido de la semilla de datos, 
-- el optimizador puede seguir seleccionando Seq Scan en lugar de Index Scan. Esto no significa 
-- que el índice sea incorrecto, sino que el costo estimado de recorrer la tabla completa sigue 
-- siendo bajo con tan pocas filas.