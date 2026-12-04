-- Reporte de ventana: Una fila por movimiento
SELECT t.account_id, t.transaction_id, t.tx_timestamp, t.amount,
    ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS account_avg,
    SUM(t.amount) OVER (PARTITION BY t.account_id
    ORDER BY t.tx_timestamp, t.transaction_id
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) 
    AS cumulative_volume
FROM core.transactions t
ORDER BY t.account_id, t.tx_timestamp, t.transaction_id;

-- Control independiente: Una fila por cuenta
SELECT account_id,
    COUNT(transaction_id) AS total_events,
    AVG(amount) AS avg_amount,
    SUM(amount) AS total_volume
FROM core.transactions
GROUP BY account_id
ORDER BY account_id;