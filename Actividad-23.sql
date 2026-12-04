-- Función Escalar
CREATE OR REPLACE FUNCTION core.fn_signed_amount(
    p_type core.tipo_transaccion, p_amount NUMERIC)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE STRICT
AS $$
SELECT CASE
    WHEN p_type = 'DEPOSIT' THEN p_amount
    ELSE -p_amount
 END;
$$;

-- Procedimiento de depósito
CREATE OR REPLACE PROCEDURE core.prc_record_deposit(
    p_account_id uuid, p_amount NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'Importe debe ser positivo';
    END IF;
UPDATE core.accounts
    SET balance = balance + p_amount,
        updated_at = CURRENT_TIMESTAMP
    WHERE account_id = p_account_id AND is_active = TRUE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Cuenta inexistente o inactiva';
    END IF;
INSERT INTO core.transactions(account_id, tx_type, amount, description)
   VALUES
   (p_account_id, 'DEPOSIT', p_amount,
        'Deposito registrado por procedimiento');
END; $$;

-- Prueba de la función
SELECT core.fn_signed_amount('DEPOSIT',25) AS deposit_value;
SELECT core.fn_signed_amount('WITHDRAWAL',5) AS withdrawal_value;

-- Estado antes de la prueba
SELECT balance
FROM core.accounts WHERE account_number = 'ACCT-1001';

SELECT COUNT(*) AS events_before
FROM core.transactions WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

-- Prueba reversible
BEGIN;
CALL core.prc_record_deposit(
'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25);
SELECT balance
FROM core.accounts WHERE account_number = 'ACCT-1001';
SELECT COUNT(*) AS events_inside
FROM core.transactions WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
ROLLBACK;

-- Verificación después del ROLLBACK
SELECT balance
FROM core.accounts WHERE account_number = 'ACCT-1001';
SELECT COUNT(*) AS events_after
FROM core.transactions WHERE account_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';