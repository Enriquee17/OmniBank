-- DDL de ambas vistas
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id,a.account_number,a.account_type,a.balance,
COUNT(t.transaction_id) AS tx_count,
COALESCE(SUM(t.amount),0) AS gross_volume
FROM core.accounts a
LEFT JOIN core.transactions t 
 ON a.account_id=t.account_id
GROUP BY a.account_id,a.account_number,a.account_type,a.balance;

CREATE MATERIALIZED VIEW analytics.mv_monthly_account_volume AS
SELECT account_id,DATE_TRUNC('month',tx_timestamp) AS month,
COUNT(*) AS tx_count,SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY account_id,DATE_TRUNC('month',tx_timestamp)
WITH DATA;

-- Índice único
CREATE UNIQUE INDEX uq_monthly_account_volume
ON analytics.mv_monthly_account_volume(account_id,month);

-- Consultas de lectura
SELECT * FROM analytics.vw_customer_activity 
ORDER BY account_number;

SELECT * FROM analytics.mv_monthly_account_volume 
ORDER BY month,account_id;

SELECT SUM(tx_count) AS total_transactions,
SUM(gross_volume) AS total_volume
FROM analytics.mv_monthly_account_volume;

-- Control de 5 cuentas
SELECT account_number,tx_count,gross_volume
FROM analytics.vw_customer_activity
ORDER BY account_number;

-- Control de 5 grupos cuenta-mes
SELECT account_id,month,tx_count,gross_volume
FROM analytics.mv_monthly_account_volume
ORDER BY month,account_id;

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

-- Si se agregara una nueva transacción después de crear ambas vistas, 
-- la vista normal reflejaría el cambio inmediatamente, mientras que la
-- vista materializada conservaría la información anterior hasta ejecutar un REFRESH.