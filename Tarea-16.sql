-- Cuenta-mes: Una fila por cuenta y mes observado
WITH monthly_volume AS (
 SELECT account_id, date_trunc('month',tx_timestamp) AS mes_inicio,
 SUM(amount) AS mes_volume
 FROM core.transactions
 GROUP BY account_id, date_trunc('month',tx_timestamp))
SELECT account_id, mes_inicio, mes_volume,
LAG(mes_inicio) OVER (PARTITION BY account_id ORDER BY 
mes_inicio) AS previous_mes,
LAG(mes_volume) OVER (PARTITION BY account_id ORDER BY 
mes_inicio) AS previous_volume
FROM mes_volume
ORDER BY account_id, mes_inicio;

-- Control independiente
SELECT account_id, date_trunc('month',tx_timestamp) AS mes_inicio,
SUM(amount) AS mes_volume
FROM core.transactions
GROUP BY account_id, date_trunc('month',tx_timestamp)
ORDER BY account_id, mes_inicio;