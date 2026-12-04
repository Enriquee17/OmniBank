-- Ledger de auditoria
CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
    event_id bigserial PRIMARY KEY,
    source_table text NOT NULL,
    event_type text NOT NULL,
    record_id uuid NOT NULL,
    payload jsonb NOT NULL,
    recorded_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP);

-- Función de auditoria
CREATE OR REPLACE FUNCTION audit.fn_balance_cdc()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.balance IS DISTINCT FROM OLD.balance THEN
INSERT INTO audit.universal_cdc_ledger
(source_table, event_type, record_id, payload)
  VALUES
('core.accounts', 'BALANCE_UPDATED', NEW.account_id, jsonb_build_object(
 'old_balance', OLD.balance, 'new_balance', NEW.balance) );
END IF; RETURN NEW; END; $$;

-- Trigger de auditoria
DROP TRIGGER IF EXISTS trg_balance_cdc
ON core.accounts;
CREATE TRIGGER trg_balance_cdc
AFTER UPDATE OF balance
ON core.accounts
FOR EACH ROW
EXECUTE FUNCTION audit.fn_balance_cdc();

-- Ajuste único de ACCT-3001
UPDATE core.accounts
SET balance = 1
WHERE account_number = 'ACCT-3001' AND balance = 0;

-- Comprobación del evento
SELECT source_table, event_type, payload, recorded_at
FROM audit.universal_cdc_ledger
WHERE record_id = 'cccccccc-cccc-cccc-cccc-cccccccccccc';

-- Prueba sin cambio de balance
UPDATE core.accounts
SET balance = 1
WHERE account_number = 'ACCT-3001';

SELECT COUNT(*) AS total_events
FROM audit.universal_cdc_ledger
WHERE record_id = 'cccccccc-cccc-cccc-cccc-cccccccccccc'
AND event_type = 'BALANCE_UPDATED';