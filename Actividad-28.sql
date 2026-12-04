-- Vista de flujo registrado
CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS
SELECT t.transaction_id, t.account_id, t.tx_type, t.amount, t.tx_timestamp,
    core.fn_signed_amount(t.tx_type,t.amount) AS net_recorded_flow,
    SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY t.tx_timestamp,
    t.transaction_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) 
    AS gross_volume_running,
    COUNT(*) OVER (PARTITION BY t.account_id ORDER BY t.tx_timestamp
    RANGE BETWEEN INTERVAL '72 hours' PRECEDING AND CURRENT ROW) 
    AS events_last_72h
FROM core.transactions t;

-- Muestra aislada de deduplicación
WITH staging(delivery_key,received_at) AS (
    VALUES
    ('A001',TIMESTAMPTZ '2026-09-01 10:00+00'),
    ('A001',TIMESTAMPTZ '2026-09-01 10:05+00'),
    ('B001',TIMESTAMPTZ '2026-09-02 10:00+00')),
ranked AS (SELECT delivery_key, received_at, ROW_NUMBER() OVER (
PARTITION BY delivery_key ORDER BY received_at) AS rn
FROM staging)
SELECT delivery_key, received_at
FROM ranked WHERE rn=1
ORDER BY delivery_key;

-- Resumen por cliente
WITH account_metrics AS (
    SELECT a.customer_id, COUNT(DISTINCT a.account_id) AS distinct_accounts,
        COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow,
        COUNT(t.transaction_id) AS total_events
    FROM core.accounts a
    LEFT JOIN core.transactions t
        ON a.account_id=t.account_id
    GROUP BY a.customer_id)
SELECT c.customer_id, c.first_name, c.last_name,
    COALESCE(am.distinct_accounts,0) AS distinct_accounts,
    COALESCE(am.total_events,0) AS total_events,
    COALESCE(am.gross_volume,0) AS gross_volume,
    COALESCE(am.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c
LEFT JOIN account_metrics am
    ON c.customer_id=am.customer_id
ORDER BY c.customer_id;

-- Control John
SELECT account_id, tx_timestamp, amount, events_last_72h
FROM analytics.vw_account_recorded_flow
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
ORDER BY tx_timestamp;

-- Control Humberto
-- En el resumen por cliente nada mas se omite gross_volume y total_events
-- y se agrega la condición WHERE c.first_name = 'Humberto';