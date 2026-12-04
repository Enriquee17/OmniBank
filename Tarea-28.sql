-- MATERIALIZED VIEW de flujo por cliente
DROP MATERIALIZED VIEW IF EXISTS analytics.mv_customer_flow;

CREATE MATERIALIZED VIEW analytics.mv_customer_flow AS
WITH account_metrics AS (
    SELECT a.customer_id,
        COUNT(DISTINCT a.account_id) AS account_count,
        COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow,
        COUNT(t.transaction_id) AS total_events
    FROM core.accounts a
    LEFT JOIN core.transactions t
        ON a.account_id=t.account_id
    GROUP BY a.customer_id)
SELECT c.customer_id, c.first_name, c.last_name,
    COALESCE(am.account_count,0) AS account_count,
    COALESCE(am.total_events,0) AS total_events,
    COALESCE(am.gross_volume,0) AS gross_volume,
    COALESCE(am.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c
LEFT JOIN account_metrics am
    ON c.customer_id=am.customer_id;

-- Índice único requerido
CREATE UNIQUE INDEX IF NOT EXISTS idx_mv_customer_flow_customer
ON analytics.mv_customer_flow(customer_id);

-- Refresco y lectura
REFRESH MATERIALIZED VIEW analytics.mv_customer_flow;

SELECT customer_id, first_name, last_name, account_count, total_events, gross_volume, net_recorded_flow
FROM analytics.mv_customer_flow
ORDER BY customer_id;

-- Reconciliación de clientes
SELECT COUNT(*) AS total_customers
FROM core.customers;

-- Reconciliación de cuentas
SELECT COUNT(*) AS total_accounts
FROM core.accounts;

-- Reconciliación de movimientos y volumen
SELECT COUNT(*) AS total_events, SUM(amount) AS total_volume
FROM core.transactions;

-- Validación de la materializada
SELECT COUNT(*) AS total_customers, SUM(account_count) AS total_accounts,
    SUM(total_events) AS total_events, SUM(gross_volume) AS total_volume
FROM analytics.mv_customer_flow;