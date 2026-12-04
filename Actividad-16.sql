-- Carga octubre
INSERT INTO core.transactions (transaction_id, account_id, tx_type, amount, tx_timestamp, description)
VALUES
('10000000-0000-0000-0000-000000000005',
 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
 'WITHDRAWAL',75,'2026-10-01 10:00+00','Retiro histórico de octubre'),
('10000000-0000-0000-0000-000000000006',
 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
 'DEPOSIT',125,'2026-10-02 10:00+00','Depósito histórico de octubre')
ON CONFLICT (transaction_id) DO NOTHING;

-- Ranking - Una fila por cuenta activa, incluso si no tiene eventos
WITH account_volume AS (
 SELECT a.account_id, a.account_number, a.currency,
 COALESCE(SUM(t.amount),0) AS gross_volume
 FROM core.accounts a
 LEFT JOIN core.transactions t
   ON a.account_id = t.account_id
 WHERE a.is_active = TRUE
 GROUP BY a.account_id, a.account_number, a.currency)
SELECT account_number, currency, gross_volume,
 DENSE_RANK() OVER (ORDER BY gross_volume DESC) AS volume_rank,
 NTILE(2) OVER (ORDER BY gross_volume DESC) AS volume_bucket
FROM account_volume
ORDER BY gross_volume DESC;

-- LAG y LEAD
SELECT account_id, transaction_id, tx_timestamp, amount,
    LAG(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp,
    transaction_id) AS previous_amount,
    LEAD(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp,
    transaction_id) AS next_amount
FROM core.transactions
ORDER BY account_id, tx_timestamp, transaction_id;

SELECT COUNT (*) AS events_afterload FROM core.transactions;