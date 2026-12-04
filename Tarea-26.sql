-- Lectura del evento auditado
SELECT event_id, record_id, payload->>'new_balance' AS new_balance, recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED';

-- Plan de búsqueda JSONB
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id, record_id, payload->>'new_balance' AS new_balance, recorded_at
FROM audit.universal_cdc_ledger
WHERE payload ? 'new_balance';

-- Plan de búsqueda temporal
EXPLAIN (ANALYZE,BUFFERS)
SELECT event_id, recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at IS NOT NULL;

-- Plan de búsqueda por rango
EXPLAIN (ANALYZE,BUFFERS)
SELECT window_id
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';

-- Refresco de la MATERIALIZED VIEW
REFRESH MATERIALIZED VIEW analytics.mv_monthly_account_volume;

-- Comprobación de la materializada
SELECT
    SUM(tx_count) AS total_events,
    SUM(monthly_volume) AS total_volume
FROM analytics.mv_monthly_account_volume;

-- Comprobación directa de la fuente
SELECT
    COUNT(*) AS total_events,
    SUM(amount) AS total_volume
FROM core.transactions;

-- GIN: se relaciona con operadores de JSONB como payload ? 'new_balance' y con búsquedas de texto completo.
-- BRIN: se relaciona con columnas temporales como recorded_at.
-- GiST: se relaciona con operadores de rangos como review_period @> timestamp.