-- Función de guardia
CREATE OR REPLACE FUNCTION core.fn_protect_transactions()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
RAISE EXCEPTION 'Immutable transaction history: UPDATE and DELETE are not allowed';
END; $$;

-- Trigger de guardia
DROP TRIGGER IF EXISTS trg_protect_transactions
ON core.transactions;

CREATE TRIGGER trg_protect_transactions
BEFORE UPDATE OR DELETE
ON core.transactions
FOR EACH ROW
EXECUTE FUNCTION core.fn_protect_transactions();

-- Estado original del movimiento
SELECT transaction_id, account_id, tx_type, amount
FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

-- Prueba de update (debe generar excepción)
UPDATE core.transactions
SET amount = 999
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

-- Se verifica después del update con el estado original del movimiento

-- Prueba de delete (debe generar excepción)
DELETE FROM core.transactions
WHERE transaction_id = '10000000-0000-0000-0000-000000000001';

-- Se verifica después del delete con el estado original del movimiento

-- Comprobación del ledger CDC
SELECT event_type, payload, recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
ORDER BY event_id;