-- Consulta 1: Eventos de ACCT-1001
SELECT transaction_id, account_id, tx_timestamp, tx_type, amount
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
AND tx_timestamp >= TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
-- Plan antes del índice
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id, account_id, tx_timestamp, tx_type, amount
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
AND tx_timestamp >= TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;

-- Consulta 2: Cuentas activas de John
SELECT account_number, customer_id, is_active
FROM core.accounts
WHERE customer_id = '11111111-1111-1111-1111-111111111111'
AND is_active = TRUE;
-- Planes antes del índice
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number, customer_id, is_active
FROM core.accounts
WHERE customer_id = '11111111-1111-1111-1111-111111111111'
AND is_active = TRUE;

-- Crear índices B-TREE
-- Índice compuesto para búsquedas por cuenta y fecha
CREATE INDEX IF NOT EXISTS idx_transactions_account_timestamp
ON core.transactions (account_id, tx_timestamp DESC)
INCLUDE (tx_type, amount);

-- Índice parcial para cuentas activas
CREATE INDEX IF NOT EXISTS idx_accounts_customer_active
ON core.accounts (customer_id)
WHERE is_active = TRUE;

-- Se vuelve a consultar las 2 cuentas anteriores después de los índices creados para comparar los resultados.