SELECT t.account_id, t.transaction_id, t.tx_timestamp, t.amount,
    SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY
    t.tx_timestamp, t.transaction_id ROWS BETWEEN UNBOUNDED PRECEDING
    AND CURRENT ROW) AS suma_rows,
    SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY
    t.tx_timestamp RANGE BETWEEN UNBOUNDED PRECEDING AND
    CURRENT ROW) AS suma_range
FROM core.transactions t
ORDER BY t.account_id;