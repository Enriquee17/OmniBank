-- Ventanas de revisión
CREATE TABLE IF NOT EXISTS audit.review_windows (
 window_id bigserial PRIMARY KEY,
 review_period tstzrange NOT NULL);
INSERT INTO audit.review_windows(review_period)
SELECT tstzrange('2026-09-01 00:00+00','2026-10-01 00:00+00','[)')
WHERE NOT EXISTS (SELECT 1 FROM audit.review_windows);

-- Índices
CREATE INDEX IF NOT EXISTS idx_cdc_payload_gin
ON audit.universal_cdc_ledger USING GIN(payload);

CREATE INDEX IF NOT EXISTS idx_cdc_recorded_at_brin
ON audit.universal_cdc_ledger USING BRIN(recorded_at);

CREATE INDEX IF NOT EXISTS idx_review_period_gist
ON audit.review_windows USING GiST(review_period);

CREATE INDEX IF NOT EXISTS idx_transactions_description_gin
ON core.transactions USING GIN(to_tsvector('spanish',coalesce(description,'')));

-- Búsqueda JSONB
SELECT event_id, event_type
FROM audit.universal_cdc_ledger
WHERE payload ? 'new_balance';

-- Búsqueda temporal
SELECT event_id, recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at IS NOT NULL;

-- Búsqueda textual
SELECT transaction_id, description
FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@
    plainto_tsquery('spanish','octubre');

-- Búsqueda de rango
SELECT window_id
FROM audit.review_windows
WHERE review_period @> TIMESTAMPTZ '2026-09-15 00:00+00';

-- Refresco de MATERIALIZED VIEW
REFRESH MATERIALIZED VIEW mv_transaction_summary;

-- Comparación con la fuente
SELECT COUNT(*) AS total_events, SUM(amount) AS gross_volume
FROM core.transactions;