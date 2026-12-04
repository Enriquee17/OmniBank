-- Reporte de ventanas extendido
SELECT t.transaction_id, a.account_number, a.currency, t.tx_timestamp, t.amount,
    AVG(t.amount) OVER (PARTITION BY t.account_id) AS avg_by_account,
    AVG(t.amount) OVER (PARTITION BY a.currency) AS avg_by_currency,
    SUM(t.amount) OVER (PARTITION BY t.account_id
    ORDER BY t.tx_timestamp, t.transaction_id ROWS BETWEEN UNBOUNDED PRECEDING
    AND CURRENT ROW) AS cumulative_volume
FROM core.transactions t
JOIN core.accounts a
    ON t.account_id = a.account_id
ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;

-- Control 1
SELECT account_id, AVG(amount) AS avg_account
FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
GROUP BY account_id;

--Control 2
SELECT AVG(t.amount) AS avg_usd
FROM core.transactions t
JOIN core.accounts a
    ON t.account_id = a.account_id
WHERE a.currency = 'USD';