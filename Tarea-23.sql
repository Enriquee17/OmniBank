-- Procedimiento de retiro
CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(
    p_account_id uuid, p_amount numeric)
LANGUAGE plpgsql
AS $$
BEGIN
IF p_amount IS NULL OR p_amount <= 0 THEN
   RAISE EXCEPTION 'Importe debe ser positivo';
END IF;
UPDATE core.accounts
    SET balance = balance - p_amount,
        updated_at = CURRENT_TIMESTAMP
    WHERE account_id = p_account_id AND is_active = TRUE
    AND balance >= p_amount;
IF NOT FOUND THEN
  RAISE EXCEPTION 'Fondo insuficiente o cuenta inactiva';
END IF;
INSERT INTO core.transactions(account_id, tx_type, amount, description)
    VALUES
    (p_account_id,'WITHDRAWAL',p_amount,'Retiro registrado por procedimiento');
END; $$;

-- Estado antes de la prueba
SELECT balance FROM core.accounts
WHERE account_number = 'ACCT-1001';
SELECT COUNT(*) AS events_before FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

-- Prueba de fondos insuficientes (debe generar excepción)
BEGIN;
CALL core.prc_record_withdrawal (
'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',10000);
ROLLBACK;

-- Verificación después del rechazo
SELECT balance FROM core.accounts
WHERE account_number = 'ACCT-1001';
SELECT COUNT(*) AS events_after_rejection FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

-- Prueba valida reversible
BEGIN;
CALL core.prc_record_withdrawal (
'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25);
SELECT balance FROM core.accounts
WHERE account_number = 'ACCT-1001';
SELECT COUNT(*) AS events_inside FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
ROLLBACK;

-- Verificación después del ROLLBACK
SELECT balance FROM core.accounts
WHERE account_number = 'ACCT-1001';
SELECT COUNT(*) AS events_after FROM core.transactions
WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';