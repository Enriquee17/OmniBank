-- Refresco concurrente
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

-- Agregados por mes de la vista materializada (instantánea)
SELECT month,SUM(tx_count) AS eventos,SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume
GROUP BY month 
ORDER BY month;

-- Agregados por mes de la tabla fuente
SELECT DATE_TRUNC('month',tx_timestamp) AS month,
COUNT(*) AS eventos, SUM(amount) AS volumen
FROM core.transactions
GROUP BY month 
ORDER BY month;